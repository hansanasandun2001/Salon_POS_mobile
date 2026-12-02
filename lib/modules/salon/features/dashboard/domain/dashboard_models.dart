/// Time range of the dashboard. The backend knows `?period=today|this_week|
/// this_month`; other ranges are sent as `?from=&to=` (YYYY-MM-DD), exactly
/// like the web app does (docs/WEB_REFERENCE.md §1.2).
enum DashboardPeriod {
  today('today'),
  thisWeek('this_week'),
  thisMonth('this_month'),

  /// Jan 1 of the current year -> today.
  thisYear(null),

  /// Today and the 6 days before.
  last7Days(null, daysBack: 6),

  /// Today and the 29 days before.
  last30Days(null, daysBack: 29);

  const DashboardPeriod(this.apiValue, {this.daysBack});

  /// Value for `?period=`, or null when the range uses from/to.
  final String? apiValue;
  final int? daysBack;

  /// Query parameters for this range. [now] is the device's local date.
  Map<String, String> query([DateTime? now]) {
    final api = apiValue;
    if (api != null) return {'period': api};
    final r = range(now);
    return rangeQuery(r.start, r.end);
  }

  /// `?from=&to=` (YYYY-MM-DD, both inclusive) for any window.
  static Map<String, String> rangeQuery(DateTime start, DateTime end) => {
    'from': _iso(start),
    'to': _iso(end),
  };

  /// First and last day of this range (device local date, [end] = today).
  /// "This week" starts on Monday (assumption, see BACKEND_QUESTIONS).
  ({DateTime start, DateTime end}) range([DateTime? now]) {
    final n = now ?? DateTime.now();
    final end = DateTime(n.year, n.month, n.day);
    final start = switch (this) {
      today => end,
      thisWeek => DateTime(end.year, end.month, end.day - (end.weekday - 1)),
      thisMonth => DateTime(end.year, end.month, 1),
      thisYear => DateTime(end.year, 1, 1),
      _ => DateTime(end.year, end.month, end.day - daysBack!),
    };
    return (start: start, end: end);
  }

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

num _num(Object? v) => v is num ? v : (num.tryParse('${v ?? ''}') ?? 0);
int _int(Object? v) => _num(v).toInt();
num? _numOrNull(Object? v) =>
    v is num ? v : (v == null ? null : num.tryParse('$v'));

/// `/dashboard/summary` (docs/API.md).
class DashboardSummary {
  const DashboardSummary({
    this.revenue = 0,
    this.appointments = 0,
    this.cancelledAppointments = 0,
    this.appointmentRate = 0,
    this.customers = 0,
    this.payments = 0,
    this.soldProducts = 0,
    this.revenueChangePct,
    this.appointmentsChangePct,
    this.customersChangePct,
    this.soldProductsChangePct,
  });

  final num revenue;
  final int appointments;
  final int cancelledAppointments;

  /// Percent 0-100.
  final int appointmentRate;
  final int customers;
  final num payments;
  final int soldProducts;

  /// % change vs the previous period, sent by newer servers (null = missing).
  final num? revenueChangePct;
  final num? appointmentsChangePct;
  final num? customersChangePct;
  final num? soldProductsChangePct;

  /// True when the server sent all four changes (no extra call needed).
  bool get hasAllChanges =>
      revenueChangePct != null &&
      appointmentsChangePct != null &&
      customersChangePct != null &&
      soldProductsChangePct != null;

  factory DashboardSummary.fromJson(Map<String, dynamic> j) => DashboardSummary(
    revenueChangePct: _numOrNull(j['revenue_change_pct']),
    appointmentsChangePct: _numOrNull(j['appointments_change_pct']),
    customersChangePct: _numOrNull(j['customers_change_pct']),
    soldProductsChangePct: _numOrNull(j['sold_products_change_pct']),
    revenue: _num(j['revenue']),
    appointments: _int(j['appointments']),
    cancelledAppointments: _int(j['cancelled_appointments']),
    appointmentRate: _int(j['appointment_rate']),
    customers: _int(j['customers']),
    payments: _num(j['payments']),
    soldProducts: _int(j['sold_products']),
  );
}

/// One point of the orders-per-day chart.
class OrdersPoint {
  const OrdersPoint({required this.date, required this.orders});
  final String date;
  final int orders;

  factory OrdersPoint.fromJson(Map<String, dynamic> j) =>
      OrdersPoint(date: '${j['date'] ?? ''}', orders: _int(j['orders']));
}

/// A ranked name with a count (top services / top products).
class RankedItem {
  const RankedItem({required this.name, required this.count});
  final String name;
  final int count;

  /// Services send `orders`, products send `quantity`.
  factory RankedItem.fromJson(Map<String, dynamic> j) => RankedItem(
    name: '${j['name'] ?? ''}',
    count: _int(j['orders'] ?? j['quantity']),
  );
}

/// Money collected per payment type (cash / card ...).
class PaymentSlice {
  const PaymentSlice({required this.type, required this.amount});
  final String type;
  final num amount;

  factory PaymentSlice.fromJson(Map<String, dynamic> j) =>
      PaymentSlice(type: '${j['type'] ?? ''}', amount: _num(j['amount']));
}

/// Which parts of the dashboard the current user may see.
class DashboardAccess {
  const DashboardAccess({
    this.money = false,
    this.appointments = false,
    this.customers = false,
    this.products = false,
  });

  final bool money;
  final bool appointments;
  final bool customers;
  final bool products;

  bool get any => money || appointments || customers || products;

  @override
  bool operator ==(Object other) =>
      other is DashboardAccess &&
      other.money == money &&
      other.appointments == appointments &&
      other.customers == customers &&
      other.products == products;

  @override
  int get hashCode => Object.hash(money, appointments, customers, products);
}
