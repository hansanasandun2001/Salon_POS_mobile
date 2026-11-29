import 'package:flutter_test/flutter_test.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointment_status_ui.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/checkout/presentation/receipt_page.dart';
import 'package:pos/modules/salon/features/customers/domain/customer.dart';
import 'package:pos/modules/salon/features/products/domain/product.dart';
import 'package:pos/modules/salon/features/staff/domain/staff_member.dart';

void main() {
  group('CartTotals (web rules)', () {
    test('full payment needed, change on overpay', () {
      const t = CartTotals(subtotal: 1000, discount: 100, paid: 900);
      expect(t.grandTotal, 900);
      expect(t.balanceDue, 0);
      expect(t.canComplete, isTrue);
      const over = CartTotals(subtotal: 1000, discount: 0, paid: 1500);
      expect(over.change, 500);
    });

    test('cannot complete when balance is due, empty, or discount too big', () {
      expect(
        const CartTotals(subtotal: 1000, discount: 0, paid: 400).canComplete,
        isFalse,
      );
      expect(
        const CartTotals(subtotal: 0, discount: 0, paid: 0).canComplete,
        isFalse,
      );
      expect(
        const CartTotals(subtotal: 100, discount: 200, paid: 0).canComplete,
        isFalse,
      );
    });
  });

  group('Appointment', () {
    test('reads web fields, aliases and computes total / flags', () {
      final a = Appointment.fromJson({
        'id': 'a1',
        'appointment_number': 'APT-001',
        'customer_name': 'Nimal',
        'appointment_date': '2026-11-30T00:00:00',
        'start_time': '14:30:00',
        'status': 'confirmed',
        'services': [
          {
            'service_id': 's1',
            'name': 'Cut',
            'unit_price': '1500',
            'duration_minutes': 30,
            'quantity': 2,
          },
        ],
      });
      expect(a.status, AppointmentStatus.approved);
      expect(a.date, '2026-11-30');
      expect(a.total, 3000);
      expect(a.durationMinutes, 60);
      expect(a.canCheckout, isTrue);
      expect(a.canEdit, isTrue);
      expect(formatApiTime(a.startTime), '02:30 PM');
    });

    test('invoiced or completed bookings cannot be edited or checked out', () {
      final a = Appointment.fromJson({
        'id': 'a2',
        'status': 'Done',
        'invoice_id': 'inv',
      });
      expect(a.canEdit, isFalse);
      expect(a.canCheckout, isFalse);
    });

    test('create body follows the web payload', () {
      const input = AppointmentInput(
        customerName: 'A',
        customerPhone: '0771234567',
        date: '2026-12-01',
        startTime: '09:00:00',
        services: [
          AppointmentService(
            serviceId: 's',
            name: 'N',
            unitPrice: 10,
            durationMinutes: 2,
          ),
        ],
      );
      final j = input.toCreateJson();
      expect(j['booking_source'], 'walk_in');
      expect((j['services'] as List).first['duration_minutes'], 5);
    });
  });

  group('Other models', () {
    test('Customer reads snake and camel', () {
      final c = Customer.fromJson({
        'id': '1',
        'name': 'X',
        'total_spent': 5,
        'totalVisits': 2,
      });
      expect(c.totalSpent, 5);
      expect(c.totalVisits, 2);
    });

    test('Product stock rules', () {
      final p = Product.fromJson({
        'id': '1',
        'name': 'S',
        'stock': 3,
        'lowStockLevel': 5,
        'status': 'active',
      });
      expect(p.lowStock, isTrue);
      expect(p.outOfStock, isFalse);
      expect(
        Product.fromJson({'id': '2', 'name': 'T', 'stock': 0}).outOfStock,
        isTrue,
      );
    });

    test('Staff body leaves password out when empty', () {
      const s = StaffInput(name: 'A', role: 'stylist');
      expect(s.toJson().containsKey('password'), isFalse);
    });

    test('WhatsApp number: leading 0 becomes 94', () {
      expect(ReceiptPage.whatsappNumber('077 123 4567'), '94771234567');
      expect(ReceiptPage.whatsappNumber('+94771234567'), '94771234567');
      expect(ReceiptPage.whatsappNumber(''), isNull);
    });
  });

  test('live shapes: customer visit camelCase + appointment string price', () {
    final v = CustomerVisit.fromJson({
      'id': 'a_b',
      'appointmentNumber': 'APT-0008',
      'date': '2026-12-01',
      'serviceName': 'Hydra Deep Facial',
      'staffName': 'Isabella Gomez',
      'price': 85.0,
      'status': 'Approved',
    });
    expect(v.number, 'APT-0008');
    expect(v.service, 'Hydra Deep Facial');
    expect(v.staff, 'Isabella Gomez');
    final s = AppointmentService.fromJson({
      'id': 's1',
      'name': 'Facial',
      'quantity': 1,
      'unit_price': '85.00',
      'duration_minutes': 60,
    });
    expect(s.unitPrice, 85);
    expect(s.serviceId, 's1');
  });
}
