import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';

/// Each dashboard section loads on its own, so one failing section
/// never breaks the others.
abstract class DashboardRepository {
  Future<DashboardSummary> summary(DashboardPeriod period);

  /// Summary of any window (from/to, both inclusive). Used to compute the
  /// % change on the phone when the server sends no `*_change_pct`.
  Future<DashboardSummary> summaryRange(DateTime from, DateTime to);

  /// Orders per day. [products] false = services, true = products.
  Future<List<OrdersPoint>> orders(
    DashboardPeriod period, {
    required bool products,
  });

  Future<List<RankedItem>> topServices(DashboardPeriod period);
  Future<List<RankedItem>> topProducts(DashboardPeriod period);
  Future<List<PaymentSlice>> paymentTypes(DashboardPeriod period);
}
