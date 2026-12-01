import 'package:pos/core/data/json_read.dart';

/// Receipt layout (`GET/PUT salon/settings/layout`, WEB_REFERENCE §3.8.3).
class LayoutSettings {
  const LayoutSettings({
    this.template = 'modern',
    this.compact = false,
    this.showLogo = true,
    this.showStylist = true,
    this.showDuration = true,
    this.header = '',
    this.footer = '',
  });

  static const templates = ['modern', 'thermal', 'luxury'];

  final String template;
  final bool compact;
  final bool showLogo;
  final bool showStylist;
  final bool showDuration;
  final String header;
  final String footer;

  LayoutSettings copyWith({
    String? template,
    bool? compact,
    bool? showLogo,
    bool? showStylist,
    bool? showDuration,
    String? header,
    String? footer,
  }) => LayoutSettings(
    template: template ?? this.template,
    compact: compact ?? this.compact,
    showLogo: showLogo ?? this.showLogo,
    showStylist: showStylist ?? this.showStylist,
    showDuration: showDuration ?? this.showDuration,
    header: header ?? this.header,
    footer: footer ?? this.footer,
  );

  factory LayoutSettings.fromJson(Map<String, dynamic> j) {
    final tpl = J.str(j, ['selected_invoice_template'], 'modern');
    return LayoutSettings(
      template: templates.contains(tpl) ? tpl : 'modern',
      compact: J.boolean(j, ['compact_density']),
      showLogo: J.boolean(j, ['show_logo_on_receipt'], true),
      showStylist: J.boolean(j, ['show_specialist_on_receipt'], true),
      showDuration: J.boolean(j, ['show_appointment_duration'], true),
      header: J.str(j, ['receipt_header']),
      footer: J.str(j, ['receipt_footer']),
    );
  }

  Map<String, dynamic> toJson() => {
    'selected_invoice_template': template,
    'compact_density': compact,
    'show_logo_on_receipt': showLogo,
    'show_specialist_on_receipt': showStylist,
    'show_appointment_duration': showDuration,
    'receipt_header': header,
    'receipt_footer': footer,
  };
}

/// Notification preferences (`GET/PUT salon/notifications/preferences`,
/// WEB_REFERENCE §3.8.4). Nine fields.
class NotificationPrefs {
  const NotificationPrefs({
    this.inAppAppointments = true,
    this.inAppLowStock = true,
    this.inAppPayments = true,
    this.bookingSms = true,
    this.reminderSms = true,
    this.reminderHours = 2,
    this.whatsapp = true,
    this.lowStockEmail = true,
    this.managerEmail = '',
  });

  /// Reminder timing choices (hours before). Web default = 2.
  static const reminderChoices = [1, 2, 3, 6, 12, 24];

  final bool inAppAppointments;
  final bool inAppLowStock;
  final bool inAppPayments;
  final bool bookingSms;
  final bool reminderSms;
  final int reminderHours;
  final bool whatsapp;
  final bool lowStockEmail;
  final String managerEmail;

  NotificationPrefs copyWith({
    bool? inAppAppointments,
    bool? inAppLowStock,
    bool? inAppPayments,
    bool? bookingSms,
    bool? reminderSms,
    int? reminderHours,
    bool? whatsapp,
    bool? lowStockEmail,
    String? managerEmail,
  }) => NotificationPrefs(
    inAppAppointments: inAppAppointments ?? this.inAppAppointments,
    inAppLowStock: inAppLowStock ?? this.inAppLowStock,
    inAppPayments: inAppPayments ?? this.inAppPayments,
    bookingSms: bookingSms ?? this.bookingSms,
    reminderSms: reminderSms ?? this.reminderSms,
    reminderHours: reminderHours ?? this.reminderHours,
    whatsapp: whatsapp ?? this.whatsapp,
    lowStockEmail: lowStockEmail ?? this.lowStockEmail,
    managerEmail: managerEmail ?? this.managerEmail,
  );

  factory NotificationPrefs.fromJson(Map<String, dynamic> j) =>
      NotificationPrefs(
        inAppAppointments: J.boolean(j, ['in_app_appointments'], true),
        inAppLowStock: J.boolean(j, ['in_app_low_stock'], true),
        inAppPayments: J.boolean(j, ['in_app_payments'], true),
        bookingSms: J.boolean(j, ['enable_booking_confirmation_sms'], true),
        reminderSms: J.boolean(j, ['enable_sms_reminders'], true),
        reminderHours: J.integer(j, ['sms_advance_hours'], 2),
        whatsapp: J.boolean(j, ['enable_whatsapp_notifications'], true),
        lowStockEmail: J.boolean(j, ['enable_low_stock_email'], true),
        managerEmail: J.str(j, ['manager_notification_email']),
      );

  Map<String, dynamic> toJson() => {
    'in_app_appointments': inAppAppointments,
    'in_app_low_stock': inAppLowStock,
    'in_app_payments': inAppPayments,
    'enable_booking_confirmation_sms': bookingSms,
    'enable_sms_reminders': reminderSms,
    'sms_advance_hours': reminderHours,
    'enable_whatsapp_notifications': whatsapp,
    'enable_low_stock_email': lowStockEmail,
    'manager_notification_email': managerEmail,
  };
}

/// A staff role with its permission map (`salon/staff/roles`).
class StaffRole {
  const StaffRole({
    required this.id,
    required this.label,
    required this.value,
    this.description = '',
    this.permissions = const {},
    this.active = true,
    this.staffCount = 0,
  });

  final String id;
  final String label;
  final String value;
  final String description;
  final Map<String, bool> permissions;
  final bool active;
  final int staffCount;

  /// Built-in roles have ids that start with `default-` (web rule).
  bool get isBuiltIn => id.startsWith('default-');

  /// The id the backend wants in the URL (`id`, else the `value`).
  String get key => id.isNotEmpty ? id : value;

  factory StaffRole.fromJson(Map<String, dynamic> j) {
    final perms = <String, bool>{};
    final raw = j['permissions'];
    if (raw is Map) {
      raw.forEach((k, v) => perms[k.toString()] = v == true);
    }
    return StaffRole(
      id: J.str(j, ['id']),
      label: J.str(j, ['label', 'name', 'value']),
      value: J.str(j, ['value', 'label']),
      description: J.str(j, ['description']),
      permissions: perms,
      active: J.boolean(j, ['active'], true),
      staffCount: J.integer(j, ['staffCount', 'staff_count']),
    );
  }
}
