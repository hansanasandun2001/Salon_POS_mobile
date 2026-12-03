import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/utils/phone.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/customers/domain/customer.dart';
import 'package:pos/modules/salon/features/customers/domain/customer_merge.dart';
import 'package:pos/modules/salon/features/search/search_providers.dart';

void main() {
  group('Phone.isPhoneQuery', () {
    test('order / invoice / booking numbers are not phone queries', () {
      for (final q in [
        'ORD-001',
        'ord-001',
        'INV-2026-0004',
        'APT-020',
        'a1234567',
      ]) {
        expect(Phone.isPhoneQuery(q), isFalse, reason: q);
      }
    });

    test('short digit runs are not phone queries', () {
      expect(Phone.isPhoneQuery('001'), isFalse);
      expect(Phone.isPhoneQuery('12345'), isFalse);
    });

    test('6+ digits with only phone punctuation are phone queries', () {
      for (final q in [
        '071141',
        '0711415147',
        '+94 71 141 5147',
        '(071) 141-5147',
      ]) {
        expect(Phone.isPhoneQuery(q), isTrue, reason: q);
      }
    });
  });

  group('global search does not phone-match order numbers', () {
    // Phone ends with "001": "ORD-001" used to match it (bug 2026-12-03).
    const appt = Appointment(
      id: 'x',
      number: 'APT-005',
      customerName: 'Nimal',
      customerPhone: '0771234001',
    );
    const cust = Customer(id: 'c', name: 'Nimal', phone: '0771234001');

    test('ORD-001 finds neither the appointment nor the customer', () {
      expect(appointmentHit(appt, 'ord-001'), isFalse);
      expect(customerMatches(cust, 'ORD-001'), isFalse);
    });

    test('a phone number still finds both, in any format', () {
      expect(appointmentHit(appt, '0771234001'), isTrue);
      expect(appointmentHit(appt, '+94 77 123 4001'), isTrue);
      expect(customerMatches(cust, '94771234001'), isTrue);
    });

    test('the booking number itself still matches', () {
      expect(appointmentHit(appt, 'apt-005'), isTrue);
    });
  });
}
