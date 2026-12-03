import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/data/option_item.dart';
import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/state/keep_alive_for.dart';
import 'package:pos/modules/salon/features/staff/data/staff_repository.dart';
import 'package:pos/modules/salon/features/staff/domain/staff_member.dart';

final staffRepositoryProvider = Provider<StaffRepository>(
  (ref) => StaffRepository(ref.watch(apiClientProvider)),
);

/// Search text + status filter (0 = all, 1 = active, 2 = inactive).
/// Web staff sorts we have data for (rating / revenue are not in the API).
enum StaffSort { name, appointments, commission }

/// Sorts on the phone (the staff list is small: one page of 100).
List<StaffMember> sortStaff(List<StaffMember> list, StaffSort s) {
  final out = [...list];
  switch (s) {
    case StaffSort.name:
      out.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    case StaffSort.appointments:
      out.sort(
        (a, b) => b.completedAppointments.compareTo(a.completedAppointments),
      );
    case StaffSort.commission:
      out.sort((a, b) => b.commissionRate.compareTo(a.commissionRate));
  }
  return out;
}

class StaffFilters {
  const StaffFilters({
    this.search = '',
    this.status = 0,
    this.sort = StaffSort.name,
  });
  final String search;
  final int status;
  final StaffSort sort;

  String? get apiStatus => switch (status) {
    1 => 'active',
    2 => 'inactive',
    _ => null,
  };

  StaffFilters copyWith({String? search, int? status, StaffSort? sort}) =>
      StaffFilters(
        search: search ?? this.search,
        status: status ?? this.status,
        sort: sort ?? this.sort,
      );
}

class StaffFiltersNotifier extends Notifier<StaffFilters> {
  @override
  StaffFilters build() => const StaffFilters();
  void setSearch(String v) => state = state.copyWith(search: v);
  void setStatus(int v) => state = state.copyWith(status: v);
  void setSort(StaffSort v) => state = state.copyWith(sort: v);
}

final staffFiltersProvider =
    NotifierProvider.autoDispose<StaffFiltersNotifier, StaffFilters>(
      StaffFiltersNotifier.new,
    );

class StaffNotifier extends PagedNotifier<StaffMember> {
  @override
  Future<PagedState<StaffMember>> build() {
    ref.watch(staffFiltersProvider);
    return super.build();
  }

  /// Staff lists are small (plan limit): one page, sorted on the phone.
  @override
  int get pageSize => 100;

  @override
  Future<PageData<StaffMember>> fetch(int page) async {
    final f = ref.read(staffFiltersProvider);
    final d = await ref
        .read(staffRepositoryProvider)
        .list(
          page: page,
          pageSize: pageSize,
          search: f.search,
          status: f.apiStatus,
        );
    return PageData(items: sortStaff(d.items, f.sort), total: d.total);
  }

  @override
  String idOf(StaffMember item) => item.id;

  /// Add / edit / toggle ends with a refresh: drop the cached picker list.
  @override
  Future<void> refresh() {
    ref.invalidate(activeStaffProvider);
    return super.refresh();
  }
}

/// Active staff (first 100) for the booking form and filters. Kept for
/// [catalogCacheFor]; refreshed by [StaffNotifier.refresh].
final activeStaffProvider = FutureProvider.autoDispose<List<StaffMember>>((
  ref,
) async {
  final page = await ref
      .watch(staffRepositoryProvider)
      .list(page: 1, pageSize: 100, status: 'active');
  ref.keepAliveFor(catalogCacheFor);
  return page.items;
});

final staffListProvider =
    AsyncNotifierProvider.autoDispose<StaffNotifier, PagedState<StaffMember>>(
      StaffNotifier.new,
    );

final staffRolesProvider = FutureProvider.autoDispose<List<OptionItem>>(
  (ref) => ref.watch(staffRepositoryProvider).roles(),
);
