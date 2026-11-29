import 'package:flutter_test/flutter_test.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';

void main() {
  test('summary parses real JSON and tolerates missing / string numbers', () {
    final s = DashboardSummary.fromJson({
      'revenue': 24800.5,
      'appointments': 3,
      'cancelled_appointments': 1,
      'appointment_rate': 67,
      'customers': '5',
      'payments': 100,
    });
    expect(s.revenue, 24800.5);
    expect(s.customers, 5);
    expect(s.soldProducts, 0);
  });

  test('ranked item reads orders (services) or quantity (products)', () {
    expect(RankedItem.fromJson({'name': 'Cut', 'orders': 4}).count, 4);
    expect(RankedItem.fromJson({'name': 'Gel', 'quantity': 7}).count, 7);
  });

  test('period query: period= for named ranges, from/to for the others', () {
    final now = DateTime(2026, 11, 30);
    expect(DashboardPeriod.today.query(now), {'period': 'today'});
    expect(DashboardPeriod.thisYear.query(now), {
      'from': '2026-01-01',
      'to': '2026-11-30',
    });
    expect(DashboardPeriod.last7Days.query(now), {
      'from': '2026-11-24',
      'to': '2026-11-30',
    });
    expect(DashboardPeriod.last30Days.query(DateTime(2026, 3, 5)), {
      'from': '2026-02-04',
      'to': '2026-03-05',
    });
  });

  test('access.any is false when nothing is allowed', () {
    expect(const DashboardAccess().any, isFalse);
    expect(const DashboardAccess(customers: true).any, isTrue);
  });

  test('previous range has the same number of days right before', () {
    final now = DateTime(2026, 11, 30); // a Monday
    expect(DashboardPeriod.today.previousQuery(now), {
      'from': '2026-11-29',
      'to': '2026-11-29',
    });
    expect(DashboardPeriod.last7Days.previousQuery(now), {
      'from': '2026-11-17',
      'to': '2026-11-23',
    });
    expect(DashboardPeriod.thisMonth.previousQuery(DateTime(2026, 3, 5)), {
      'from': '2026-02-24',
      'to': '2026-02-28',
    });
    expect(DashboardPeriod.thisWeek.previousQuery(DateTime(2026, 12, 2)), {
      'from': '2026-11-27',
      'to': '2026-11-29',
    });
  });

  test('changeRing: share of previous period, capped, hidden when 0 and 0', () {
    expect(changeRing(0, 0), isNull);
    expect(changeRing(5, 0), 100);
    expect(changeRing(5, 10), 50);
    expect(changeRing(30, 10), 100);
    expect(changeRing(0, 10), 0);
  });
}
