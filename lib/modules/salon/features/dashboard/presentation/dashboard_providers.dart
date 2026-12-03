import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/utils/logger.dart';
import 'package:pos/modules/salon/features/dashboard/data/dashboard_api.dart';
import 'package:pos/modules/salon/features/dashboard/data/dashboard_repository_impl.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_repository.dart';
import 'package:pos/modules/salon/features/dashboard/domain/summary_change.dart';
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

/// Chip on Top Services / Top Products / Payment Types (web default: 30 days).
final breakdownPeriodProvider =
    NotifierProvider<DashboardPeriodNotifier, DashboardPeriod>(
      () => DashboardPeriodNotifier(DashboardPeriod.last30Days),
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

/// % change of each card vs the previous period. Server `*_change_pct` wins;
/// only when a field is missing the previous window is loaded and the change
/// is computed on the phone. If that extra call fails, the changes are hidden
/// (the cards still show).
final summaryChangesProvider = FutureProvider.autoDispose<SummaryChanges>((
  ref,
) async {
  final current = await ref.watch(dashboardSummaryProvider.future);
  if (current.hasAllChanges) return SummaryChanges.resolve(current);
  final prev = previousRange(ref.watch(dashboardPeriodProvider));
  try {
    final previous = await ref
        .watch(dashboardRepositoryProvider)
        .summaryRange(prev.start, prev.end);
    return SummaryChanges.resolve(current, previous);
  } catch (e) {
    AppLogger.d('Previous-period summary failed: $e', tag: 'dashboard');
    return SummaryChanges.resolve(current);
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
      .topServices(ref.watch(breakdownPeriodProvider)),
);

final topProductsProvider = FutureProvider.autoDispose<List<RankedItem>>(
  (ref) => ref
      .watch(dashboardRepositoryProvider)
      .topProducts(ref.watch(breakdownPeriodProvider)),
);

final paymentTypesProvider = FutureProvider.autoDispose<List<PaymentSlice>>(
  (ref) => ref
      .watch(dashboardRepositoryProvider)
      .paymentTypes(ref.watch(breakdownPeriodProvider)),
);
