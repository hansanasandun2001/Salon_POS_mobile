import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/utils/day.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointments_providers.dart';
import 'package:pos/modules/salon/features/appointments/presentation/widgets/appointment_calendar.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_notes_card.dart';
import 'package:pos/modules/salon/features/customers/domain/customer.dart';
import 'package:pos/modules/salon/features/customers/domain/customer_merge.dart';
import 'package:pos/modules/salon/features/orders/domain/web_order.dart';
import 'package:pos/modules/salon/features/packages/packages_feature.dart';
import 'package:pos/modules/salon/features/packages/plan_access.dart';

void main() {
  group('B5 merge customers by phone', () {
    const a = Customer(
      id: 'a',
      name: 'Anjula',
      phone: '0759066754',
      totalVisits: 1,
      totalSpent: 100,
      lastVisit: '2026-11-01',
    );
    const b = Customer(
      id: 'b',
      name: 'anjula nawod',
      phone: '+94 75 906 6754',
      email: 'a@x.lk',
      totalVisits: 3,
      totalSpent: 200,
      lastVisit: '2026-10-01',
    );
    const c = Customer(id: 'c', name: 'Other', phone: '0711111111');
    const noPhone1 = Customer(id: 'n1', name: 'X');
    const noPhone2 = Customer(id: 'n2', name: 'Y');

    test('same normalized phone becomes one row; primary = most visits', () {
      final m = mergeCustomersByPhone([a, c, b, noPhone1, noPhone2]);
      expect(m.length, 4);
      final row = m.first;
      expect(row.id, 'b');
      expect(row.totalVisits, 4);
      expect(row.totalSpent, 300);
      expect(row.lastVisit, '2026-11-01');
      expect(row.email, 'a@x.lk');
      expect(row.otherNames, ['Anjula']);
      expect(row.allIds, ['b', 'a']);
    });

    test('search matches other names, raw phone text and full numbers', () {
      final row = mergeCustomersByPhone([a, b]).first;
      expect(customerMatches(row, 'anjula'), isTrue);
      expect(customerMatches(row, '906'), isTrue);
      expect(customerMatches(row, '94759066754'), isTrue);
      expect(customerMatches(row, 'zz'), isFalse);
    });

    test('sorts', () {
      final list = [c, a, b];
      expect(sortCustomers(list, CustomerSort.visits).first.id, 'b');
      expect(sortCustomers(list, CustomerSort.spent).first.id, 'b');
      expect(sortCustomers(list, CustomerSort.name).first.id, 'a');
      expect(sortCustomers(list, CustomerSort.recent).first.id, 'a');
    });
  });

  test('B2 notes chips append with "; " and no duplicates', () {
    expect(
      appendCheckoutNote('', 'Sensitive scalp / skin'),
      'Sensitive scalp / skin',
    );
    expect(
      appendCheckoutNote('Red skin', 'Patch test'),
      'Red skin; Patch test',
    );
    expect(
      appendCheckoutNote('Red skin; patch test', 'Patch test'),
      'Red skin; patch test',
    );
  });

  group('B1 web orders', () {
    final o = WebOrder.fromJson({
      'id': 'd4',
      'order_number': 'ORD-001',
      'customer_id': 'c1',
      'customer_name': 'Anjula',
      'customer_phone': '0759066754',
      'invoice_id': 'inv',
      'total_amount': 2200.0,
      'status': 'Completed',
      'notes': 'iyi',
      'items_count': 1,
      'items': [
        {
          'product_id': 'p1',
          'product_name': 'Conditioner',
          'quantity': 2,
          'unit_price': 1100.0,
          'line_total': 2200.0,
        },
      ],
      'created_at': '2026-12-01 12:02',
    });

    test('parses the live shape', () {
      expect(o.number, 'ORD-001');
      expect(o.status, WebOrderStatus.completed);
      expect(o.items.single.quantity, 2);
      expect(o.canPrint, isTrue);
      expect(o.canCheckout, isFalse);
      expect(webOrderCheckoutNotes(o), 'Web Order #ORD-001 · iyi');
    });

    test('actions by status', () {
      final p = o.withStatus(WebOrderStatus.pending);
      expect(p.canMarkReady && p.canCheckout && p.canCancel, isTrue);
      final r = o.withStatus(WebOrderStatus.ready);
      expect(r.canMarkReady, isFalse);
      expect(r.canCheckout, isTrue);
      expect(WebOrderStatus.parse('ready for pickup'), WebOrderStatus.ready);
    });

    test('plan keyword "web order"', () {
      const plan = PricingPlan(
        id: '1',
        name: 'Elite',
        features: ['Web Orders Management & Pickup Checkout'],
      );
      expect(planAllows(plan, PlanFeature.webOrders), isTrue);
      const basic = PricingPlan(
        id: '2',
        name: 'Basic',
        features: ['Retail Product Inventory'],
      );
      expect(planAllows(basic, PlanFeature.webOrders), isFalse);
    });
  });

  group('B3 appointments', () {
    final now = DateTime(2026, 12, 2, 23, 30);

    test('future date lock uses the local day', () {
      expect(Day.isFuture('2026-12-03', now), isTrue);
      expect(Day.isFuture('2026-12-02', now), isFalse);
      expect(Day.isFuture('', now), isFalse);
      const a = Appointment(
        id: 'x',
        date: '2026-12-05',
        status: AppointmentStatus.approved,
      );
      expect(a.canCheckout, isTrue);
      expect(a.canCheckoutNow(now), isFalse);
    });

    test('cancelled bookings cannot be edited', () {
      const a = Appointment(id: 'x', status: AppointmentStatus.cancelled);
      expect(a.canEdit, isFalse);
    });

    test('calendar: 6 weeks starting on Sunday', () {
      final days = calendarDays(DateTime(2026, 12));
      expect(days.length, 42);
      expect(days.first, DateTime(2026, 11, 29));
      expect(days.first.weekday, DateTime.sunday);
    });

    test('search-by field', () {
      const a = Appointment(
        id: 'x',
        number: 'APT-007',
        customerName: 'Nimal',
        customerPhone: '0711415147',
        staffName: 'Kasun',
        services: [AppointmentService(serviceId: 's', name: 'Hair Cut')],
      );
      expect(apptMatchesField(a, '007', ApptSearchField.number), isTrue);
      expect(apptMatchesField(a, 'nimal', ApptSearchField.client), isTrue);
      expect(apptMatchesField(a, 'kasun', ApptSearchField.client), isFalse);
      expect(apptMatchesField(a, '711415147', ApptSearchField.phone), isTrue);
      expect(apptMatchesField(a, 'cut', ApptSearchField.service), isTrue);
      expect(apptMatchesField(a, 'kas', ApptSearchField.specialist), isTrue);
    });
  });
}
