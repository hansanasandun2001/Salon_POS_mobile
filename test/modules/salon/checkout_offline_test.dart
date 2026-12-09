import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/db/cache_dao.dart';
import 'package:pos/core/db/meta_dao.dart';
import 'package:pos/core/db/outbox_dao.dart';
import 'package:pos/core/state/deferred_start.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:pos/core/sync/sync_engine.dart';
import 'package:pos/core/theme/app_theme.dart';
import 'package:pos/core/theme/palette_scope.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/data/offline_checkout.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/checkout/presentation/checkout_page.dart';
import 'package:pos/modules/salon/features/checkout/presentation/pos_providers.dart';
import 'package:pos/modules/salon/features/checkout/presentation/receipt_page.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_bottom_bar.dart';
import 'package:pos/platform/sync/sync_providers.dart';

class _Owner extends SessionController {
  @override
  Future<Session?> build() async =>
      const Session(role: UserRole.owner, businessId: 'b1');
}

class _Runner extends SyncRunner {
  int soon = 0;
  @override
  SyncStatus build() => const SyncStatus();
  @override
  void syncSoon() => soon++;
  @override
  Future<SyncRunResult> syncNow({bool manual = false}) async =>
      const SyncRunResult(SyncStop.skipped);
}

void main() {
  testWidgets(
    'no internet: walk-in cash sale saved offline, receipt shows OFF number',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final meta = MetaDao(db);
      final outbox = OutboxDao(db, meta);
      final store = OfflineCheckoutStore(
        outbox: outbox,
        cache: CacheDao(db, meta),
        businessId: 'b1',
      );
      final runner = _Runner();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sessionProvider.overrideWith(_Owner.new),
            isOnlineProvider.overrideWith((ref) => Stream.value(false)),
            deferredStartProvider.overrideWith((ref) => Future.value()),
            serviceLinesProvider.overrideWith(
              (ref) async => const [
                CartLine(
                  id: 's1',
                  name: 'Cut',
                  unitPrice: 1500,
                  isProduct: false,
                ),
              ],
            ),
            productLinesProvider.overrideWith(
              (ref) async => const [
                CartLine(
                  id: 'p1',
                  name: 'Gel',
                  unitPrice: 900,
                  isProduct: true,
                  maxQuantity: 5,
                ),
              ],
            ),
            offlineCheckoutStoreProvider.overrideWithValue(store),
            syncRunnerProvider.overrideWith(() => runner),
            // Header badge (drift streams leave timers in widget tests).
            pendingCountProvider.overrideWith((ref) => Stream.value(0)),
            syncProblemCountProvider.overrideWith((ref) => Stream.value(0)),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (c, child) => PaletteScope(child: child!),
            home: const CheckoutPage(embedded: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final t = lookupAppLocalizations(const Locale('en'));
      expect(find.text(t.coOfflineSaleNote), findsOneWidget);

      await tester.tap(find.text('+ Add').first);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      final page = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Cash Full'),
        200,
        scrollable: page,
      );
      await Scrollable.ensureVisible(
        tester.element(find.text('Cash Full')),
        alignment: 0.5,
      );
      await tester.pump();
      await tester.tap(find.text('Cash Full'));
      await tester.pumpAndSettle();

      final pay = tester
          .widget<PosBottomBar>(find.byType(PosBottomBar))
          .onComplete;
      expect(
        pay,
        isNotNull,
        reason:
            'total=${tester.widget<PosBottomBar>(find.byType(PosBottomBar)).grandTotal}',
      );
      pay!();
      await tester.pumpAndSettle();

      expect(find.byType(ReceiptPage), findsOneWidget);
      final receipt = tester.widget<ReceiptPage>(find.byType(ReceiptPage));
      expect(receipt.invoice.isOffline, isTrue);
      expect(
        find.text(t.coOfflineReceiptNote(receipt.invoice.number)),
        findsOneWidget,
      );
      expect(await outbox.unsyncedCount('b1'), 1);
      expect(runner.soon, 1);
    },
  );
}
