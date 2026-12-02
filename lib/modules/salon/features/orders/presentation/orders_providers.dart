import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/data/paged.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/modules/salon/features/orders/data/orders_repository.dart';
import 'package:pos/modules/salon/features/orders/domain/web_order.dart';

final ordersRepositoryProvider = Provider<OrdersRepository>(
  (ref) => OrdersRepository(ref.watch(apiClientProvider)),
);

class OrderSearch extends Notifier<String> {
  @override
  String build() => '';
  void set(String v) => state = v;
}

final orderSearchProvider = NotifierProvider.autoDispose<OrderSearch, String>(
  OrderSearch.new,
);

/// null = All Orders.
class OrderStatusFilter extends Notifier<WebOrderStatus?> {
  @override
  WebOrderStatus? build() => null;
  void set(WebOrderStatus? v) => state = v;
}

final orderStatusFilterProvider =
    NotifierProvider.autoDispose<OrderStatusFilter, WebOrderStatus?>(
      OrderStatusFilter.new,
    );

class OrdersNotifier extends PagedNotifier<WebOrder> {
  @override
  Future<PagedState<WebOrder>> build() {
    ref.watch(orderSearchProvider);
    ref.watch(orderStatusFilterProvider);
    return super.build();
  }

  @override
  Future<PageData<WebOrder>> fetch(int page) => ref
      .read(ordersRepositoryProvider)
      .list(
        page: page,
        pageSize: pageSize,
        search: ref.read(orderSearchProvider),
        status: ref.read(orderStatusFilterProvider),
      );

  @override
  String idOf(WebOrder item) => item.id;

  /// Optimistic status change: the card updates at once and goes back if
  /// the server says no. Returns the server message.
  Future<String> setStatus(WebOrder o, WebOrderStatus s) async {
    void put(WebOrder x) {
      final cur = state.value;
      if (cur == null) return;
      state = AsyncData(
        cur.copyWith(items: [for (final i in cur.items) i.id == x.id ? x : i]),
      );
    }

    put(o.withStatus(s));
    try {
      final msg = await ref.read(ordersRepositoryProvider).setStatus(o.id, s);
      ref.invalidate(orderStatsProvider);
      return msg;
    } catch (_) {
      put(o);
      rethrow;
    }
  }
}

final ordersProvider =
    AsyncNotifierProvider.autoDispose<OrdersNotifier, PagedState<WebOrder>>(
      OrdersNotifier.new,
    );

/// Counts for the 4 stat cards. The web counts the loaded page; we ask the
/// server per status (`total` of a 1-row page) so the numbers are exact.
class OrderStats {
  const OrderStats(this.total, this.pending, this.ready, this.completed);
  final int total, pending, ready, completed;
}

final orderStatsProvider = FutureProvider.autoDispose<OrderStats>((ref) async {
  final repo = ref.watch(ordersRepositoryProvider);
  Future<int> count(WebOrderStatus? s) async {
    final p = await repo.list(page: 1, pageSize: 1, status: s);
    return p.total ?? p.items.length;
  }

  final r = await Future.wait([
    count(null),
    count(WebOrderStatus.pending),
    count(WebOrderStatus.ready),
    count(WebOrderStatus.completed),
  ]);
  return OrderStats(r[0], r[1], r[2], r[3]);
});
