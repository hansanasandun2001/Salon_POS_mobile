import 'package:pos/core/network/api_client.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';

/// Checkout endpoints (docs/API.md → INVOICES / APPOINTMENTS). Online here;
/// offline sales go through OfflineCheckoutStore + SalonCheckoutHandler. On any
/// error the screen shows it: we never fake an invoice.
class CheckoutRepository {
  const CheckoutRepository(this._client);
  final ApiClient _client;

  /// The invoice as a PDF. [template] = modern | thermal | luxury, the
  /// choice saved in Layout Settings (web default: modern).
  Future<List<int>> invoicePdf(
    String invoiceId, {
    String template = 'modern',
  }) => _client.getBytes(
    '/api/v1/salon/invoices/$invoiceId/pdf',
    query: {'download': true, 'template': template},
  );

  /// One saved invoice (re-print / share from an appointment or web order).
  Future<Invoice> invoice(String invoiceId) async => Invoice.fromJson(
    await _client.get<Map<String, dynamic>>(
      '/api/v1/salon/invoices/$invoiceId',
    ),
  );

  /// Sells the cart. With [appointmentId] it checks that booking out; a
  /// web order adds [orderId] (+ its [customerId]).
  Future<Invoice> submit({
    String? appointmentId,
    String customerName = '',
    String customerPhone = '',
    bool includeAppointmentServices = false,
    required List<CartLine> services,
    required List<CartLine> products,
    num discount = 0,
    required String method,
    required num paid,
    String? notes,
    String? orderId,
    String? customerId,
  }) async {
    final r = CheckoutRequest(
      appointmentId: appointmentId,
      customerName: customerName,
      customerPhone: customerPhone,
      includeAppointmentServices: includeAppointmentServices,
      services: services,
      products: products,
      discount: discount,
      method: method,
      paid: paid,
      notes: notes,
      orderId: orderId,
      customerId: customerId,
    );
    final raw = await _client.post<Map<String, dynamic>>(
      r.path,
      data: r.toBody(),
    );
    return Invoice.fromJson(raw);
  }
}

/// One sale as the backend wants it. Online checkout and the offline outbox
/// build the body HERE, so both always send the same thing.
class CheckoutRequest {
  const CheckoutRequest({
    this.appointmentId,
    this.customerName = '',
    this.customerPhone = '',
    this.includeAppointmentServices = false,
    required this.services,
    required this.products,
    this.discount = 0,
    required this.method,
    required this.paid,
    this.notes,
    this.orderId,
    this.customerId,
  });

  final String? appointmentId;
  final String customerName;
  final String customerPhone;
  final bool includeAppointmentServices;
  final List<CartLine> services;
  final List<CartLine> products;
  final num discount;
  final String method;
  final num paid;
  final String? notes;
  final String? orderId;

  /// Server id, or an offline temp id (`tmp-...`) replaced at sync time.
  final String? customerId;

  String get path => appointmentId == null
      ? '/api/v1/salon/invoices/checkout'
      : '/api/v1/salon/appointments/$appointmentId/checkout';

  Map<String, dynamic> toBody() {
    final n = notes?.trim() ?? '';
    return {
      'appointment_id': ?appointmentId,
      'order_id': ?orderId,
      'customer_id': ?customerId,
      if (customerName.isNotEmpty) 'customer_name': customerName,
      if (customerPhone.isNotEmpty) 'customer_phone': customerPhone,
      'include_appointment_services': includeAppointmentServices,
      'additional_services': [
        for (final s in services) {'service_id': s.id, 'quantity': s.quantity},
      ],
      'products': [
        for (final p in products) {'product_id': p.id, 'quantity': p.quantity},
      ],
      'discount': discount,
      'tax': 0,
      'payments': [
        if (paid > 0) {'method': method, 'amount': paid},
      ],
      if (n.isNotEmpty) 'notes': n.length > 1000 ? n.substring(0, 1000) : n,
    };
  }
}
