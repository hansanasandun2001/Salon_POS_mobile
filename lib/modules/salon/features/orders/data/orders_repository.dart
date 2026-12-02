import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/modules/salon/features/orders/domain/web_order.dart';

/// Web (Share Web store) product orders: `salon/orders` (live-checked
/// 2026-12-02: list `{items,total,page,page_size}`, status values Pending /
/// Ready / Completed / Cancelled).
class OrdersRepository {
  const OrdersRepository(this._client);
  final ApiClient _client;

  static const _base = '/api/v1/salon/orders';

  /// [status] null = all orders.
  Future<PageData<WebOrder>> list({
    required int page,
    required int pageSize,
    String search = '',
    WebOrderStatus? status,
  }) async {
    final raw = await _client.get<dynamic>(
      _base,
      query: {
        'page': page,
        'page_size': pageSize,
        if (search.trim().isNotEmpty) 'search': search.trim(),
        'status': ?status?.api,
      },
    );
    return parsePage(raw, WebOrder.fromJson);
  }

  /// [ref] = order number (or id).
  Future<WebOrder> byRef(String ref) async => WebOrder.fromJson(
    await _client.get<Map<String, dynamic>>(
      '$_base/${Uri.encodeComponent(ref)}',
    ),
  );

  /// Returns the server message (may be empty).
  Future<String> setStatus(String orderId, WebOrderStatus status) async {
    final j = await _client.patch<dynamic>(
      '$_base/$orderId/status',
      data: {'status': status.api},
    );
    return j is Map ? (j['message'] ?? '').toString() : '';
  }
}
