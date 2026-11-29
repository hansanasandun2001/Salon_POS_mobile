import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/data/option_item.dart';
import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/modules/salon/features/staff/data/staff_repository.dart';
import 'package:pos/modules/salon/features/staff/domain/staff_member.dart';

final staffRepositoryProvider = Provider<StaffRepository>(
  (ref) => StaffRepository(ref.watch(apiClientProvider)),
);

/// Search text + status filter (0 = all, 1 = active, 2 = inactive).
class StaffFilters {
  const StaffFilters({this.search = '', this.status = 0});
  final String search;
  final int status;

  String? get apiStatus => switch (status) {
    1 => 'active',
    2 => 'inactive',
    _ => null,
  };

  StaffFilters copyWith({String? search, int? status}) => StaffFilters(
    search: search ?? this.search,
    status: status ?? this.status,
  );
}

class StaffFiltersNotifier extends Notifier<StaffFilters> {
  @override
  StaffFilters build() => const StaffFilters();
  void setSearch(String v) => state = state.copyWith(search: v);
  void setStatus(int v) => state = state.copyWith(status: v);
}

final staffFiltersProvider =
    NotifierProvider<StaffFiltersNotifier, StaffFilters>(
      StaffFiltersNotifier.new,
    );

class StaffNotifier extends PagedNotifier<StaffMember> {
  @override
  Future<PagedState<StaffMember>> build() {
    ref.watch(staffFiltersProvider);
    return super.build();
  }

  @override
  Future<PageData<StaffMember>> fetch(int page) {
    final f = ref.read(staffFiltersProvider);
    return ref
        .read(staffRepositoryProvider)
        .list(
          page: page,
          pageSize: pageSize,
          search: f.search,
          status: f.apiStatus,
        );
  }

  @override
  String idOf(StaffMember item) => item.id;
}

final staffListProvider =
    AsyncNotifierProvider.autoDispose<StaffNotifier, PagedState<StaffMember>>(
      StaffNotifier.new,
    );

final staffRolesProvider = FutureProvider.autoDispose<List<OptionItem>>(
  (ref) => ref.watch(staffRepositoryProvider).roles(),
);
