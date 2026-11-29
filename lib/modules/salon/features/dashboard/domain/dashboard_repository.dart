import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';

/// Each dashboard section loads on its own, so one failing section
/// never breaks the others.
abstract class DashboardRepository {
  Future<DashboardSummary> summary(DashboardPeriod period);

  /// Summary of the same number of days before [period] (for the % rings).
  Future<DashboardSummary> previousSummary(DashboardPeriod period);

  /// Orders per day. [products] false = services, true = products.
  Future<List<OrdersPoint>> orders(
    DashboardPeriod period, {
    required bool products,
  });

  Future<List<RankedItem>> topServices(DashboardPeriod period);
  Future<List<RankedItem>> topProducts(DashboardPeriod period);
  Future<List<PaymentSlice>> paymentTypes(DashboardPeriod period);
}
