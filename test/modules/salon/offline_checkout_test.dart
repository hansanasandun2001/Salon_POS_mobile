import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/db/cache_dao.dart';
import 'package:pos/core/db/meta_dao.dart';
import 'package:pos/core/db/outbox_dao.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/sync/outbox_handler.dart';
import 'package:pos/modules/salon/features/checkout/data/checkout_outbox_handler.dart';
import 'package:pos/modules/salon/features/checkout/data/checkout_repository.dart';
import 'package:pos/modules/salon/features/checkout/data/offline_checkout.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';

/// Records the request and answers like the server.
class _Api implements ApiClient {
  String? path;
  Object? data;
  Map<String, dynamic>? headers;
  Map<String, dynamic> answer = {
    'id': 'srv-1',
    'invoice_number': 'INV-2026-0099',
    'total': 3400,
  };

  @override
  Future<T> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? headers,
    Duration? receiveTimeout,
  }) async {
    this.path = path;
    this.data = data;
    this.headers = headers;
    return answer as T;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

const _gel = CartLine(
  id: 'p1',
  name: 'Gel',
  unitPrice: 900,
  isProduct: true,
  maxQuantity: 3,
  sku: 'GL-1',
);
const _cut = CartLine(id: 's1', name: 'Cut', unitPrice: 1600, isProduct: false);

void main() {
  late AppDatabase db;
  late OutboxDao outbox;
  late CacheDao cache;
  late OfflineCheckoutStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    final meta = MetaDao(db);
    outbox = OutboxDao(db, meta);
    cache = CacheDao(db, meta);
    store = OfflineCheckoutStore(
      outbox: outbox,
      cache: cache,
      businessId: 'b1',
    );
  });
  tearDown(() => db.close());

  CheckoutRequest sale({String? customerId}) => CheckoutRequest(
    customerName: 'Nimali',
    customerPhone: '0771234567',
    services: const [_cut],
    products: [_gel.withQuantity(2)],
    method: 'cash',
    paid: 3400,
    customerId: customerId,
  );

  const totals = CartTotals(subtotal: 3400, discount: 0, paid: 3400);
  const items = [
    InvoiceItem(name: 'Cut', quantity: 1, unitPrice: 1600, total: 1600),
    InvoiceItem(name: 'Gel', quantity: 2, unitPrice: 900, total: 1800),
  ];

  test('catalog is remembered and read back offline', () async {
    await store.saveLines(posProductsCollection, const [_gel]);
    final back = await store.cachedLines(posProductsCollection);
    expect(back.single.name, 'Gel');
    expect(back.single.maxQuantity, 3);
    expect(back.single.sku, 'GL-1');
  });

  test('offline sale: outbox row + receipt + local stock in one go', () async {
    await store.saveLines(posProductsCollection, const [_gel]);
    final r = await store.save(
      sale(),
      items: items,
      totals: totals,
      now: DateTime(2026, 12, 9, 11),
    );
    expect(r.isOffline, isTrue);
    expect(r.number, matches(RegExp(r'^OFF-[0-9a-f]{4}-20261209-0001$')));
    expect(r.total, 3400);
    expect(r.items.length, 2);
    expect(r.customerName, 'Nimali');
    final row = (await outbox.byId(r.id))!;
    final payload = jsonDecode(row.payloadJson) as Map<String, dynamic>;
    expect(payload['path'], '/api/v1/salon/invoices/checkout');
    expect(payload['body'], sale().toBody(), reason: 'same body as online');
    final gel = (await store.cachedLines(posProductsCollection)).single;
    expect(gel.maxQuantity, 1, reason: '3 in stock - 2 sold');
  });

  test('offline customer: bill waits for it (dependsOn)', () async {
    final r = await store.save(
      sale(customerId: 'tmp-c-1'),
      items: items,
      totals: totals,
    );
    expect((await outbox.byId(r.id))!.dependsOn, 'tmp-c-1');
  });

  test('sender: idempotency key, real time, real customer id', () async {
    final r = await store.save(
      sale(customerId: 'tmp-c-1'),
      items: items,
      totals: totals,
      now: DateTime(2026, 12, 9, 11),
    );
    final row = (await outbox.byId(r.id))!;
    final api = _Api();
    final res = await const SalonCheckoutHandler().send(
      row,
      SyncContext(api: api, resolveTempId: (t) async => 'cust-77'),
    );
    expect(api.headers, {'Idempotency-Key': row.id});
    final body = api.data! as Map<String, dynamic>;
    expect(body['customer_id'], 'cust-77');
    expect(
      body['client_created_at'],
      DateTime(2026, 12, 9, 11).toUtc().toIso8601String(),
    );
    expect(res.serverNumber, 'INV-2026-0099');
    expect(res.warning, isNull);
    expect(const SalonCheckoutHandler().safeToResendAfterTimeout, isFalse);
  });

  test('sender: stock warning and changed price are reported', () async {
    final r = await store.save(sale(), items: items, totals: totals);
    final api = _Api()
      ..answer = {
        'id': 'srv-2',
        'invoice_number': 'INV-2',
        'total': 3600,
        'warnings': [
          {'code': 'stock_negative', 'product_id': 'p1'},
        ],
      };
    final res = await const SalonCheckoutHandler().send(
      (await outbox.byId(r.id))!,
      SyncContext(api: api, resolveTempId: (_) async => null),
    );
    expect(res.warning, '$warnStockNegative,$warnPriceChanged');
  });
}
