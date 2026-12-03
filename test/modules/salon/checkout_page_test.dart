import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/state/deferred_start.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:pos/core/theme/app_theme.dart';
import 'package:pos/core/theme/palette_scope.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/checkout/presentation/checkout_page.dart';
import 'package:pos/modules/salon/features/checkout/presentation/pos_providers.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_bottom_bar.dart';

class _Owner extends SessionController {
  @override
  Future<Session?> build() async => const Session(role: UserRole.owner);
}

const _products = [
  CartLine(
    id: 'p1',
    name: 'Argan Shampoo',
    unitPrice: 2500,
    isProduct: true,
    maxQuantity: 3,
    category: 'Hair Care',
    sku: 'SH-001',
  ),
  CartLine(
    id: 'p2',
    name: 'Old Gel',
    unitPrice: 900,
    isProduct: true,
    maxQuantity: 0,
    category: 'Styling',
    sku: 'GL-002',
  ),
];
const _services = [
  CartLine(id: 's1', name: 'Haircut', unitPrice: 1500, isProduct: false),
];

/// The REAL app theme is used on purpose: the blank POS screen came from the
/// theme's button size, which the default test theme does not have.
Widget _app({
  List<Override> overrides = const [],
  String lang = 'en',
  double textScale = 1,
  bool dark = false,
  bool online = true,
}) => ProviderScope(
  overrides: [
    sessionProvider.overrideWith(_Owner.new),
    isOnlineProvider.overrideWith((ref) => Stream.value(online)),
    // No 3 s start-up wait (and no pending timer) in widget tests.
    deferredStartProvider.overrideWith((ref) => Future.value()),
    ...overrides,
  ],
  child: MaterialApp(
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    locale: Locale(lang),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (c, child) => PaletteScope(
      child: MediaQuery(
        data: MediaQuery.of(c)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
    ),
    home: const CheckoutPage(embedded: true),
  ),
);

List<Override> _data() => [
  serviceLinesProvider.overrideWith((ref) async => _services),
  productLinesProvider.overrideWith((ref) async => _products),
];

/// The page's own vertical scroll view (not the chip row).
final _page = find.byType(Scrollable).first;

void main() {
  for (final lang in ['en', 'si', 'ta']) {
    for (final dark in [false, true]) {
      testWidgets('small phone, $lang, dark=$dark, big text: renders', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(720, 1280);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _app(
            overrides: _data(),
            lang: lang,
            textScale: 1.4,
            dark: dark,
            online: false,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(PosBottomBar), findsOneWidget);
        // Scroll through the whole page: every section must lay out.
        await tester.scrollUntilVisible(
          find.text('Argan Shampoo'),
          200,
          scrollable: _page,
        );
        await tester.dragUntilVisible(
          find.byIcon(Icons.restart_alt_rounded),
          find.byType(ListView),
          const Offset(0, -300),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('catalog: tabs with counts, SKU, stock, out of stock', (
    tester,
  ) async {
    await tester.pumpWidget(_app(overrides: _data()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Retail Products (2)'), findsOneWidget);
    expect(find.text('Extra Services (1)'), findsOneWidget);
    expect(find.textContaining('SKU: SH-001'), findsOneWidget);
    expect(find.textContaining('3 in stock'), findsOneWidget);
    expect(find.textContaining('Out of stock'), findsOneWidget);
    // Category chips: All + 2 categories.
    expect(find.byType(ChoiceChip), findsNWidgets(3));
  });

  testWidgets('add, Cash Full, Complete becomes possible', (tester) async {
    await tester.pumpWidget(_app(overrides: _data()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Add').first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Cart (1)'),
      200,
      scrollable: _page,
    );
    expect(find.text('Cart (1)'), findsOneWidget);

    PosBottomBar bar() => tester.widget(find.byType(PosBottomBar));
    expect(bar().onComplete, isNull, reason: 'not paid yet');

    await tester.scrollUntilVisible(
      find.text('Cash Full'),
      200,
      scrollable: _page,
    );
    // Let the "Added: ..." snackbar close: it floats over the chips.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cash Full'));
    await tester.pumpAndSettle();
    expect(bar().grandTotal, 2500);
    expect(bar().onComplete, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bad phone blocks Complete; note chips append once', (
    tester,
  ) async {
    await tester.pumpWidget(_app(overrides: _data()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Add').first);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    PosBottomBar bar() => tester.widget(find.byType(PosBottomBar));
    Future<void> tapVisible(Finder f) async {
      // Centre it: away from the header and the sticky bottom bar.
      await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    // Notes chips: "; " separator, no duplicates.
    await tester.scrollUntilVisible(
      find.text('Patch test required next visit'),
      200,
      scrollable: _page,
    );
    await tapVisible(find.widgetWithText(ActionChip, 'Allergy reaction noted'));
    await tapVisible(
      find.widgetWithText(ActionChip, 'Patch test required next visit'),
    );
    await tapVisible(find.widgetWithText(ActionChip, 'Allergy reaction noted'));
    await tester.pump();
    final notes = tester
        .widgetList<TextField>(find.byType(TextField))
        .map((f) => f.controller?.text ?? '')
        .firstWhere((s) => s.contains('Allergy'));
    expect(notes, 'Allergy reaction noted; Patch test required next visit');

    // Pay in full, then type a bad phone: Complete is disabled.
    await tester.scrollUntilVisible(
      find.text('Cash Full'),
      200,
      scrollable: _page,
    );
    await tapVisible(find.text('Cash Full'));
    expect(bar().onComplete, isNotNull);
    await tester.scrollUntilVisible(
      find.textContaining('WhatsApp receipt'),
      -200,
      scrollable: _page,
    );
    final phone = find.ancestor(
      of: find.textContaining('WhatsApp receipt'),
      matching: find.byType(TextField),
    );
    await tester.enterText(phone, '123');
    await tester.pumpAndSettle();
    expect(find.textContaining('valid Sri Lankan number'), findsOneWidget);
    expect(bar().onComplete, isNull);
    await tester.enterText(phone, '0711415147');
    await tester.pumpAndSettle();
    expect(bar().onComplete, isNotNull);
  });

  testWidgets('search by SKU filters the list', (tester) async {
    await tester.pumpWidget(_app(overrides: _data()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'gl-002');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Old Gel'), findsOneWidget);
    expect(find.text('Argan Shampoo'), findsNothing);
  });

  testWidgets('load error shows an error card, never blank', (tester) async {
    await tester.pumpWidget(
      _app(
        overrides: [
          serviceLinesProvider.overrideWith((ref) async => throw 'boom'),
          productLinesProvider.overrideWith((ref) async => throw 'boom'),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    expect(find.byType(PosBottomBar), findsOneWidget);
  });

  test('catalogMatches: name, SKU, category', () {
    expect(catalogMatches(_products[0], search: 'argan'), isTrue);
    expect(catalogMatches(_products[0], search: 'sh-0'), isTrue);
    expect(catalogMatches(_products[0], category: 'Styling'), isFalse);
  });
}
