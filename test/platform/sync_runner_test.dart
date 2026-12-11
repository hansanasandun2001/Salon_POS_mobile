import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/db/id_map_dao.dart';
import 'package:pos/core/db/meta_dao.dart';
import 'package:pos/core/db/outbox_dao.dart';
import 'package:pos/core/db/tables.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/sync/connectivity.dart';
import 'package:pos/core/sync/outbox_handler.dart';
import 'package:pos/core/sync/sync_engine.dart';
import 'package:pos/platform/sync/sync_providers.dart';

class _Owner extends SessionController {
  @override
  Future<Session?> build() async =>
      const Session(role: UserRole.owner, businessId: 'b1');
}

class _NoApi implements ApiClient {
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Fails with "no internet" while [offline] is true.
class _Handler extends OutboxHandler {
  bool offline = true;
  @override
  String get type => 'salon.checkout';
  @override
  Future<OutboxResult> send(OutboxRow row, SyncContext ctx) async {
    if (offline) {
      throw const ApiException(type: ApiErrorType.network, message: 'off');
    }
    return const OutboxResult(serverId: 's1', serverNumber: 'INV-1');
  }
}

void main() {
  test('runs after login, and again when the phone is back online', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final outbox = OutboxDao(db, MetaDao(db));
    final handler = _Handler();
    final online = StreamController<bool>();
    addTearDown(online.close);
    var now = DateTime(2026, 12, 9, 10);
    final row = await outbox.enqueue(
      businessId: 'b1',
      module: 'salon',
      type: 'salon.checkout',
      payloadJson: '{}',
      now: now,
    );

    final c = ProviderContainer(
      overrides: [
        sessionProvider.overrideWith(_Owner.new),
        isOnlineProvider.overrideWith((ref) => online.stream),
        syncEngineProvider.overrideWith(
          (ref) => SyncEngine(
            outbox: outbox,
            ids: IdMapDao(db),
            api: _NoApi(),
            handlers: [handler],
            businessId: () => 'b1',
            clock: () => now,
          ),
        ),
      ],
    );
    addTearDown(c.dispose);
    await c.read(sessionProvider.future);
    // Like HomeShell: a listener keeps the runner (and its triggers) active.
    c.listen(syncRunnerProvider, (_, _) {});
    await pumpEventQueue();
    // First run (logged in) hit "no internet": still pending.
    expect((await outbox.byId(row.id))!.status, OutboxStatus.pending);

    online.add(false);
    await pumpEventQueue();
    handler.offline = false;
    now = now.add(const Duration(minutes: 1)); // back-off over
    online.add(true);
    await pumpEventQueue(times: 50);
    final st = c.read(syncRunnerProvider);
    final r = await outbox.byId(row.id);
    expect(
      (await outbox.byId(row.id))!.status,
      OutboxStatus.done,
      reason: 'last=${st.last?.stop} attempts=${r!.attempts}',
    );
    expect(c.read(syncRunnerProvider).last!.sent, 1);
  });
}
