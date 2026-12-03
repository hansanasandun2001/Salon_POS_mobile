import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/data/json_read.dart';
import 'package:pos/core/data/option_item.dart';
import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/state/keep_alive_for.dart';
import 'package:pos/modules/salon/features/services/data/services_repository.dart';
import 'package:pos/modules/salon/features/services/domain/service_item.dart';

final servicesRepositoryProvider = Provider<ServicesRepository>(
  (ref) => ServicesRepository(ref.watch(apiClientProvider)),
);

/// Search text + status filter (0 = all, 1 = active, 2 = inactive).
class ServiceFilters {
  const ServiceFilters({this.search = '', this.status = 0});
  final String search;
  final int status;

  bool? get active => switch (status) {
    1 => true,
    2 => false,
    _ => null,
  };

  ServiceFilters copyWith({String? search, int? status}) => ServiceFilters(
    search: search ?? this.search,
    status: status ?? this.status,
  );
}

class ServiceFiltersNotifier extends Notifier<ServiceFilters> {
  @override
  ServiceFilters build() => const ServiceFilters();
  void setSearch(String v) => state = state.copyWith(search: v);
  void setStatus(int v) => state = state.copyWith(status: v);
}

final serviceFiltersProvider =
    NotifierProvider.autoDispose<ServiceFiltersNotifier, ServiceFilters>(
      ServiceFiltersNotifier.new,
    );

class ServicesNotifier extends PagedNotifier<ServiceItem> {
  @override
  Future<PagedState<ServiceItem>> build() {
    ref.watch(serviceFiltersProvider);
    return super.build();
  }

  @override
  Future<PageData<ServiceItem>> fetch(int page) {
    final f = ref.read(serviceFiltersProvider);
    return ref
        .read(servicesRepositoryProvider)
        .list(
          page: page,
          pageSize: pageSize,
          search: f.search,
          active: f.active,
        );
  }

  @override
  String idOf(ServiceItem item) => item.id;

  /// Every add / edit / toggle on this screen ends with a refresh: the
  /// cached pickers (POS, booking form) must show the change at once.
  @override
  Future<void> refresh() {
    ref.invalidate(activeServicesProvider);
    return super.refresh();
  }
}

/// Active services (first 100) for the booking form and POS pickers. Kept for
/// [catalogCacheFor]; refreshed by [ServicesNotifier.refresh].
final activeServicesProvider = FutureProvider.autoDispose<List<ServiceItem>>((
  ref,
) async {
  final page = await ref
      .watch(servicesRepositoryProvider)
      .list(page: 1, pageSize: 100, active: true);
  ref.keepAliveFor(catalogCacheFor);
  return page.items;
});

final servicesProvider =
    AsyncNotifierProvider.autoDispose<
      ServicesNotifier,
      PagedState<ServiceItem>
    >(ServicesNotifier.new);

/// Total / categories / active / inactive (server `services/stats`).
final serviceStatsProvider = FutureProvider.autoDispose<List<int>>((ref) async {
  final j = await ref.watch(servicesRepositoryProvider).stats();
  return [
    J.integer(j, ['totalServices']),
    J.integer(j, ['categoriesCount']),
    J.integer(j, ['activeServices']),
    J.integer(j, ['inactiveServices']),
  ];
});

final serviceCategoriesProvider = FutureProvider.autoDispose<List<OptionItem>>(
  (ref) => ref.watch(servicesRepositoryProvider).categories(),
);
