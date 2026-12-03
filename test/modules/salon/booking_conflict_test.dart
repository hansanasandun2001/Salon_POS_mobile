import 'package:flutter_test/flutter_test.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/appointments/domain/booking_conflict.dart';

Appointment _appt(
  String id,
  String start,
  int minutes, {
  String status = AppointmentStatus.approved,
  String date = '2026-12-04',
}) => Appointment(
  id: id,
  number: 'APT-$id',
  date: date,
  startTime: start,
  status: status,
  services: [
    AppointmentService(serviceId: 's', name: 'S', durationMinutes: minutes),
  ],
);

void main() {
  final day = [_appt('1', '10:00:00', 60), _appt('2', '13:00:00', 30)];

  Appointment? check(String start, int minutes, {String? exclude}) =>
      findBookingConflict(
        sameDay: day,
        date: '2026-12-04',
        startTime: start,
        durationMinutes: minutes,
        excludeId: exclude,
      );

  test('overlap is a conflict', () {
    expect(check('10:30:00', 30)?.id, '1');
    expect(check('09:30:00', 45)?.id, '1');
    expect(check('12:45:00', 30)?.id, '2');
  });

  test('touching ends are not a conflict', () {
    expect(check('11:00:00', 60), isNull);
    expect(check('09:00:00', 60), isNull);
    expect(check('13:30:00', 15), isNull);
  });

  test('the booking being edited is ignored', () {
    expect(check('10:15:00', 30, exclude: '1'), isNull);
  });

  test('cancelled bookings and other days never clash', () {
    final list = [
      _appt('c', '10:00:00', 60, status: AppointmentStatus.cancelled),
      _appt('d', '10:00:00', 60, date: '2026-12-05'),
    ];
    expect(
      findBookingConflict(
        sameDay: list,
        date: '2026-12-04',
        startTime: '10:00:00',
        durationMinutes: 30,
      ),
      isNull,
    );
  });

  test('a booking without service time counts as 45 minutes', () {
    final list = [_appt('z', '10:00:00', 0)];
    Appointment? at(String s) => findBookingConflict(
      sameDay: list,
      date: '2026-12-04',
      startTime: s,
      durationMinutes: 15,
    );
    expect(at('10:40:00')?.id, 'z');
    expect(at('10:45:00'), isNull);
  });

  test('minutesOfDay', () {
    expect(minutesOfDay('10:30:00'), 630);
    expect(minutesOfDay('07:05'), 425);
    expect(minutesOfDay('bad'), isNull);
  });
}
