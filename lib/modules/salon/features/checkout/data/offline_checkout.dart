import 'dart:convert';
import 'dart:math' as math;

import 'package:pos/core/db/cache_dao.dart';
import 'package:pos/core/db/outbox_dao.dart';
import 'package:pos/modules/salon/features/checkout/data/checkout_repository.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';

/// Cache collections of the POS catalog (what offline selling needs).
const posServicesCollection = 'salon.pos.services';
const posProductsCollection = 'salon.pos.products';

/// Outbox type of an offline sale (see [SalonCheckoutHandler]).
const salonCheckoutType = 'salon.checkout';

/// Offline side of the POS (docs/OFFLINE_SYNC.md): keeps the catalog for
/// offline use and saves offline sales to the outbox.
class OfflineCheckoutStore {
  OfflineCheckoutStore({
    required this.outbox,
    required this.cache,
    required this.businessId,
    this.userId = '',
  });

  final OutboxDao outbox;
  final CacheDao cache;
  final String businessId;

  /// Who sells (only this user's offline sales are sent with their token).
  final String userId;

  /// Online: remember the catalog for offline use.
  Future<void> saveLines(String collection, List<CartLine> lines) =>
      cache.replaceCollection(businessId, collection, [
        for (final l in lines)
          CacheItem(
            id: l.id,
            json: jsonEncode(l.toJson()),
            searchText: '${l.name} ${l.sku}',
            sortKey: l.name.toLowerCase(),
          ),
      ]);

  /// Offline: the last saved catalog (empty if never online).
  Future<List<CartLine>> cachedLines(String collection) async => [
    for (final e in await cache.items(businessId, collection))
      CartLine.fromJson(jsonDecode(e.json) as Map<String, dynamic>),
  ];

  /// Saves an offline sale: outbox row (request + receipt) and lower local
  /// stock, in ONE transaction. Returns the receipt with the offline number.
  Future<Invoice> save(
    CheckoutRequest request, {
    required List<InvoiceItem> items,
    required CartTotals totals,
    DateTime? now,
  }) async {
    final at = now ?? DateTime.now();
    final receipt = Invoice(
      id: '',
      subtotal: totals.subtotal,
      discount: totals.discount,
      total: totals.grandTotal,
      paid: totals.paid,
      outstanding: totals.balanceDue,
      paymentStatus: totals.balanceDue <= 0 ? 'paid' : 'partial',
      customerName: request.customerName,
      customerPhone: request.customerPhone,
      createdAt: at.toIso8601String(),
      items: items,
    ).toJson();
    final cust = request.customerId;
    final row = await outbox.enqueue(
      businessId: businessId,
      module: 'salon',
      type: salonCheckoutType,
      userId: userId,
      payloadJson: jsonEncode({
        'path': request.path,
        'body': request.toBody(),
        // To spot a changed price after sync (the customer paid this).
        'expected_total': totals.grandTotal,
      }),
      dependsOn: cust != null && cust.startsWith('tmp-') ? cust : null,
      receiptJson: jsonEncode(receipt),
      now: at,
      writeAlso: () => _lowerStock(request.products),
    );
    return receiptOf(row.id, row.localNumber, row.receiptJson!);
  }

  /// The stored offline receipt with its id and offline number.
  static Invoice receiptOf(String id, String number, String receiptJson) =>
      Invoice.fromJson({
        ...jsonDecode(receiptJson) as Map<String, dynamic>,
        'id': id,
        'invoice_number': number,
      });

  Future<void> _lowerStock(List<CartLine> sold) async {
    for (final p in sold) {
      final e = await cache.getItem(businessId, posProductsCollection, p.id);
      if (e == null) continue;
      final line = CartLine.fromJson(
        jsonDecode(e.json) as Map<String, dynamic>,
      );
      final left = math.max(0, (line.maxQuantity ?? 0) - p.quantity);
      final updated = CartLine(
        id: line.id,
        name: line.name,
        unitPrice: line.unitPrice,
        isProduct: true,
        maxQuantity: left,
        category: line.category,
        sku: line.sku,
      );
      await cache.putItemJson(
        businessId,
        posProductsCollection,
        p.id,
        jsonEncode(updated.toJson()),
      );
    }
  }
}
