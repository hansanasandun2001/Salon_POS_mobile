import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';

/// Minutes since midnight of an API time (`HH:MM` or `HH:MM:SS`); null if bad.
int? minutesOfDay(String time) {
  final p = time.split(':');
  if (p.length < 2) return null;
  final h = int.tryParse(p[0]);
  final m = int.tryParse(p[1]);
  if (h == null || m == null) return null;
  return h * 60 + m;
}

/// Web booking rule (appointment-modal): the same staff member cannot have two
/// non-cancelled bookings whose times overlap on the same day
/// (`newStart < otherEnd && newEnd > otherStart`). A booking with no service
/// time counts as 45 minutes; every booking lasts at least 5 minutes.
/// [sameDay] = the staff member's bookings of that day. [excludeId] = the
/// booking being edited. Returns the first clash, or null. Pure; unit tested.
Appointment? findBookingConflict({
  required List<Appointment> sameDay,
  required String date,
  required String startTime,
  required int durationMinutes,
  String? excludeId,
}) {
  final start = minutesOfDay(startTime);
  if (start == null) return null;
  final end = start + (durationMinutes < 5 ? 5 : durationMinutes);
  for (final a in sameDay) {
    if (a.id == excludeId ||
        a.date != date ||
        a.status == AppointmentStatus.cancelled) {
      continue;
    }
    final s = minutesOfDay(a.startTime);
    if (s == null) continue;
    final d = a.durationMinutes == 0 ? 45 : a.durationMinutes;
    final e = s + (d < 5 ? 5 : d);
    if (start < e && end > s) return a;
  }
  return null;
}
