import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/data/json_read.dart';
import 'package:pos/core/data/paged.dart';
import 'package:pos/core/widgets/lists/paged_list_view.dart';
import 'package:pos/l10n/app_localizations.dart';

class _Notifier extends PagedNotifier<int> {
  _Notifier(this.pages);
  final List<List<int>> pages;
  int calls = 0;

  @override
  int get pageSize => 2;

  @override
  Future<PageData<int>> fetch(int page) async {
    calls++;
    return PageData(items: page <= pages.length ? pages[page - 1] : const []);
  }

  @override
  String idOf(int item) => '$item';
}

void main() {
  test('parsePage accepts a bare list and {items,total}', () {
    expect(
      parsePage([
        {'a': 1},
      ], (j) => j['a']).items,
      [1],
    );
    final p = parsePage({
      'items': [
        {'a': 2},
      ],
      'total': 9,
    }, (j) => j['a']);
    expect(p.items, [2]);
    expect(p.total, 9);
  });

  test('J readers accept snake and camel keys and bad types', () {
    final m = {'total_spent': '12.5', 'totalVisits': 3, 'ok': 'true'};
    expect(J.number(m, ['totalSpent', 'total_spent']), 12.5);
    expect(J.integer(m, ['totalVisits']), 3);
    expect(J.boolean(m, ['ok']), isTrue);
    expect(J.str(m, ['missing'], 'x'), 'x');
  });

  test('load more adds pages and stops when the server repeats rows', () async {
    final n = _Notifier([
      [1, 2],
      [3, 4],
      [3, 4], // server ignores `page` and repeats
    ]);
    final provider = AsyncNotifierProvider<_Notifier, PagedState<int>>(() => n);
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await c.read(provider.future);
    expect(c.read(provider).value!.items, [1, 2]);
    await c.read(provider.notifier).loadMore();
    expect(c.read(provider).value!.items, [1, 2, 3, 4]);
    await c.read(provider.notifier).loadMore();
    expect(c.read(provider).value!.hasMore, isFalse);
  });

  testWidgets('PagedListView shows empty, error and items', (tester) async {
    Future<void> pump(AsyncValue<PagedState<int>> v) => tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PagedListView<int>(
            value: v,
            onRefresh: () async {},
            onLoadMore: () {},
            itemBuilder: (_, i) => Text('row $i'),
          ),
        ),
      ),
    );
    await pump(
      const AsyncData(PagedState(items: [7, 8], page: 1, hasMore: false)),
    );
    expect(find.text('row 7'), findsOneWidget);
    await pump(
      const AsyncData(PagedState<int>(items: [], page: 1, hasMore: false)),
    );
    expect(find.text('No results'), findsOneWidget);
    await pump(AsyncError<PagedState<int>>('x', StackTrace.empty));
    expect(find.text('Retry'), findsOneWidget);
  });
}
