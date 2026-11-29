import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/modules/salon/features/dashboard/data/dashboard_api.dart';
import 'package:pos/modules/salon/features/dashboard/data/dashboard_repository_impl.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_repository.dart';
import 'package:pos/modules/salon/salon_permissions.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => DashboardRepositoryImpl(DashboardApi(ref.watch(apiClientProvider))),
);

/// A selected period. Used for the header chip and for each chart chip.
class DashboardPeriodNotifier extends Notifier<DashboardPeriod> {
  DashboardPeriodNotifier(this._initial);
  final DashboardPeriod _initial;

  @override
  DashboardPeriod build() => _initial;

  void select(DashboardPeriod period) => state = period;
}

/// Header chip: drives the cards, top lists and payment types.
final dashboardPeriodProvider =
    NotifierProvider<DashboardPeriodNotifier, DashboardPeriod>(
      () => DashboardPeriodNotifier(DashboardPeriod.today),
    );

/// Each bar chart has its own chip: Last 7 days (default) / Last 30 days.
final serviceChartPeriodProvider =
    NotifierProvider<DashboardPeriodNotifier, DashboardPeriod>(
      () => DashboardPeriodNotifier(DashboardPeriod.last7Days),
    );

final productChartPeriodProvider =
    NotifierProvider<DashboardPeriodNotifier, DashboardPeriod>(
      () => DashboardPeriodNotifier(DashboardPeriod.last7Days),
    );

/// What this user may see on the dashboard (owner = everything).
final dashboardAccessProvider = Provider<DashboardAccess>((ref) {
  final p = ref.watch(permissionsProvider);
  return DashboardAccess(
    money: p.can(SalonPermissions.ledgerView),
    appointments: p.can(SalonPermissions.appointmentsView),
    customers: p.can(SalonPermissions.customersView),
    products: p.can(SalonPermissions.productsView),
  );
});

// One provider per section, so each shows its own loading / error / empty.

final dashboardSummaryProvider = FutureProvider.autoDispose<DashboardSummary>(
  (ref) => ref
      .watch(dashboardRepositoryProvider)
      .summary(ref.watch(dashboardPeriodProvider)),
);

/// Summary of the previous period, only to calculate the % rings.
/// If it fails the rings are hidden (null); the cards still show.
final previousSummaryProvider = FutureProvider.autoDispose<DashboardSummary?>((
  ref,
) async {
  try {
    return await ref
        .watch(dashboardRepositoryProvider)
        .previousSummary(ref.watch(dashboardPeriodProvider));
  } catch (_) {
    return null;
  }
});

final serviceOrdersProvider = FutureProvider.autoDispose<List<OrdersPoint>>(
  (ref) => ref
      .watch(dashboardRepositoryProvider)
      .orders(ref.watch(serviceChartPeriodProvider), products: false),
);

final productOrdersProvider = FutureProvider.autoDispose<List<OrdersPoint>>(
  (ref) => ref
      .watch(dashboardRepositoryProvider)
      .orders(ref.watch(productChartPeriodProvider), products: true),
);

final topServicesProvider = FutureProvider.autoDispose<List<RankedItem>>(
  (ref) => ref
      .watch(dashboardRepositoryProvider)
      .topServices(ref.watch(dashboardPeriodProvider)),
);

final topProductsProvider = FutureProvider.autoDispose<List<RankedItem>>(
  (ref) => ref
      .watch(dashboardRepositoryProvider)
      .topProducts(ref.watch(dashboardPeriodProvider)),
);

final paymentTypesProvider = FutureProvider.autoDispose<List<PaymentSlice>>(
  (ref) => ref
      .watch(dashboardRepositoryProvider)
      .paymentTypes(ref.watch(dashboardPeriodProvider)),
);
