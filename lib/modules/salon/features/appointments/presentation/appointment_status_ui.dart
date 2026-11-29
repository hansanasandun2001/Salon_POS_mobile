import 'package:pos/core/widgets/status_chip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';

/// Localized label for a backend status (web wording: Pending, Confirmed ...).
String appointmentStatusLabel(AppLocalizations t, String status) =>
    switch (status) {
      AppointmentStatus.approved => t.apptStatusApproved,
      AppointmentStatus.inProgress => t.apptStatusInProgress,
      AppointmentStatus.done => t.apptStatusDone,
      AppointmentStatus.cancelled => t.apptStatusCancelled,
      _ => t.apptStatusOpen,
    };

StatusKind appointmentStatusKind(String status) => switch (status) {
  AppointmentStatus.approved => StatusKind.neutral,
  AppointmentStatus.inProgress => StatusKind.warning,
  AppointmentStatus.done => StatusKind.success,
  AppointmentStatus.cancelled => StatusKind.error,
  _ => StatusKind.warning,
};

/// `HH:MM:SS` or `HH:MM` → `hh:mm AM/PM` (like the web).
String formatApiTime(String t) {
  final p = t.split(':');
  if (p.length < 2) return t;
  final h = int.tryParse(p[0]);
  if (h == null) return t;
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '${h12.toString().padLeft(2, '0')}:${p[1]} ${h >= 12 ? 'PM' : 'AM'}';
}
