import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';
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

/// Search, status (index into [AppointmentStatus.all] + 1, 0 = all) and one
/// optional day (`YYYY-MM-DD`).
class AppointmentFilters {
  const AppointmentFilters({this.search = '', this.status = 0, this.date});
  final String search;
  final int status;
  final String? date;

  String? get apiStatus =>
      status == 0 ? null : AppointmentStatus.all[status - 1];

  AppointmentFilters copyWith({
    String? search,
    int? status,
    String? date,
    bool clearDate = false,
  }) => AppointmentFilters(
    search: search ?? this.search,
    status: status ?? this.status,
    date: clearDate ? null : (date ?? this.date),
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
}

final appointmentFiltersProvider =
    NotifierProvider<AppointmentFiltersNotifier, AppointmentFilters>(
      AppointmentFiltersNotifier.new,
    );

class AppointmentsNotifier extends PagedNotifier<Appointment> {
  @override
  Future<PagedState<Appointment>> build() {
    ref.watch(appointmentFiltersProvider);
    return super.build();
  }

  @override
  Future<PageData<Appointment>> fetch(int page) {
    final f = ref.read(appointmentFiltersProvider);
    return ref
        .read(appointmentsRepositoryProvider)
        .list(
          page: page,
          pageSize: pageSize,
          search: f.search,
          status: f.apiStatus,
          date: f.date,
        );
  }

  @override
  String idOf(Appointment item) => item.id;
}

final appointmentsProvider =
    AsyncNotifierProvider.autoDispose<
      AppointmentsNotifier,
      PagedState<Appointment>
    >(AppointmentsNotifier.new);
