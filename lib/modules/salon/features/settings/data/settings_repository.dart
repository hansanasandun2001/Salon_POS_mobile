import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/data/json_read.dart';
import 'package:pos/core/data/option_item.dart';
import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';

/// One weekday of the opening hours (`day_of_week` 0 = Monday).
class BusinessDay {
  const BusinessDay({
    required this.dayOfWeek,
    required this.dayName,
    this.opening = '09:00',
    this.closing = '18:00',
    this.isClosed = false,
  });

  final int dayOfWeek;
  final String dayName;
  final String opening;
  final String closing;
  final bool isClosed;

  BusinessDay copyWith({String? opening, String? closing, bool? isClosed}) =>
      BusinessDay(
        dayOfWeek: dayOfWeek,
        dayName: dayName,
        opening: opening ?? this.opening,
        closing: closing ?? this.closing,
        isClosed: isClosed ?? this.isClosed,
      );

  factory BusinessDay.fromJson(Map<String, dynamic> j) => BusinessDay(
    dayOfWeek: J.integer(j, ['day_of_week']),
    dayName: J.str(j, ['day_name']),
    opening: J.str(j, ['opening_time'], '09:00'),
    closing: J.str(j, ['closing_time'], '18:00'),
    isClosed: J.boolean(j, ['is_closed']),
  );

  Map<String, dynamic> toJson() => {
    'day_of_week': dayOfWeek,
    'day_name': dayName,
    'opening_time': opening,
    'closing_time': closing,
    'is_closed': isClosed,
  };
}

class GeneralSettings {
  const GeneralSettings({
    this.name = '',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.taxRate = 0,
    this.opening = '',
    this.closing = '',
    this.currency = '',
    this.timeZone = '',
    this.hours = const [],
  });

  final String name;
  final String phone;
  final String email;
  final String address;
  final num taxRate;
  final String opening;
  final String closing;
  final String currency;
  final String timeZone;
  final List<BusinessDay> hours;

  factory GeneralSettings.fromJson(Map<String, dynamic> j) => GeneralSettings(
    name: J.str(j, ['salon_name']),
    phone: J.str(j, ['phone']),
    email: J.str(j, ['email']),
    address: J.str(j, ['address']),
    taxRate: J.number(j, ['tax_rate']),
    opening: J.str(j, ['opening_time']),
    closing: J.str(j, ['closing_time']),
    currency: J.str(j, ['currency']),
    timeZone: J.str(j, ['time_zone']),
    hours: J.list(j, ['business_hours']).map(BusinessDay.fromJson).toList(),
  );

  Map<String, dynamic> toJson() => {
    'salon_name': name,
    'phone': phone,
    'email': email,
    'address': address,
    'tax_rate': taxRate,
    if (opening.isNotEmpty) 'opening_time': opening,
    if (closing.isNotEmpty) 'closing_time': closing,
    if (hours.isNotEmpty) 'business_hours': [for (final h in hours) h.toJson()],
  };
}

class ReferralInfo {
  const ReferralInfo({
    this.code = '',
    this.link = '',
    this.total = 0,
    this.successful = 0,
    this.freeMonths = 0,
    this.recent = const [],
  });

  final String code;
  final String link;
  final int total;
  final int successful;
  final int freeMonths;
  final List<({String name, String date, String status})> recent;

  factory ReferralInfo.fromJson(Map<String, dynamic> j) => ReferralInfo(
    code: J.str(j, ['referral_code']),
    link: J.str(j, ['referral_link']),
    total: J.integer(j, ['total_referrals']),
    successful: J.integer(j, ['successful_referrals']),
    freeMonths: J.integer(j, ['free_months_earned']),
    recent: [
      for (final r in J.list(j, ['recent_referrals']))
        (
          name: J.str(r, ['referee_salon_name']),
          date: J.date(r, ['joined_date']),
          status: J.str(r, ['status']),
        ),
    ],
  );
}

/// Settings endpoints (docs/API.md → SETTINGS / REFERRALS / categories).
class SettingsRepository {
  const SettingsRepository(this._client);
  final ApiClient _client;

  static const _base = '/api/v1/salon';

  Future<GeneralSettings> general() async => GeneralSettings.fromJson(
    await _client.get<Map<String, dynamic>>('$_base/settings/general'),
  );

  Future<void> saveGeneral(GeneralSettings s) =>
      _client.put<dynamic>('$_base/settings/general', data: s.toJson());

  Future<ReferralInfo> referrals() async => ReferralInfo.fromJson(
    await _client.get<Map<String, dynamic>>('$_base/referrals/summary'),
  );

  /// [path] = services/categories | products/categories | ledger/expenses/categories
  Future<List<OptionItem>> categories(String path) async => parsePage(
    await _client.get<dynamic>('$_base/$path'),
    OptionItem.fromJson,
  ).items;

  Future<void> createCategory(String path, String label) =>
      _client.post<dynamic>('$_base/$path', data: {'label': label});

  Future<void> updateCategory(String path, String id, String label) =>
      _client.put<dynamic>('$_base/$path/$id', data: {'label': label});

  Future<void> deleteCategory(String path, String id) =>
      _client.delete<dynamic>('$_base/$path/$id');
}

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(apiClientProvider)),
);

final generalSettingsProvider = FutureProvider.autoDispose<GeneralSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).general(),
);

final referralsProvider = FutureProvider.autoDispose<ReferralInfo>(
  (ref) => ref.watch(settingsRepositoryProvider).referrals(),
);

final categoriesProvider = FutureProvider.autoDispose
    .family<List<OptionItem>, String>(
      (ref, path) => ref.watch(settingsRepositoryProvider).categories(path),
    );
