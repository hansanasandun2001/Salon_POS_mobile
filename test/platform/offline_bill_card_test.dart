import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/db/tables.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/sync/offline_bill_card.dart';

OutboxRow _row(String status, {String? warning, String? error}) => OutboxRow(
  id: 'r1',
  businessId: 'b1',
  userId: 'u1',
  module: 'salon',
  type: 'salon.checkout',
  payloadJson: '{}',
  localNumber: 'OFF-ab12-20261209-0001',
  status: status,
  attempts: 0,
  lastError: error,
  warning: warning,
  createdAt: DateTime(2026, 12, 9, 10),
  updatedAt: DateTime(2026, 12, 9, 10),
);

Future<AppLocalizations> _pump(
  WidgetTester tester,
  OutboxRow row, {
  bool canDelete = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: OfflineBillCard(
          row: row,
          canDelete: canDelete,
          onSendAgain: () {},
          onOnServer: () {},
          onDismiss: () {},
          onDelete: () {},
        ),
      ),
    ),
  );
  return lookupAppLocalizations(const Locale('en'));
}

void main() {
  testWidgets('failed: send again + delete (owner), reason shown', (t) async {
    final l = await _pump(t, _row(OutboxStatus.failed, error: 'Bad product'));
    expect(find.text(l.syncStatusFailed), findsOneWidget);
    expect(find.text('Bad product'), findsOneWidget);
    expect(find.text(l.syncSendAgain), findsOneWidget);
    expect(find.text(l.syncDelete), findsOneWidget);
  });

  testWidgets('failed, staff without permission: no delete', (t) async {
    final l = await _pump(t, _row(OutboxStatus.failed), canDelete: false);
    expect(find.text(l.syncDelete), findsNothing);
  });

  testWidgets('needs check: help text, "It is on the server", no delete', (
    t,
  ) async {
    final l = await _pump(t, _row(OutboxStatus.needsCheck));
    expect(find.text(l.syncCheckHelp), findsOneWidget);
    expect(find.text(l.syncOnServer), findsOneWidget);
    expect(find.text(l.syncDelete), findsNothing, reason: 'may be on server');
  });

  testWidgets('synced with a note: stock + price text, only OK', (t) async {
    final l = await _pump(
      t,
      _row(OutboxStatus.done, warning: 'stock_negative,price_changed'),
    );
    expect(find.text('${l.syncWarnStock}\n${l.syncWarnPrice}'), findsOneWidget);
    expect(find.text(l.syncOk), findsOneWidget);
    expect(find.text(l.syncSendAgain), findsNothing);
  });
}
