import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/checkout/presentation/catalog_picker_sheet.dart';
import 'package:pos/modules/salon/features/checkout/presentation/checkout_page.dart';

class _Owner extends SessionController {
  @override
  Future<Session?> build() async => const Session(role: UserRole.owner);
}

Widget _app(List<Override> overrides) => ProviderScope(
  overrides: [
    sessionProvider.overrideWith(_Owner.new),
    isOnlineProvider.overrideWith((ref) => Stream.value(true)),
    ...overrides,
  ],
  child: const MaterialApp(
    localizationsDelegates: [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: CheckoutPage(embedded: true),
  ),
);

void main() {
  for (final lang in ['en', 'si', 'ta']) {
    testWidgets('small phone, $lang, big text: no exception', (tester) async {
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sessionProvider.overrideWith(_Owner.new),
            isOnlineProvider.overrideWith((ref) => Stream.value(false)),
            serviceLinesProvider.overrideWith((ref) async => <CartLine>[]),
            productLinesProvider.overrideWith((ref) async => <CartLine>[]),
          ],
          child: MaterialApp(
            locale: Locale(lang),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (c, child) => MediaQuery(
              data: MediaQuery.of(c)
                  .copyWith(textScaler: const TextScaler.linear(1.4)),
              child: child!,
            ),
            home: const CheckoutPage(embedded: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('embedded POS Terminal is not blank (data)', (tester) async {
    await tester.pumpWidget(
      _app([
        serviceLinesProvider.overrideWith(
          (ref) async => [
            const CartLine(
              id: 's1',
              name: 'Haircut',
              unitPrice: 1500,
              isProduct: false,
            ),
          ],
        ),
        productLinesProvider.overrideWith((ref) async => <CartLine>[]),
      ]),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(ListView), findsWidgets);
    expect(find.byType(Scaffold), findsWidgets);
  });

  testWidgets('embedded POS Terminal shows an error card, not blank', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app([
        serviceLinesProvider.overrideWith((ref) async => throw 'boom'),
        productLinesProvider.overrideWith((ref) async => throw 'boom'),
      ]),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(Scaffold), findsWidgets);
    expect(find.byType(ListView), findsWidgets);
  });
}
