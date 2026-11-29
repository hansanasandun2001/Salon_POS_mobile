import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One page of a list answer.
class PageData<T> {
  const PageData({required this.items, this.total});
  final List<T> items;

  /// Total count when the backend says it, else null.
  final int? total;
}

/// Reads `{items: [...], total}` OR a bare list (the web accepts both).
PageData<T> parsePage<T>(
  dynamic raw,
  T Function(Map<String, dynamic> json) fromJson,
) {
  List<dynamic> rows = const [];
  int? total;
  if (raw is List) {
    rows = raw;
  } else if (raw is Map<String, dynamic>) {
    final r = raw['items'] ?? raw['data'] ?? raw['results'];
    if (r is List) rows = r;
    final t = raw['total'] ?? raw['total_count'];
    if (t is num) total = t.toInt();
  }
  return PageData(
    items: rows.whereType<Map<String, dynamic>>().map(fromJson).toList(),
    total: total,
  );
}

/// What a paged list screen shows.
class PagedState<T> {
  const PagedState({
    required this.items,
    required this.page,
    required this.hasMore,
    this.total,
    this.loadingMore = false,
    this.loadMoreFailed = false,
  });

  final List<T> items;
  final int page;
  final bool hasMore;
  final int? total;
  final bool loadingMore;
  final bool loadMoreFailed;

  PagedState<T> copyWith({
    List<T>? items,
    int? page,
    bool? hasMore,
    int? total,
    bool? loadingMore,
    bool? loadMoreFailed,
  }) => PagedState(
    items: items ?? this.items,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    total: total ?? this.total,
    loadingMore: loadingMore ?? this.loadingMore,
    loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
  );
}

/// Base class of every list screen's state. Subclass: set [idOf], [fetch];
/// call `ref.watch(filters)` in an overridden `build` to reload on filters.
abstract class PagedNotifier<T> extends AsyncNotifier<PagedState<T>> {
  int get pageSize => 20;

  /// Loads page [page] (1-based). Use `ref.read` for filters here.
  Future<PageData<T>> fetch(int page);

  String idOf(T item);

  @override
  Future<PagedState<T>> build() async {
    final d = await fetch(1);
    return _state(d, 1, const []);
  }

  PagedState<T> _state(PageData<T> d, int page, List<T> before) {
    final all = [...before, ...d.items];
    final more = d.total != null
        ? all.length < d.total!
        : d.items.length >= pageSize;
    return PagedState(
      items: all,
      page: page,
      hasMore: d.items.isNotEmpty && more,
      total: d.total,
    );
  }

  /// Pull-to-refresh.
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // The screen shows the error state itself.
    }
  }

  Future<void> loadMore() async {
    final s = state.value;
    if (s == null || !s.hasMore || s.loadingMore) return;
    state = AsyncData(s.copyWith(loadingMore: true, loadMoreFailed: false));
    try {
      final d = await fetch(s.page + 1);
      // Backend ignored `page` and sent the same rows again: stop.
      final known = s.items.map(idOf).toSet();
      final fresh = d.items.where((i) => !known.contains(idOf(i))).toList();
      if (fresh.isEmpty) {
        state = AsyncData(s.copyWith(hasMore: false, loadingMore: false));
        return;
      }
      state = AsyncData(
        _state(PageData(items: fresh, total: d.total), s.page + 1, s.items),
      );
    } catch (_) {
      state = AsyncData(s.copyWith(loadingMore: false, loadMoreFailed: true));
    }
  }
}
