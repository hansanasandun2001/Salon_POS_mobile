import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/db/cache_dao.dart';
import 'package:pos/core/db/meta_dao.dart';
import 'package:pos/core/db/outbox_dao.dart';
import 'package:pos/core/db/tables.dart';

void main() {
  late AppDatabase db;
  late MetaDao meta;
  late OutboxDao outbox;
  late CacheDao cache;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    meta = MetaDao(db);
    outbox = OutboxDao(db, meta);
    cache = CacheDao(db, meta);
  });

  tearDown(() => db.close());

  Future<OutboxRow> add(String biz) => outbox.enqueue(
    businessId: biz,
    module: 'salon',
    type: 'salon.checkout',
    payloadJson: '{}',
  );

  group('OutboxDao', () {
    test('enqueue gives unique ids and counting local numbers', () async {
      final a = await add('b1');
      final b = await add('b1');
      expect(a.id, isNot(b.id));
      expect(a.localNumber, endsWith('-0001'));
      expect(b.localNumber, endsWith('-0002'));
      expect(a.status, OutboxStatus.pending);
    });

    test('pending count only counts the given business', () async {
      await add('b1');
      await add('b1');
      await add('b2');
      expect(await outbox.watchPendingCount('b1').first, 2);
    });

    test(
      'nextDue returns oldest and skips rows waiting for back-off',
      () async {
        final a = await add('b1');
        final b = await add('b1');
        final now = DateTime.now();
        await outbox.reschedule(
          a.id,
          attempts: 1,
          at: now.add(const Duration(minutes: 5)),
        );
        expect((await outbox.nextDue('b1', now))!.id, b.id);
        final later = now.add(const Duration(minutes: 6));
        expect((await outbox.nextDue('b1', later))!.id, a.id);
      },
    );

    test('failed → retry → pending again', () async {
      final a = await add('b1');
      await outbox.markFailed(a.id, 'Out of stock');
      expect(
        (await outbox.watchFailed('b1').first).single.lastError,
        'Out of stock',
      );
      await outbox.retry(a.id);
      expect(await outbox.watchFailed('b1').first, isEmpty);
      expect(await outbox.nextDue('b1', DateTime.now()), isNotNull);
    });

    test('resetStuckSyncing puts syncing rows back to pending', () async {
      final a = await add('b1');
      await outbox.markSyncing(a.id);
      expect(await outbox.nextDue('b1', DateTime.now()), isNull);
      await outbox.resetStuckSyncing();
      expect((await outbox.nextDue('b1', DateTime.now()))!.id, a.id);
    });

    test('done rows leave the pending count', () async {
      final a = await add('b1');
      await outbox.markDone(a.id, serverId: '9', serverNumber: 'INV-9');
      expect(await outbox.watchPendingCount('b1').first, 0);
    });
  });

  group('CacheDao', () {
    test('replaceCollection replaces and search filters', () async {
      await cache.replaceCollection('b1', 'salon.services', const [
        CacheItem(id: '1', json: '{}', searchText: 'Hair Cut', sortKey: 'b'),
        CacheItem(id: '2', json: '{}', searchText: 'Facial', sortKey: 'a'),
      ]);
      var all = await cache.watchCollection('b1', 'salon.services').first;
      expect(all.map((e) => e.itemId), ['2', '1']);

      final hair = await cache
          .watchCollection('b1', 'salon.services', search: 'hair')
          .first;
      expect(hair.single.itemId, '1');

      await cache.replaceCollection('b1', 'salon.services', const [
        CacheItem(id: '3', json: '{}'),
      ]);
      all = await cache.watchCollection('b1', 'salon.services').first;
      expect(all.single.itemId, '3');
      expect(await cache.syncedAt('b1', 'salon.services'), isNotNull);
    });

    test('other business data is untouched', () async {
      await cache.replaceCollection('b1', 'c', const [
        CacheItem(id: '1', json: '{}'),
      ]);
      await cache.replaceCollection('b2', 'c', const [
        CacheItem(id: '2', json: '{}'),
      ]);
      expect((await cache.watchCollection('b1', 'c').first).single.itemId, '1');
    });
  });
}
