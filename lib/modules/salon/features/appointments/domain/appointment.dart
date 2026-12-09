import 'package:pos/core/data/json_read.dart';
import 'package:pos/core/utils/day.dart';

/// Backend status values (docs/WEB_REFERENCE.md §3.1).
class AppointmentStatus {
  const AppointmentStatus._();

  static const open = 'Open';
  static const approved = 'Approved';
  static const inProgress = 'In Progress';
  static const done = 'Done';
  static const cancelled = 'Cancelled';

  static const all = [open, approved, inProgress, done, cancelled];

  /// Reads old / alias spellings the web accepts (pending, confirmed ...).
  static String normalize(String raw) {
    switch (raw.toLowerCase().replaceAll('_', ' ').trim()) {
      case 'approved':
      case 'confirmed':
        return approved;
      case 'in progress':
      case 'inprogress':
        return inProgress;
      case 'done':
      case 'completed':
        return done;
      case 'cancelled':
      case 'canceled':
        return cancelled;
      default:
        return open;
    }
  }
}

class AppointmentService {
  const AppointmentService({
    required this.serviceId,
    required this.name,
    this.unitPrice = 0,
    this.durationMinutes = 15,
    this.quantity = 1,
  });

  final String serviceId;
  final String name;
  final num unitPrice;
  final int durationMinutes;
  final int quantity;

  factory AppointmentService.fromJson(Map<String, dynamic> j) =>
      AppointmentService(
        serviceId: J.str(j, ['service_id', 'serviceId', 'id']),
        name: J.str(j, ['name']),
        unitPrice: J.number(j, ['unit_price', 'unitPrice', 'price']),
        durationMinutes: J.integer(j, [
          'duration_minutes',
          'durationMinutes',
        ], 15),
        quantity: J.integer(j, ['quantity'], 1),
      );

  Map<String, dynamic> toJson() => {
    'service_id': serviceId,
    'name': name,
    'unit_price': unitPrice,
    'duration_minutes': durationMinutes < 5 ? 5 : durationMinutes,
    'quantity': quantity,
  };
}

class Appointment {
  const Appointment({
    required this.id,
    this.number = '',
    this.customerName = '',
    this.customerPhone = '',
    this.staffId,
    this.staffName = '',
    this.date = '',
    this.startTime = '',
    this.status = AppointmentStatus.open,
    this.notes = '',
    this.total = 0,
    this.services = const [],
    this.invoiceId,
  });

  final String id;
  final String number;
  final String customerName;
  final String customerPhone;
  final String? staffId;
  final String staffName;

  /// `YYYY-MM-DD`.
  final String date;

  /// `HH:MM:SS`.
  final String startTime;
  final String status;
  final String notes;
  final num total;
  final List<AppointmentService> services;
  final String? invoiceId;

  bool get hasInvoice => invoiceId != null;

  /// The web hides Edit for completed or invoiced bookings.
  bool get canEdit =>
      status != AppointmentStatus.done &&
      status != AppointmentStatus.cancelled &&
      !hasInvoice;

  bool get canCheckout =>
      !hasInvoice &&
      (status == AppointmentStatus.approved ||
          status == AppointmentStatus.inProgress);

  /// Booked for a later day: it cannot be checked out yet (web rule).
  bool isFutureDate([DateTime? now]) => Day.isFuture(date, now);

  /// Checkout is allowed today (status + no invoice + not a future day).
  bool canCheckoutNow([DateTime? now]) => canCheckout && !isFutureDate(now);

  int get durationMinutes =>
      services.fold(0, (a, s) => a + s.durationMinutes * s.quantity);

  /// Same keys as [Appointment.fromJson] (offline copy for the POS).
  Map<String, dynamic> toJson() => {
    'id': id,
    'appointment_number': number,
    'customer_name': customerName,
    'customer_phone': customerPhone,
    'assigned_staff_id': staffId,
    'staff_name': staffName,
    'appointment_date': date,
    'start_time': startTime,
    'status': status,
    'notes': notes,
    'total_amount': total,
    'services': [for (final s in services) s.toJson()],
    'invoice_id': invoiceId,
  };

  factory Appointment.fromJson(Map<String, dynamic> j) {
    final services = J
        .list(j, ['services'])
        .map(AppointmentService.fromJson)
        .toList();
    final total = J.number(j, ['total_amount', 'totalAmount', 'total'], -1);
    return Appointment(
      id: J.str(j, ['id']),
      number: J.str(j, ['appointment_number', 'appointmentNumber']),
      customerName: J.str(j, ['customer_name', 'customerName']),
      customerPhone: J.str(j, ['customer_phone', 'customerPhone']),
      staffId: J.strOrNull(j, ['assigned_staff_id', 'assignedStaffId']),
      staffName: J.str(j, ['staff_name', 'staffName']),
      date: J.date(j, ['appointment_date', 'appointmentDate', 'date']),
      startTime: J.str(j, ['start_time', 'startTime']),
      status: AppointmentStatus.normalize(J.str(j, ['status'])),
      notes: J.str(j, ['notes']),
      total: total >= 0
          ? total
          : services.fold<num>(0, (a, s) => a + s.unitPrice * s.quantity),
      services: services,
      invoiceId: J.strOrNull(j, ['invoice_id', 'invoiceId']),
    );
  }
}

class AppointmentInput {
  const AppointmentInput({
    required this.customerName,
    required this.customerPhone,
    required this.services,
    required this.date,
    required this.startTime,
    this.staffId,
    this.notes = '',
  });

  final String customerName;
  final String customerPhone;
  final List<AppointmentService> services;
  final String date;

  /// `HH:MM:SS`.
  final String startTime;
  final String? staffId;
  final String notes;

  Map<String, dynamic> toCreateJson() => {
    'customer_name': customerName,
    'customer_phone': customerPhone,
    'assigned_staff_id': staffId,
    'appointment_date': date,
    'start_time': startTime,
    'notes': notes.isEmpty ? null : notes,
    'booking_source': 'walk_in',
    'services': [for (final s in services) s.toJson()],
  };

  /// PATCH body: customer fields are not editable (same as the web).
  Map<String, dynamic> toUpdateJson() => {
    'assigned_staff_id': staffId,
    'appointment_date': date,
    'start_time': startTime,
    'notes': notes.isEmpty ? null : notes,
    'services': [for (final s in services) s.toJson()],
  };
}
