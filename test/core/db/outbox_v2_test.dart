import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/db/id_map_dao.dart';
import 'package:pos/core/db/meta_dao.dart';
import 'package:pos/core/db/outbox_dao.dart';
import 'package:pos/core/db/tables.dart';

void main() {
  late AppDatabase db;
  late OutboxDao outbox;
  late IdMapDao ids;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    outbox = OutboxDao(db, MetaDao(db));
    ids = IdMapDao(db);
  });
  tearDown(() => db.close());

  Future<OutboxRow> add({String? dependsOn, DateTime? now, String? id}) =>
      outbox.enqueue(
        businessId: 'b1',
        module: 'salon',
        type: 'salon.checkout',
        payloadJson: '{}',
        dependsOn: dependsOn,
        now: now,
        id: id,
      );

  test(
    'offline number: OFF-<device>-<yyyyMMdd>-<seq>, counter per day',
    () async {
      final d1 = DateTime(2026, 12, 9, 10);
      final a = await add(now: d1);
      final b = await add(now: d1);
      final c = await add(now: DateTime(2026, 12, 10, 9));
      expect(
        a.localNumber,
        matches(RegExp(r'^OFF-[0-9a-f]{4}-20261209-0001$')),
      );
      expect(b.localNumber, endsWith('-20261209-0002'));
      expect(c.localNumber, endsWith('-20261210-0001'));
    },
  );

  test('a bill waits for its offline customer, then goes', () async {
    final now = DateTime.now();
    final bill = await add(dependsOn: 'tmp-c1', now: now);
    expect(
      await outbox.nextDue('b1', now),
      isNull,
      reason: 'customer not synced',
    );
    await ids.put('b1', 'tmp-c1', 'srv-9');
    expect((await outbox.nextDue('b1', now))!.id, bill.id);
    expect(await ids.resolve('b1', 'tmp-c1'), 'srv-9');
  });

  test(
    'needs check is not sent again, counts as unsynced, shows in problems',
    () async {
      final a = await add();
      await outbox.markNeedsCheck(a.id, 'timeout');
      expect(await outbox.nextDue('b1', DateTime.now()), isNull);
      expect(await outbox.unsyncedCount('b1'), 1);
      expect(
        (await outbox.watchProblems('b1').first).single.status,
        OutboxStatus.needsCheck,
      );
      await outbox.retry(a.id);
      expect((await outbox.nextDue('b1', DateTime.now()))!.id, a.id);
    },
  );

  test(
    'synced with warning stays in problems until dismissed; not purged',
    () async {
      final a = await add();
      await outbox.markDone(
        a.id,
        serverId: 's1',
        serverNumber: 'INV-1',
        warning: 'stock_negative',
      );
      expect(await outbox.unsyncedCount('b1'), 0);
      expect(
        (await outbox.watchProblems('b1').first).single.warning,
        'stock_negative',
      );
      await (db.update(db.outbox))
          .write(OutboxCompanion(updatedAt: Value(DateTime(2020))));
      expect(await outbox.purgeDone(), 0);
      await outbox.dismissWarning(a.id);
      expect(await outbox.watchProblems('b1').first, isEmpty);
    },
  );

  test('logout wipe keeps unsent sales, drops cache and sent rows', () async {
    final unsent = await add();
    final sent = await add();
    await outbox.markDone(sent.id, serverId: 's', serverNumber: 'INV-1');
    await ids.put('b1', 'tmp-c', 'srv-c');
    await db.wipe();
    expect(await outbox.byId(unsent.id), isNotNull);
    expect(await outbox.byId(sent.id), isNull);
    expect(await ids.resolve('b1', 'tmp-c'), 'srv-c');
  });

  test('rows of another user are not due for this user', () async {
    final mine = await outbox.enqueue(
      businessId: 'b1',
      module: 'salon',
      type: 'salon.checkout',
      payloadJson: '{}',
      userId: 'u2',
    );
    final now = DateTime.now();
    expect(await outbox.nextDue('b1', now, userId: 'u1'), isNull);
    expect((await outbox.nextDue('b1', now, userId: 'u2'))!.id, mine.id);
  });

  test('migration v1 -> v2 keeps old rows and adds the new columns', () async {
    final raw = NativeDatabase.memory(
      setup: (s) {
        s.execute(
          'CREATE TABLE outbox (id TEXT NOT NULL PRIMARY KEY, business_id TEXT NOT NULL, '
          'module TEXT NOT NULL, type TEXT NOT NULL, payload_json TEXT NOT NULL, '
          "local_number TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'pending', "
          'attempts INTEGER NOT NULL DEFAULT 0, last_error TEXT, next_attempt_at INTEGER, '
          'server_id TEXT, server_number TEXT, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL)',
        );
        s.execute(
          'CREATE TABLE cache_entries (business_id TEXT NOT NULL, collection TEXT NOT NULL, '
          "item_id TEXT NOT NULL, json TEXT NOT NULL, search_text TEXT NOT NULL DEFAULT '', "
          "sort_key TEXT NOT NULL DEFAULT '', updated_at INTEGER NOT NULL, "
          'PRIMARY KEY (business_id, collection, item_id))',
        );
        s.execute(
          'CREATE TABLE meta ("key" TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL)',
        );
        s.execute(
          "INSERT INTO outbox (id, business_id, module, type, payload_json, local_number, "
          "created_at, updated_at) VALUES ('old1', 'b1', 'salon', 'salon.checkout', '{}', "
          "'OFF-abcd-0001', 1, 1)",
        );
        s.execute('PRAGMA user_version = 1');
      },
    );
    final old = AppDatabase(raw);
    addTearDown(old.close);
    final dao = OutboxDao(old, MetaDao(old));
    final row = await dao.byId('old1');
    expect(row!.localNumber, 'OFF-abcd-0001');
    expect(row.dependsOn, isNull);
    await IdMapDao(old).put('b1', 'tmp-x', 'srv-x');
    expect(await IdMapDao(old).resolve('b1', 'tmp-x'), 'srv-x');
  });
}
