import 'package:pos/modules/salon/features/dashboard/domain/dashboard_models.dart';

/// Change of one summary number vs the previous period.
///
/// Either a whole percent ([pct]) or "new" (previous was 0, current > 0,
/// so no percent exists). Pure Dart, unit-tested.
class SummaryChange {
  const SummaryChange.percent(int this.pct) : isNew = false;
  const SummaryChange.newValue() : pct = null, isNew = true;

  final int? pct;
  final bool isNew;

  /// `(current - previous) / previous * 100`, rounded.
  /// previous 0: "new" when current > 0, 0% when both are 0.
  factory SummaryChange.compute(num current, num previous) {
    if (previous == 0) {
      return current > 0
          ? const SummaryChange.newValue()
          : const SummaryChange.percent(0);
    }
    return SummaryChange.percent(
      ((current - previous) / previous * 100).round(),
    );
  }

  /// Value sent by the server (`*_change_pct`), rounded like the web.
  factory SummaryChange.fromServer(num pct) =>
      SummaryChange.percent(pct.round());

  /// Green (true) or red (false). "New" and 0% count as up.
  bool get isUp => isNew || pct! >= 0;

  /// Ring fill 0-100 = min(|pct|, 100); null for "new" (no exact number).
  int? get ringPercent => isNew ? null : pct!.abs().clamp(0, 100);

  /// "+18%", "-5%", "0%" or [newText].
  String label(String newText) {
    if (isNew) return newText;
    final p = pct!;
    return p > 0 ? '+$p%' : '$p%';
  }

  @override
  bool operator ==(Object other) =>
      other is SummaryChange && other.pct == pct && other.isNew == isNew;

  @override
  int get hashCode => Object.hash(pct, isNew);

  @override
  String toString() => isNew ? 'SummaryChange.new' : 'SummaryChange($pct%)';
}

/// Changes of the four summary cards. A null field = unknown (hide it).
class SummaryChanges {
  const SummaryChanges({
    this.revenue,
    this.appointments,
    this.customers,
    this.soldProducts,
  });

  final SummaryChange? revenue;
  final SummaryChange? appointments;
  final SummaryChange? customers;
  final SummaryChange? soldProducts;

  /// Server `*_change_pct` wins; a missing field is computed from
  /// [previous] (the summary of [previousRange]) when it is given.
  /// `appointment_rate` is never used as a fallback (different number).
  factory SummaryChanges.resolve(
    DashboardSummary current, [
    DashboardSummary? previous,
  ]) {
    SummaryChange? pick(num? server, num cur, num? prev) {
      if (server != null) return SummaryChange.fromServer(server);
      if (prev == null) return null;
      return SummaryChange.compute(cur, prev);
    }

    return SummaryChanges(
      revenue: pick(
        current.revenueChangePct,
        current.revenue,
        previous?.revenue,
      ),
      appointments: pick(
        current.appointmentsChangePct,
        current.appointments,
        previous?.appointments,
      ),
      customers: pick(
        current.customersChangePct,
        current.customers,
        previous?.customers,
      ),
      soldProducts: pick(
        current.soldProductsChangePct,
        current.soldProducts,
        previous?.soldProducts,
      ),
    );
  }
}

/// The window right before [period] with the same number of days, used only
/// when the server sends no `*_change_pct`.
/// - Today -> yesterday. Last 7 / 30 days -> the 7 / 30 days before.
/// - This week / month / year (so far, N days) -> the first N days of the
///   previous week / month / year, cut at its last day (31 Mar -> 1-28 Feb).
({DateTime start, DateTime end}) previousRange(
  DashboardPeriod period, [
  DateTime? now,
]) {
  final cur = period.range(now);
  final days = cur.end.difference(cur.start).inDays + 1;
  DateTime plus(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);
  DateTime capped(DateTime start, DateTime lastDay) {
    final end = plus(start, days - 1);
    return end.isAfter(lastDay) ? lastDay : end;
  }

  switch (period) {
    case DashboardPeriod.today:
    case DashboardPeriod.last7Days:
    case DashboardPeriod.last30Days:
      return (start: plus(cur.start, -days), end: plus(cur.start, -1));
    case DashboardPeriod.thisWeek:
      final s = plus(cur.start, -7);
      return (start: s, end: capped(s, plus(cur.start, -1)));
    case DashboardPeriod.thisMonth:
      final s = DateTime(cur.start.year, cur.start.month - 1, 1);
      return (start: s, end: capped(s, plus(cur.start, -1)));
    case DashboardPeriod.thisYear:
      final s = DateTime(cur.start.year - 1, 1, 1);
      return (start: s, end: capped(s, plus(cur.start, -1)));
  }
}
