import 'package:pos/core/data/json_read.dart';

/// Backend status values of a web (Share Web store) product order.
enum WebOrderStatus {
  pending('Pending'),
  ready('Ready'),
  completed('Completed'),
  cancelled('Cancelled');

  const WebOrderStatus(this.api);

  /// Value sent to / read from the API.
  final String api;

  static WebOrderStatus parse(String v) {
    final s = v.trim().toLowerCase();
    for (final x in values) {
      if (x.api.toLowerCase() == s) return x;
    }
    if (s.startsWith('ready')) return ready;
    if (s == 'canceled') return cancelled;
    if (s == 'done') return completed;
    return pending;
  }
}

class WebOrderItem {
  const WebOrderItem({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  final String productId;
  final String name;
  final int quantity;
  final num unitPrice;
  final num lineTotal;

  factory WebOrderItem.fromJson(Map<String, dynamic> j) {
    final q = J.integer(j, ['quantity'], 1);
    final price = J.number(j, ['unit_price', 'unitPrice']);
    return WebOrderItem(
      productId: J.str(j, ['product_id', 'productId']),
      name: J.str(j, ['product_name', 'productName', 'name']),
      quantity: q,
      unitPrice: price,
      lineTotal: J.number(j, ['line_total', 'lineTotal'], price * q),
    );
  }
}

/// `WebProductOrder` of the web (orders.service.ts).
class WebOrder {
  const WebOrder({
    required this.id,
    required this.number,
    this.customerId,
    this.customerName = '',
    this.customerPhone = '',
    this.customerEmail,
    this.invoiceId,
    this.total = 0,
    this.status = WebOrderStatus.pending,
    this.notes = '',
    this.itemsCount = 0,
    this.items = const [],
    this.createdAt = '',
  });

  final String id;
  final String number;
  final String? customerId;
  final String customerName;
  final String customerPhone;
  final String? customerEmail;
  final String? invoiceId;
  final num total;
  final WebOrderStatus status;
  final String notes;
  final int itemsCount;
  final List<WebOrderItem> items;

  /// "2026-12-01 12:02" (server text).
  final String createdAt;

  bool get canMarkReady => status == WebOrderStatus.pending;
  bool get canCheckout =>
      status == WebOrderStatus.pending || status == WebOrderStatus.ready;
  bool get canCancel => canCheckout;
  bool get canPrint =>
      status == WebOrderStatus.completed && (invoiceId ?? '').isNotEmpty;

  WebOrder withStatus(WebOrderStatus s) => WebOrder(
    id: id,
    number: number,
    customerId: customerId,
    customerName: customerName,
    customerPhone: customerPhone,
    customerEmail: customerEmail,
    invoiceId: invoiceId,
    total: total,
    status: s,
    notes: notes,
    itemsCount: itemsCount,
    items: items,
    createdAt: createdAt,
  );

  factory WebOrder.fromJson(Map<String, dynamic> j) {
    final items = [
      for (final i in J.list(j, ['items'])) WebOrderItem.fromJson(i),
    ];
    return WebOrder(
      id: J.str(j, ['id']),
      number: J.str(j, ['order_number', 'orderNumber']),
      customerId: J.strOrNull(j, ['customer_id', 'customerId']),
      customerName: J.str(j, ['customer_name', 'customerName']),
      customerPhone: J.str(j, ['customer_phone', 'customerPhone']),
      customerEmail: J.strOrNull(j, ['customer_email', 'customerEmail']),
      invoiceId: J.strOrNull(j, ['invoice_id', 'invoiceId']),
      total: J.number(j, ['total_amount', 'totalAmount', 'total']),
      status: WebOrderStatus.parse(J.str(j, ['status'])),
      notes: J.str(j, ['notes']),
      itemsCount: J.integer(j, ['items_count', 'itemsCount'], items.length),
      items: items,
      createdAt: J.str(j, ['created_at', 'createdAt']),
    );
  }
}

/// Notes put on the POS sale for a web order (web use-checkout.ts).
String webOrderCheckoutNotes(WebOrder o) => o.notes.trim().isEmpty
    ? 'Web Order #${o.number}'
    : 'Web Order #${o.number} · ${o.notes.trim()}';
