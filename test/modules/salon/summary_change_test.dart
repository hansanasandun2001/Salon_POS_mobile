import 'package:flutter_test/flutter_test.dart';
import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';
import 'package:pos/modules/salon/features/dashboard/domain/summary_change.dart';

String _d(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

String _prev(DashboardPeriod p, DateTime now) {
  final r = previousRange(p, now);
  return '${_d(r.start)}..${_d(r.end)}';
}

void main() {
  group('SummaryChange.compute + label', () {
    test('positive, negative and zero', () {
      expect(SummaryChange.compute(118, 100).label('New'), '+18%');
      expect(SummaryChange.compute(95, 100).label('New'), '-5%');
      expect(SummaryChange.compute(100, 100).label('New'), '0%');
    });

    test('previous 0: New when current > 0, 0% when both are 0', () {
      expect(SummaryChange.compute(5, 0).isNew, isTrue);
      expect(SummaryChange.compute(5, 0).label('New'), 'New');
      expect(SummaryChange.compute(0, 0).label('New'), '0%');
    });

    test('rounds to whole percent (half away from zero)', () {
      expect(SummaryChange.compute(1, 3).pct, -67);
      expect(SummaryChange.compute(2, 3).pct, -33);
      expect(SummaryChange.compute(101.5, 100).pct, 2);
      expect(SummaryChange.fromServer(17.6).pct, 18);
      expect(SummaryChange.fromServer(-4.5).pct, -5);
    });

    test('colour direction and ring fill', () {
      expect(SummaryChange.compute(100, 100).isUp, isTrue);
      expect(SummaryChange.compute(90, 100).isUp, isFalse);
      expect(SummaryChange.compute(5, 0).isUp, isTrue);
      expect(SummaryChange.fromServer(196).ringPercent, 100);
      expect(SummaryChange.fromServer(-39).ringPercent, 39);
      expect(SummaryChange.compute(5, 0).ringPercent, isNull);
    });
  });

  group('SummaryChanges.resolve', () {
    test('server field wins, missing field is computed, no data = null', () {
      final cur = DashboardSummary.fromJson({
        'revenue': 200,
        'appointments': 4,
        'customers': 3,
        'sold_products': 2,
        'revenue_change_pct': 18,
      });
      const prev = DashboardSummary(
        revenue: 100,
        appointments: 2,
        customers: 0,
        soldProducts: 4,
      );
      final r = SummaryChanges.resolve(cur, prev);
      expect(r.revenue, const SummaryChange.percent(18));
      expect(r.appointments, const SummaryChange.percent(100));
      expect(r.customers, const SummaryChange.newValue());
      expect(r.soldProducts, const SummaryChange.percent(-50));
      expect(cur.hasAllChanges, isFalse);

      final noPrev = SummaryChanges.resolve(cur);
      expect(noPrev.revenue, const SummaryChange.percent(18));
      expect(noPrev.appointments, isNull);
    });

    test('appointment_rate is never used as the appointments change', () {
      final cur = DashboardSummary.fromJson({'appointment_rate': 80});
      expect(SummaryChanges.resolve(cur).appointments, isNull);
    });
  });

  group('previousRange', () {
    final wed = DateTime(2026, 12, 2); // Wednesday

    test('today -> yesterday (also across the year)', () {
      expect(_prev(DashboardPeriod.today, wed), '2026-12-01..2026-12-01');
      expect(
        _prev(DashboardPeriod.today, DateTime(2026, 1, 1)),
        '2025-12-31..2025-12-31',
      );
    });

    test('last 7 / 30 days -> the same number of days before', () {
      expect(_prev(DashboardPeriod.last7Days, wed), '2026-11-19..2026-11-25');
      expect(
        _prev(DashboardPeriod.last30Days, DateTime(2026, 3, 5)),
        '2026-01-05..2026-02-03',
      );
    });

    test('this week -> same weekdays of last week', () {
      expect(_prev(DashboardPeriod.thisWeek, wed), '2026-11-23..2026-11-25');
      expect(
        _prev(DashboardPeriod.thisWeek, DateTime(2026, 11, 30)),
        '2026-11-23..2026-11-23',
      );
      expect(
        _prev(DashboardPeriod.thisWeek, DateTime(2026, 12, 6)),
        '2026-11-23..2026-11-29',
      );
    });

    test('this month -> first days of last month, cut at its end', () {
      expect(_prev(DashboardPeriod.thisMonth, wed), '2026-11-01..2026-11-02');
      expect(
        _prev(DashboardPeriod.thisMonth, DateTime(2026, 3, 31)),
        '2026-02-01..2026-02-28',
      );
      expect(
        _prev(DashboardPeriod.thisMonth, DateTime(2026, 5, 31)),
        '2026-04-01..2026-04-30',
      );
      expect(
        _prev(DashboardPeriod.thisMonth, DateTime(2026, 1, 15)),
        '2025-12-01..2025-12-15',
      );
    });

    test('this year -> same days of last year, cut at Dec 31', () {
      expect(_prev(DashboardPeriod.thisYear, wed), '2025-01-01..2025-12-02');
      expect(
        _prev(DashboardPeriod.thisYear, DateTime(2024, 12, 31)),
        '2023-01-01..2023-12-31',
      );
    });
  });

  test('summary parses the *_change_pct fields (nullable)', () {
    final s = DashboardSummary.fromJson({
      'revenue_change_pct': 196,
      'appointments_change_pct': -55.4,
      'customers_change_pct': '0',
      'sold_products_change_pct': 250,
    });
    expect(s.revenueChangePct, 196);
    expect(s.appointmentsChangePct, -55.4);
    expect(s.customersChangePct, 0);
    expect(s.hasAllChanges, isTrue);
    expect(DashboardSummary.fromJson({}).revenueChangePct, isNull);
  });
}
