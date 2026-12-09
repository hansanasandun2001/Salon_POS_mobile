import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/refunds/data/api_refund_repository.dart';
import 'package:pos/modules/salon/features/refunds/presentation/refund_page.dart';
import 'package:pos/modules/salon/features/refunds/presentation/refund_receipt_page.dart';

class _Owner extends SessionController {
  @override
  Future<Session?> build() async =>
      const Session(role: UserRole.owner, userEmail: 'owner@x.lk');
}

const _bill = Invoice(
  id: 'inv-1',
  number: 'INV-2026-0005',
  total: 3300,
  paid: 3300,
  createdAt: '2026-12-09T10:00:00',
  items: [
    InvoiceItem(name: 'Cut', quantity: 1, unitPrice: 1500, total: 1500),
    InvoiceItem(name: 'Gel', quantity: 2, unitPrice: 900, total: 1800),
  ],
);

Future<(FakeRefundRepository, AppLocalizations)> _open(
  WidgetTester tester,
  DateTime now,
) async {
  final repo = FakeRefundRepository();
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionProvider.overrideWith(_Owner.new),
        isOnlineProvider.overrideWith((ref) => Stream.value(true)),
        refundRepositoryProvider.overrideWithValue(repo),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RefundPage(invoice: _bill, now: now),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (repo, lookupAppLocalizations(const Locale('en')));
}

void main() {
  testWidgets('partial refund: 1 Gel -> confirm -> refund receipt', (
    tester,
  ) async {
    final (repo, t) = await _open(tester, DateTime(2026, 12, 10));
    await tester.tap(find.byIcon(Icons.add_circle_outline).last); // Gel +1
    await tester.pump();
    await tester.tap(find.text('${t.refundButton} Rs. 900.00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.refundButton).last); // confirm dialog
    await tester.pumpAndSettle();
    expect(find.byType(RefundReceiptPage), findsOneWidget);
    final saved = (await repo.history('inv-1')).single;
    expect(saved.amount, 900);
    expect(saved.reason, t.refundReasonWrong);
  });

  testWidgets('older than 7 days: warning and nothing is sent', (tester) async {
    final (repo, t) = await _open(tester, DateTime(2026, 12, 20));
    expect(find.text(t.refundTooOld), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add_circle_outline).first);
    await tester.pump();
    await tester.tap(find.text('${t.refundButton} Rs. 1,500.00'));
    await tester.pumpAndSettle();
    expect(await repo.history('inv-1'), isEmpty);
  });
}
