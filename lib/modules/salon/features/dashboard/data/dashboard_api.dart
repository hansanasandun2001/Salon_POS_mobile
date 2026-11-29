import 'package:pos/core/network/api_client.dart';

/// Raw calls to the salon dashboard endpoints (docs/API.md -> DASHBOARD).
class DashboardApi {
  const DashboardApi(this._client);
  final ApiClient _client;

  static const _base = '/api/v1/salon/dashboard';

  Future<Map<String, dynamic>> summary(String period) => _client
      .get<Map<String, dynamic>>('$_base/summary', query: {'period': period});

  /// [chart] = service-orders | top-services | top-products | payment-types.
  /// Returns the `data` list of the response.
  Future<List<Map<String, dynamic>>> chart(String chart, String period) async {
    final res = await _client.get<Map<String, dynamic>>(
      '$_base/charts/$chart',
      query: {'period': period},
    );
    final data = res['data'];
    if (data is! List) return const [];
    return data.whereType<Map<String, dynamic>>().toList();
  }
}
