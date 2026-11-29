import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/utils/logger.dart';
import 'package:pos/modules/salon/features/dashboard/data/dashboard_api.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl(this._api);
  final DashboardApi _api;

  @override
  Future<DashboardData> load(
    DashboardPeriod period,
    DashboardAccess access,
  ) async {
    final p = period.apiValue;
    final summaryFuture = _api.summary(p);
    final orders = access.appointments ? _chart('service-orders', p) : null;
    final services = access.appointments ? _chart('top-services', p) : null;
    final products = access.products ? _chart('top-products', p) : null;
    final payments = access.money ? _chart('payment-types', p) : null;

    // The summary decides success/failure of the whole screen.
    final summary = await summaryFuture;

    Future<List<Map<String, dynamic>>> orEmpty(
      Future<List<Map<String, dynamic>>>? f,
    ) async => f == null ? const [] : await f;

    return DashboardData(
      summary: DashboardSummary.fromJson(summary),
      serviceOrders: (await orEmpty(orders)).map(OrdersPoint.fromJson).toList(),
      topServices: (await orEmpty(services)).map(RankedItem.fromJson).toList(),
      topProducts: (await orEmpty(products)).map(RankedItem.fromJson).toList(),
      paymentTypes: (await orEmpty(payments))
          .map(PaymentSlice.fromJson)
          .toList(),
    );
  }

  /// A chart that fails gives an empty list; the summary still shows.
  Future<List<Map<String, dynamic>>> _chart(String name, String period) async {
    try {
      return await _api.chart(name, period);
    } on ApiException catch (e) {
      AppLogger.d('Dashboard chart $name failed: $e', tag: 'dashboard');
      return const [];
    }
  }
}
