import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/db/id_map_dao.dart';
import 'package:pos/core/db/meta_dao.dart';
import 'package:pos/core/db/outbox_dao.dart';
import 'package:pos/core/db/tables.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/sync/outbox_handler.dart';
import 'package:pos/core/sync/sync_engine.dart';

class _NoApi implements ApiClient {
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Fake server: keeps invoices by Idempotency-Key (row id) like the backend
/// should, and can be told to fail.
class _Server {
  final invoices = <String, String>{}; // key -> invoice number
  final customers = <String, String>{}; // phone -> id
  final List<ApiException> failNext = [];
  String? warnNext;
  final seenCustomerIds = <String>[];
}

class _BillHandler extends OutboxHandler {
  _BillHandler(this.s, {this.safe = false});
  final _Server s;
  final bool safe;
  @override
  String get type => 'salon.checkout';
  @override
  bool get safeToResendAfterTimeout => safe;
  @override
  Future<OutboxResult> send(OutboxRow row, SyncContext ctx) async {
    if (s.failNext.isNotEmpty) throw s.failNext.removeAt(0);
    final body = jsonDecode(row.payloadJson) as Map<String, dynamic>;
    final cust = body['customer_id'] as String?;
    if (cust != null) {
      final real = cust.startsWith('tmp-')
          ? await ctx.resolveTempId(cust)
          : cust;
      s.seenCustomerIds.add(real!);
    }
    final n = s.invoices.putIfAbsent(
      row.id,
      () => 'INV-${s.invoices.length + 1}',
    );
    final w = s.warnNext;
    s.warnNext = null;
    return OutboxResult(serverId: 'id-$n', serverNumber: n, warning: w);
  }
}

class _CustomerHandler extends OutboxHandler {
  _CustomerHandler(this.s);
  final _Server s;
  @override
  String get type => 'salon.customer';
  @override
  bool get safeToResendAfterTimeout => true;
  @override
  Future<OutboxResult> send(OutboxRow row, SyncContext ctx) async {
    final phone = (jsonDecode(row.payloadJson) as Map)['phone'] as String;
    final id = s.customers.putIfAbsent(
      phone,
      () => 'c${s.customers.length + 1}',
    );
    return OutboxResult(serverId: id, mapsTempId: row.id);
  }
}

ApiException _err(ApiErrorType t) => ApiException(type: t, message: '$t');

void main() {
  late AppDatabase db;
  late OutboxDao outbox;
  late _Server server;
  late DateTime now;
  String? biz;

  SyncEngine engine({bool safe = false}) => SyncEngine(
    outbox: outbox,
    ids: IdMapDao(db),
    api: _NoApi(),
    handlers: [
      _BillHandler(server, safe: safe),
      _CustomerHandler(server),
    ],
    businessId: () => biz,
    clock: () => now,
  );

  Future<OutboxRow> bill({String b = 'b1', String? customerId}) =>
      outbox.enqueue(
        businessId: b,
        module: 'salon',
        type: 'salon.checkout',
        payloadJson: jsonEncode({'customer_id': ?customerId}),
        dependsOn: customerId != null && customerId.startsWith('tmp-')
            ? customerId
            : null,
        now: now,
      );

  Future<OutboxRow> row(String id) async => (await outbox.byId(id))!;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    outbox = OutboxDao(db, MetaDao(db));
    server = _Server();
    now = DateTime(2026, 12, 9, 10);
    biz = 'b1';
  });
  tearDown(() => db.close());

  test(
    'success: every bill sent once, oldest first, both numbers kept',
    () async {
      final a = await bill();
      final b = await bill();
      final r = await engine().run();
      expect(r.stop, SyncStop.done);
      expect(r.sent, 2);
      expect((await row(a.id)).serverNumber, 'INV-1');
      expect((await row(b.id)).serverNumber, 'INV-2');
      expect((await row(a.id)).localNumber, startsWith('OFF-'));
    },
  );

  test('no internet: waits with back-off, never fails, run stops', () async {
    final a = await bill();
    await bill();
    server.failNext.add(_err(ApiErrorType.network));
    final r = await engine().run();
    expect(r.stop, SyncStop.network);
    final x = await row(a.id);
    expect(x.status, OutboxStatus.pending);
    expect(x.attempts, 1);
    expect(x.nextAttemptAt, now.add(const Duration(seconds: 30)));
    now = now.add(const Duration(minutes: 1));
    expect((await engine().run()).sent, 2);
  });

  test('Sync now (manual) does not wait for the back-off time', () async {
    final a = await bill();
    server.failNext.add(_err(ApiErrorType.network));
    await engine().run();
    expect((await engine().run()).sent, 0, reason: 'still waiting');
    expect((await engine().run(now: true)).sent, 1);
    expect((await row(a.id)).status, OutboxStatus.done);
  });

  test(
    'timeout: needs check (no auto re-send) unless the handler is safe',
    () async {
      final a = await bill();
      server.failNext.add(_err(ApiErrorType.timeout));
      await engine().run();
      expect((await row(a.id)).status, OutboxStatus.needsCheck);
      expect((await engine().run()).sent, 0, reason: 'not re-sent by itself');

      final b = await bill();
      server.failNext.add(_err(ApiErrorType.timeout));
      await engine(safe: true).run();
      expect((await row(b.id)).status, OutboxStatus.pending);
    },
  );

  test('idempotent duplicate: same row again gives the same invoice', () async {
    final a = await bill();
    await engine().run();
    await outbox.retry(a.id); // owner pressed Retry after a check
    await engine().run();
    expect(server.invoices.length, 1);
    expect((await row(a.id)).serverNumber, 'INV-1');
  });

  test('4xx: that bill fails, the next one still goes', () async {
    final a = await bill();
    final b = await bill();
    server.failNext.add(_err(ApiErrorType.validation));
    final r = await engine().run();
    expect(r.failed, 1);
    expect((await row(a.id)).status, OutboxStatus.failed);
    expect((await row(b.id)).status, OutboxStatus.done);
  });

  test('5xx: retried with back-off, failed after the last try', () async {
    final a = await bill();
    for (var i = 0; i < SyncEngine.maxServerAttempts; i++) {
      server.failNext.add(_err(ApiErrorType.server));
      await engine().run();
      now = now.add(const Duration(hours: 1));
    }
    expect((await row(a.id)).status, OutboxStatus.failed);
  });

  test('stock went negative: sale kept, synced with warning', () async {
    final a = await bill();
    server.warnNext = 'stock_negative';
    await engine().run();
    final x = await row(a.id);
    expect(x.status, OutboxStatus.done);
    expect(x.warning, 'stock_negative');
  });

  test('offline customer first, then its bill with the real id', () async {
    const temp = 'tmp-c-1';
    await outbox.enqueue(
      businessId: 'b1',
      module: 'salon',
      type: 'salon.customer',
      payloadJson: jsonEncode({'name': 'Nimali', 'phone': '0771234567'}),
      id: temp,
      now: now,
    );
    final b = await bill(customerId: temp);
    await engine().run();
    expect((await row(b.id)).status, OutboxStatus.done);
    expect(server.seenCustomerIds, ['c1']);
  });

  test('only the active business is sent; logged out = nothing', () async {
    final other = await bill(b: 'b2');
    await bill();
    await engine().run();
    expect((await row(other.id)).status, OutboxStatus.pending);
    biz = null;
    expect((await engine().run()).stop, SyncStop.skipped);
  });

  test('session expired: run stops, bill stays pending', () async {
    final a = await bill();
    server.failNext.add(_err(ApiErrorType.unauthorized));
    expect((await engine().run()).stop, SyncStop.unauthorized);
    expect((await row(a.id)).status, OutboxStatus.pending);
  });
}
