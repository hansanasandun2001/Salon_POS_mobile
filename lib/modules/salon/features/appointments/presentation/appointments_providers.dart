import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/utils/day.dart';
import 'package:pos/core/utils/phone.dart';
import 'package:pos/modules/salon/features/appointments/data/appointments_repository.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';

final appointmentsRepositoryProvider = Provider<AppointmentsRepository>(
  (ref) => AppointmentsRepository(ref.watch(apiClientProvider)),
);

/// Header numbers: today, total, upcoming (from tomorrow, not cancelled
/// or done) and cancelled. Each is a cheap `page_size=1` count call.
final appointmentStatsProvider = FutureProvider.autoDispose<List<int>>((
  ref,
) async {
  final repo = ref.watch(appointmentsRepositoryProvider);
  String iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  final now = DateTime.now();
  final today = iso(now);
  final tomorrow = iso(now.add(const Duration(days: 1)));
  Future<int> count({String? status, String? date, String? from}) async =>
      (await repo.list(
        page: 1,
        pageSize: 1,
        status: status,
        date: date,
        dateFrom: from,
      )).total ??
      0;
  final r = await Future.wait([
    count(date: today),
    count(),
    count(from: tomorrow),
    count(status: AppointmentStatus.cancelled),
  ]);
  return r;
});

/// "Search by" modes of the web filter. The server searches every field;
/// a mode narrows the loaded rows on the phone.
enum ApptSearchField { all, number, client, phone, service, specialist }

/// True when [a] matches [q] in [field] (case-insensitive; phone compares
/// the normalized Sri Lankan key). Pure, unit tested.
bool apptMatchesField(Appointment a, String q, ApptSearchField field) {
  final s = q.trim().toLowerCase();
  if (s.isEmpty || field == ApptSearchField.all) return true;
  bool has(String v) => v.toLowerCase().contains(s);
  return switch (field) {
    ApptSearchField.number => has(a.number),
    ApptSearchField.client => has(a.customerName),
    ApptSearchField.phone =>
      has(a.customerPhone) ||
          Phone.normalizePhoneKey(a.customerPhone)
              .contains(Phone.normalizePhoneKey(q)),
    ApptSearchField.service => a.services.any((x) => has(x.name)),
    ApptSearchField.specialist => has(a.staffName),
    ApptSearchField.all => true,
  };
}

/// Search (+ field), status (index into [AppointmentStatus.all] + 1, 0 =
/// all), staff and one optional day (`YYYY-MM-DD`).
class AppointmentFilters {
  const AppointmentFilters({
    this.search = '',
    this.status = 0,
    this.date,
    this.staffId,
    this.field = ApptSearchField.all,
  });
  final String search;
  final int status;
  final String? date;
  final String? staffId;
  final ApptSearchField field;

  String? get apiStatus =>
      status == 0 ? null : AppointmentStatus.all[status - 1];

  AppointmentFilters copyWith({
    String? search,
    int? status,
    String? date,
    bool clearDate = false,
    String? staffId,
    bool clearStaff = false,
    ApptSearchField? field,
  }) => AppointmentFilters(
    search: search ?? this.search,
    status: status ?? this.status,
    date: clearDate ? null : (date ?? this.date),
    staffId: clearStaff ? null : (staffId ?? this.staffId),
    field: field ?? this.field,
  );
}

class AppointmentFiltersNotifier extends Notifier<AppointmentFilters> {
  @override
  AppointmentFilters build() => const AppointmentFilters();
  void setSearch(String v) => state = state.copyWith(search: v);
  void setStatus(int v) => state = state.copyWith(status: v);
  void setDate(String? v) => state = v == null
      ? state.copyWith(clearDate: true)
      : state.copyWith(date: v);
  void setStaff(String? v) => state = v == null
      ? state.copyWith(clearStaff: true)
      : state.copyWith(staffId: v);
  void setField(ApptSearchField v) => state = state.copyWith(field: v);
}

/// Auto-disposed so every visit starts with clean filters (deep links set
/// the search themselves).
final appointmentFiltersProvider =
    NotifierProvider.autoDispose<
      AppointmentFiltersNotifier,
      AppointmentFilters
    >(AppointmentFiltersNotifier.new);

class AppointmentsNotifier extends PagedNotifier<Appointment> {
  @override
  Future<PagedState<Appointment>> build() {
    ref.watch(appointmentFiltersProvider);
    return super.build();
  }

  @override
  Future<PageData<Appointment>> fetch(int page) async {
    final f = ref.read(appointmentFiltersProvider);
    final d = await ref
        .read(appointmentsRepositoryProvider)
        .list(
          page: page,
          pageSize: pageSize,
          search: f.search,
          status: f.apiStatus,
          date: f.date,
          staffId: f.staffId,
        );
    if (f.field == ApptSearchField.all || f.search.isEmpty) return d;
    // Keep the server total so paging still knows when to stop.
    return PageData(
      items: [
        for (final a in d.items)
          if (apptMatchesField(a, f.search, f.field)) a,
      ],
      total: d.total,
    );
  }

  @override
  String idOf(Appointment item) => item.id;
}

/// Appointments of one month for the calendar view (same filters, up to
/// 3 pages of 100). Key = first day of the month.
final monthAppointmentsProvider = FutureProvider.autoDispose
    .family<List<Appointment>, DateTime>((ref, month) async {
      final f = ref.watch(appointmentFiltersProvider);
      final repo = ref.watch(appointmentsRepositoryProvider);
      final from = Day.ymd(DateTime(month.year, month.month));
      final to = Day.ymd(DateTime(month.year, month.month + 1, 0));
      final out = <Appointment>[];
      for (var p = 1; p <= 3; p++) {
        final d = await repo.list(
          page: p,
          pageSize: 100,
          search: f.search,
          status: f.apiStatus,
          staffId: f.staffId,
          dateFrom: from,
          dateTo: to,
        );
        out.addAll(
          d.items.where((a) => apptMatchesField(a, f.search, f.field)),
        );
        final total = d.total;
        if (d.items.length < 100 || (total != null && p * 100 >= total)) break;
      }
      return out;
    });

final appointmentsProvider =
    AsyncNotifierProvider.autoDispose<
      AppointmentsNotifier,
      PagedState<Appointment>
    >(AppointmentsNotifier.new);
