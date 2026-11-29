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

/// Selected Today / This week / This month tab.
class DashboardPeriodNotifier extends Notifier<DashboardPeriod> {
  @override
  DashboardPeriod build() => DashboardPeriod.today;

  void select(DashboardPeriod period) => state = period;
}

final dashboardPeriodProvider =
    NotifierProvider<DashboardPeriodNotifier, DashboardPeriod>(
      DashboardPeriodNotifier.new,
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

final dashboardDataProvider = FutureProvider.autoDispose<DashboardData>((ref) {
  final period = ref.watch(dashboardPeriodProvider);
  final access = ref.watch(dashboardAccessProvider);
  return ref.watch(dashboardRepositoryProvider).load(period, access);
});
