import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';

/// Appointments endpoints (docs/API.md → APPOINTMENTS).
class AppointmentsRepository {
  const AppointmentsRepository(this._client);
  final ApiClient _client;

  static const _base = '/api/v1/salon/appointments';

  /// [status] is a backend value (Open, Approved ...) or null for all.
  /// [date] filters one day (`YYYY-MM-DD`) using date_from = date_to.
  Future<PageData<Appointment>> list({
    required int page,
    required int pageSize,
    String search = '',
    String? status,
    String? date,
    String? dateFrom,
    String? dateTo,
    String? staffId,
  }) async {
    final raw = await _client.get<dynamic>(
      _base,
      query: {
        'page': page,
        'page_size': pageSize,
        if (search.isNotEmpty) 'search': search,
        'status': ?status,
        if (date != null) ...{'date_from': date, 'date_to': date},
        'date_from': ?dateFrom,
        'date_to': ?dateTo,
        'staff_id': ?staffId,
      },
    );
    return parsePage(raw, Appointment.fromJson);
  }

  Future<Appointment> get(String id) async => Appointment.fromJson(
    await _client.get<Map<String, dynamic>>('$_base/$id'),
  );

  Future<void> create(AppointmentInput i) =>
      _client.post<dynamic>(_base, data: i.toCreateJson());

  Future<void> update(String id, AppointmentInput i) =>
      _client.patch<dynamic>('$_base/$id', data: i.toUpdateJson());

  Future<void> setStatus(String id, String status) =>
      _client.patch<dynamic>('$_base/$id/status', data: {'status': status});

  Future<void> cancel(String id, String? reason) => _client.post<dynamic>(
    '$_base/$id/cancel',
    data: {'status': AppointmentStatus.cancelled, 'reason': ?reason},
  );
}
