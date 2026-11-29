/// Time range of the dashboard. [apiValue] is sent as `?period=`.
enum DashboardPeriod {
  today('today'),
  thisWeek('this_week'),
  thisMonth('this_month');

  const DashboardPeriod(this.apiValue);
  final String apiValue;
}

num _num(Object? v) => v is num ? v : (num.tryParse('${v ?? ''}') ?? 0);
int _int(Object? v) => _num(v).toInt();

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
  });

  final num revenue;
  final int appointments;
  final int cancelledAppointments;

  /// Percent 0-100.
  final int appointmentRate;
  final int customers;
  final num payments;
  final int soldProducts;

  factory DashboardSummary.fromJson(Map<String, dynamic> j) => DashboardSummary(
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

/// Everything the dashboard screen shows. Sections the user may not see
/// (or that failed to load) are empty lists.
class DashboardData {
  const DashboardData({
    required this.summary,
    this.serviceOrders = const [],
    this.topServices = const [],
    this.topProducts = const [],
    this.paymentTypes = const [],
  });

  final DashboardSummary summary;
  final List<OrdersPoint> serviceOrders;
  final List<RankedItem> topServices;
  final List<RankedItem> topProducts;
  final List<PaymentSlice> paymentTypes;

  /// True when the period has no activity at all.
  bool get isEmpty =>
      summary.revenue == 0 &&
      summary.appointments == 0 &&
      summary.customers == 0 &&
      summary.payments == 0 &&
      summary.soldProducts == 0 &&
      serviceOrders.every((p) => p.orders == 0);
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
