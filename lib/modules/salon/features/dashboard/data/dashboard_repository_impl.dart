import 'package:pos/modules/salon/features/dashboard/data/dashboard_api.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl(this._api);
  final DashboardApi _api;

  @override
  Future<DashboardSummary> summary(DashboardPeriod period) async =>
      DashboardSummary.fromJson(await _api.summary(period.query()));

  @override
  Future<DashboardSummary> summaryRange(DateTime from, DateTime to) async =>
      DashboardSummary.fromJson(
        await _api.summary(DashboardPeriod.rangeQuery(from, to)),
      );

  @override
  Future<List<OrdersPoint>> orders(
    DashboardPeriod period, {
    required bool products,
  }) async {
    final name = products ? 'product-orders' : 'service-orders';
    return (await _api.chart(
      name,
      period.query(),
    )).map(OrdersPoint.fromJson).toList();
  }

  @override
  Future<List<RankedItem>> topServices(DashboardPeriod period) async =>
      (await _api.chart('top-services', {
        ...period.query(),
        'limit': '5',
      })).map(RankedItem.fromJson).toList();

  @override
  Future<List<RankedItem>> topProducts(DashboardPeriod period) async =>
      (await _api.chart('top-products', {
        ...period.query(),
        'limit': '5',
      })).map(RankedItem.fromJson).toList();

  @override
  Future<List<PaymentSlice>> paymentTypes(DashboardPeriod period) async =>
      (await _api.chart(
        'payment-types',
        period.query(),
      )).map(PaymentSlice.fromJson).toList();
}
