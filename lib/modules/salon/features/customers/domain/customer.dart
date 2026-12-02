import 'package:pos/core/data/json_read.dart';

/// Gender values the backend knows (docs/WEB_REFERENCE.md §3.3).
const customerGenders = ['female', 'male', 'other', 'prefer_not_to_say'];

class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.phone = '',
    this.email,
    this.gender = 'prefer_not_to_say',
    this.totalVisits = 0,
    this.totalSpent = 0,
    this.lastVisit,
    this.otherIds = const [],
    this.otherNames = const [],
  });

  final String id;
  final String name;
  final String phone;
  final String? email;
  final String gender;
  final int totalVisits;
  final num totalSpent;
  final String? lastVisit;

  /// Duplicate records (same phone) merged into this row (web B5).
  final List<String> otherIds;

  /// Their names, shown as "Also: ..." under the name.
  final List<String> otherNames;

  List<String> get allIds => [id, ...otherIds];

  factory Customer.fromJson(Map<String, dynamic> j) => Customer(
    id: J.str(j, ['id']),
    name: J.str(j, ['name', 'full_name']),
    phone: J.str(j, ['phone']),
    email: J.strOrNull(j, ['email']),
    gender: J.str(j, ['gender'], 'prefer_not_to_say'),
    totalVisits: J.integer(j, ['totalVisits', 'total_visits']),
    totalSpent: J.number(j, ['totalSpent', 'total_spent']),
    lastVisit: J.strOrNull(j, ['lastVisit', 'last_visit']),
  );
}

/// Body for create / update.
class CustomerInput {
  const CustomerInput({
    required this.name,
    required this.phone,
    this.email,
    this.gender = 'prefer_not_to_say',
  });

  final String name;
  final String phone;
  final String? email;
  final String gender;

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'email': (email == null || email!.isEmpty) ? null : email,
    'gender': gender,
  };
}

class CustomerStats {
  const CustomerStats({
    this.total = 0,
    this.visits = 0,
    this.revenue = 0,
    this.avgSpend = 0,
  });

  final int total;
  final int visits;
  final num revenue;
  final num avgSpend;

  factory CustomerStats.fromJson(Map<String, dynamic> j) => CustomerStats(
    total: J.integer(j, ['totalCustomers', 'total_customers']),
    visits: J.integer(j, ['totalVisits', 'total_visits']),
    revenue: J.number(j, ['totalRevenue', 'total_revenue']),
    avgSpend: J.number(j, ['avgSpendPerCustomer', 'avg_spend_per_customer']),
  );
}

class CustomerVisit {
  const CustomerVisit({
    required this.id,
    this.number = '',
    this.date = '',
    this.service = '',
    this.staff = '',
    this.price = 0,
    this.status = '',
    this.notes = '',
  });

  final String id;
  final String number;
  final String date;
  final String service;
  final String staff;
  final num price;
  final String status;

  /// Treatment / allergy notes saved at checkout (shown under the line).
  final String notes;

  factory CustomerVisit.fromJson(Map<String, dynamic> j) => CustomerVisit(
    id: J.str(j, ['id', 'appointmentId', 'appointment_id']),
    number: J.str(j, [
      'appointmentNumber',
      'appointment_number',
      'invoiceNumber',
      'invoice_number',
    ]),
    date: J.date(j, ['date']),
    service: J.str(j, ['serviceName', 'service_name']),
    staff: J.str(j, ['staffName', 'staff_name']),
    price: J.number(j, ['price']),
    status: J.str(j, ['status']),
    notes: J.str(j, ['notes', 'treatmentNotes', 'treatment_notes']),
  );
}
