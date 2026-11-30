import 'package:pos/core/data/option_item.dart';
import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/modules/salon/features/products/domain/product.dart';

/// Products endpoints (docs/API.md → PRODUCTS).
class ProductsRepository {
  const ProductsRepository(this._client);
  final ApiClient _client;

  static const _base = '/api/v1/salon/products';

  /// [stockStatus]: in_stock | low_stock | out_of_stock | null (= all).
  Future<PageData<Product>> list({
    required int page,
    required int pageSize,
    String search = '',
    String? stockStatus,
  }) async {
    final raw = await _client.get<dynamic>(
      _base,
      query: {
        'page': page,
        'page_size': pageSize,
        if (search.isNotEmpty) 'search': search,
        'stock_status': ?stockStatus,
      },
    );
    return parsePage(raw, Product.fromJson);
  }

  /// `{totalProducts, activeProducts, lowStockCount, outOfStockCount}`.
  Future<Map<String, dynamic>> stats() =>
      _client.get<Map<String, dynamic>>('$_base/stats');

  Future<List<OptionItem>> categories() async {
    final raw = await _client.get<dynamic>('$_base/categories');
    return parsePage(raw, OptionItem.fromJson).items;
  }

  Future<List<StockMovement>> movements(String id) async {
    final raw = await _client.get<dynamic>('$_base/$id/movements');
    return parsePage(raw, StockMovement.fromJson).items;
  }

  Future<void> create(ProductInput input) =>
      _client.post<dynamic>(_base, data: input.toJson());

  Future<void> update(String id, ProductInput input) =>
      _client.put<dynamic>('$_base/$id', data: input.toJson());

  Future<void> delete(String id) => _client.delete<dynamic>('$_base/$id');

  Future<void> toggle(String id) =>
      _client.patch<dynamic>('$_base/$id/toggle-status');

  Future<void> stockIn(String id, {required int quantity, String? note}) =>
      _client.post<dynamic>(
        '$_base/$id/stock-in',
        data: {'quantity': quantity, 'note': ?note},
      );

  /// [type]: damaged | lost | correction. The backend does not say whether
  /// [quantity] is signed (BACKEND_QUESTIONS): we send a positive number.
  Future<void> adjust(
    String id, {
    required String type,
    required int quantity,
    required String reason,
  }) => _client.post<dynamic>(
    '$_base/$id/adjustment',
    data: {'type': type, 'quantity': quantity, 'reason': reason},
  );
}
