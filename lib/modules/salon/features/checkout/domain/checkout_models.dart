import 'package:pos/core/data/json_read.dart';

/// Payment methods the POS Terminal offers (docs/WEB_REFERENCE.md §3.2).
const checkoutMethods = ['cash', 'card', 'bank', 'digital'];

/// Methods allowed for an offline sale (owner decision 2026-12-09).
const offlineMethods = ['cash', 'card'];

/// One cart row: a service or a product with a quantity.
class CartLine {
  const CartLine({
    required this.id,
    required this.name,
    required this.unitPrice,
    required this.isProduct,
    this.quantity = 1,
    this.maxQuantity,
    this.category = '',
    this.sku = '',
  });

  final String id;
  final String name;
  final num unitPrice;
  final bool isProduct;
  final int quantity;

  /// Products: current stock. `null` = no limit (services).
  final int? maxQuantity;

  /// Catalog category (for the filter chips). Empty = none.
  final String category;

  /// Products: stock keeping unit (search + card). Empty for services.
  final String sku;

  num get total => unitPrice * quantity;

  /// For the offline catalog cache.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'unit_price': unitPrice,
    'is_product': isProduct,
    'max_quantity': maxQuantity,
    'category': category,
    'sku': sku,
  };

  factory CartLine.fromJson(Map<String, dynamic> j) => CartLine(
    id: J.str(j, ['id']),
    name: J.str(j, ['name']),
    unitPrice: J.number(j, ['unit_price']),
    isProduct: J.boolean(j, ['is_product'], false),
    maxQuantity: j['max_quantity'] == null
        ? null
        : J.integer(j, ['max_quantity']),
    category: J.str(j, ['category']),
    sku: J.str(j, ['sku']),
  );

  CartLine withQuantity(int q) => CartLine(
    id: id,
    name: name,
    unitPrice: unitPrice,
    isProduct: isProduct,
    quantity: q,
    maxQuantity: maxQuantity,
    category: category,
    sku: sku,
  );
}

/// Pure maths of the POS cart (unit tested). Same rules as the web.
class CartTotals {
  const CartTotals({
    required this.subtotal,
    required this.discount,
    required this.paid,
  });

  /// Services (appointment + added) + products.
  final num subtotal;
  final num discount;
  final num paid;

  num get grandTotal => (subtotal - discount) < 0 ? 0 : subtotal - discount;
  num get balanceDue => (grandTotal - paid) < 0 ? 0 : grandTotal - paid;
  num get change => paid > grandTotal ? paid - grandTotal : 0;

  /// Discount may not be negative or bigger than the subtotal.
  bool get discountOk => discount >= 0 && discount <= subtotal;

  /// Full payment is mandatory (web rule).
  bool get canComplete => subtotal > 0 && discountOk && balanceDue <= 0;
}

class InvoiceItem {
  const InvoiceItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.total,
  });

  final String name;
  final int quantity;
  final num unitPrice;
  final num total;
}

/// What the backend answers after checkout (docs/WEB_REFERENCE.md §3.2).
class Invoice {
  const Invoice({
    required this.id,
    this.number = '',
    this.subtotal = 0,
    this.discount = 0,
    this.total = 0,
    this.paid = 0,
    this.outstanding = 0,
    this.paymentStatus = '',
    this.customerName = '',
    this.customerPhone = '',
    this.createdAt = '',
    this.items = const [],
  });

  final String id;
  final String number;
  final num subtotal;
  final num discount;
  final num total;
  final num paid;
  final num outstanding;
  final String paymentStatus;
  final String customerName;
  final String customerPhone;
  final String createdAt;
  final List<InvoiceItem> items;

  /// Made offline: [number] is `OFF-...` until the server number arrives.
  bool get isOffline => number.startsWith('OFF-');

  /// Same keys as the server answer, so [Invoice.fromJson] reads it back
  /// (offline receipt stored in the outbox).
  Map<String, dynamic> toJson() => {
    'id': id,
    'invoice_number': number,
    'subtotal': subtotal,
    'discount': discount,
    'total': total,
    'paid': paid,
    'outstanding': outstanding,
    'payment_status': paymentStatus,
    'customer': {'name': customerName, 'phone': customerPhone},
    'created_at': createdAt,
    'items': [
      for (final i in items)
        {
          'description': i.name,
          'quantity': i.quantity,
          'unit_price': i.unitPrice,
          'line_total': i.total,
        },
    ],
  };

  factory Invoice.fromJson(Map<String, dynamic> j) {
    final customer = J.map(j, ['customer']);
    return Invoice(
      id: J.str(j, ['id', 'invoice_id']),
      number: J.str(j, ['invoice_number', 'invoiceNumber']),
      subtotal: J.number(j, ['subtotal']),
      discount: J.number(j, ['discount']),
      total: J.number(j, ['total']),
      paid: J.number(j, ['paid']),
      outstanding: J.number(j, ['outstanding']),
      paymentStatus: J.str(j, ['payment_status', 'paymentStatus']),
      customerName: J.str(customer, ['name']),
      customerPhone: J.str(customer, ['phone']),
      createdAt: J.str(j, ['created_at', 'createdAt']),
      items: [
        for (final i in J.list(j, ['items']))
          InvoiceItem(
            name: J.str(i, ['description', 'name']),
            quantity: J.integer(i, ['quantity'], 1),
            unitPrice: J.number(i, ['unit_price', 'unitPrice']),
            total: J.number(i, ['line_total', 'lineTotal', 'total']),
          ),
      ],
    );
  }
}
