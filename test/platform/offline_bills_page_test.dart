import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/db/database_providers.dart';
import 'package:pos/core/db/meta_dao.dart';
import 'package:pos/core/db/outbox_dao.dart';
import 'package:pos/core/db/tables.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/sync/offline_bills_page.dart';
import 'package:pos/platform/sync/sync_providers.dart';

class _Owner extends SessionController {
  @override
  Future<Session?> build() async =>
      const Session(role: UserRole.owner, businessId: 'b1', posType: 'salon');
}

class _IdleRunner extends SyncRunner {
  @override
  SyncStatus build() => const SyncStatus();
}

/// No drift streams (they leave timers in widget tests); records markDone.
class _Dao extends OutboxDao {
  _Dao(AppDatabase db, this.row) : super(db, MetaDao(db));
  final OutboxRow row;
  final done = <String>[];
  @override
  Stream<List<OutboxRow>> watchProblems(String businessId) =>
      Stream.value([row]);
  @override
  Future<void> markDone(
    String id, {
    String? serverId,
    String? serverNumber,
    String? warning,
  }) async => done.add(id);
}

final _row = OutboxRow(
  id: 'r1',
  businessId: 'b1',
  userId: '',
  module: 'salon',
  type: 'salon.checkout',
  payloadJson: '{}',
  localNumber: 'OFF-ab12-20261209-0004',
  status: OutboxStatus.needsCheck,
  attempts: 1,
  receiptJson: jsonEncode({'total': 2500, 'items': <Object>[]}),
  createdAt: DateTime(2026, 12, 9, 10, 30),
  updatedAt: DateTime(2026, 12, 9, 10, 30),
);

void main() {
  testWidgets('"It is on the server" asks first; Cancel keeps the bill', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final dao = _Dao(db, _row);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(_Owner.new),
          outboxDaoProvider.overrideWithValue(dao),
          pendingCountProvider.overrideWith((ref) => Stream.value(1)),
          isOnlineProvider.overrideWith((ref) => Stream.value(true)),
          syncRunnerProvider.overrideWith(_IdleRunner.new),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const OfflineBillsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final t = lookupAppLocalizations(const Locale('en'));

    // The card shows the amount and the time.
    expect(find.textContaining('Rs. 2,500.00'), findsOneWidget);

    await tester.tap(find.text(t.syncOnServer));
    await tester.pumpAndSettle();
    expect(find.text(t.syncOnServerTitle), findsOneWidget);
    expect(find.textContaining('OFF-ab12-20261209-0004'), findsWidgets);
    await tester.tap(find.text(t.cancel));
    await tester.pumpAndSettle();
    expect(dao.done, isEmpty, reason: 'cancel must not mark it sent');

    await tester.tap(find.text(t.syncOnServer));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.syncYesOnServer));
    await tester.pumpAndSettle();
    expect(dao.done, ['r1']);
  });
}
