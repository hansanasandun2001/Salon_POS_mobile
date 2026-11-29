import 'package:pos/core/network/api_client.dart';

/// Raw calls to the salon dashboard endpoints (docs/API.md -> DASHBOARD).
/// [range] is the query from `DashboardPeriod.query()` (period or from/to).
class DashboardApi {
  const DashboardApi(this._client);
  final ApiClient _client;

  static const _base = '/api/v1/salon/dashboard';

  Future<Map<String, dynamic>> summary(Map<String, String> range) =>
      _client.get<Map<String, dynamic>>('$_base/summary', query: range);

  /// [chart] = service-orders | product-orders | top-services | top-products |
  /// payment-types. Returns the `data` list of the response.
  Future<List<Map<String, dynamic>>> chart(
    String chart,
    Map<String, String> range,
  ) async {
    final res = await _client.get<Map<String, dynamic>>(
      '$_base/charts/$chart',
      query: range,
    );
    final data = res['data'];
    if (data is! List) return const [];
    return data.whereType<Map<String, dynamic>>().toList();
  }
}
