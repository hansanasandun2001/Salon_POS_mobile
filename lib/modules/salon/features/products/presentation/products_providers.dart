import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/data/json_read.dart';
import 'package:pos/core/data/option_item.dart';
import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/state/keep_alive_for.dart';
import 'package:pos/modules/salon/features/products/data/products_repository.dart';
import 'package:pos/modules/salon/features/products/domain/product.dart';

final productsRepositoryProvider = Provider<ProductsRepository>(
  (ref) => ProductsRepository(ref.watch(apiClientProvider)),
);

/// Total / active / low stock / out of stock (server `products/stats`).
final productStatsProvider = FutureProvider.autoDispose<List<int>>((ref) async {
  final j = await ref.watch(productsRepositoryProvider).stats();
  return [
    J.integer(j, ['totalProducts']),
    J.integer(j, ['activeProducts']),
    J.integer(j, ['lowStockCount']),
    J.integer(j, ['outOfStockCount']),
  ];
});

/// Search + stock filter (0 all, 1 in stock, 2 low, 3 out).
class ProductFilters {
  const ProductFilters({this.search = '', this.stock = 0});
  final String search;
  final int stock;

  String? get apiStock => switch (stock) {
    1 => 'in_stock',
    2 => 'low_stock',
    3 => 'out_of_stock',
    _ => null,
  };

  ProductFilters copyWith({String? search, int? stock}) =>
      ProductFilters(search: search ?? this.search, stock: stock ?? this.stock);
}

class ProductFiltersNotifier extends Notifier<ProductFilters> {
  @override
  ProductFilters build() => const ProductFilters();
  void setSearch(String v) => state = state.copyWith(search: v);
  void setStock(int v) => state = state.copyWith(stock: v);
}

final productFiltersProvider =
    NotifierProvider.autoDispose<ProductFiltersNotifier, ProductFilters>(
      ProductFiltersNotifier.new,
    );

class ProductsNotifier extends PagedNotifier<Product> {
  @override
  Future<PagedState<Product>> build() {
    ref.watch(productFiltersProvider);
    return super.build();
  }

  @override
  Future<PageData<Product>> fetch(int page) {
    final f = ref.read(productFiltersProvider);
    return ref
        .read(productsRepositoryProvider)
        .list(
          page: page,
          pageSize: pageSize,
          search: f.search,
          stockStatus: f.apiStock,
        );
  }

  @override
  String idOf(Product item) => item.id;

  /// Add / edit / stock change ends with a refresh: drop the cached POS list.
  @override
  Future<void> refresh() {
    ref.invalidate(sellableProductsProvider);
    return super.refresh();
  }
}

/// Active products (first 100) for the POS Terminal. Kept for
/// [catalogCacheFor]; refreshed by [ProductsNotifier.refresh] and after every
/// sale (stock changed).
final sellableProductsProvider = FutureProvider.autoDispose<List<Product>>((
  ref,
) async {
  final page = await ref
      .watch(productsRepositoryProvider)
      .list(page: 1, pageSize: 100);
  ref.keepAliveFor(catalogCacheFor);
  return page.items.where((p) => p.isActive).toList();
});

final productsProvider =
    AsyncNotifierProvider.autoDispose<ProductsNotifier, PagedState<Product>>(
      ProductsNotifier.new,
    );

final productCategoriesProvider = FutureProvider.autoDispose<List<OptionItem>>(
  (ref) => ref.watch(productsRepositoryProvider).categories(),
);

final productMovementsProvider = FutureProvider.autoDispose
    .family<List<StockMovement>, String>(
      (ref, id) => ref.watch(productsRepositoryProvider).movements(id),
    );
