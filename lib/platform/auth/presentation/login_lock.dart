import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "Now" for the lock countdown. Tests override it.
final loginLockClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Login is locked after "too many attempts" (server: 5 wrong passwords =
/// 5 min per e-mail + IP, 20 login requests / min per IP). State = time left,
/// `null` = not locked. It ticks once a second and is computed from the end
/// time, so a phone that slept in the background shows the right time.
/// Not autoDispose: leaving and re-opening Login keeps the lock.
class LoginLock extends Notifier<Duration?> {
  DateTime? _until;
  Timer? _timer;

  @override
  Duration? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void lockFor(Duration wait) {
    _until = ref.read(loginLockClockProvider)().add(wait);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _tick();
  }

  void _tick() {
    final until = _until;
    if (until == null) return;
    final left = until.difference(ref.read(loginLockClockProvider)());
    if (left <= Duration.zero) {
      clear();
    } else {
      state = left;
    }
  }

  void clear() {
    _timer?.cancel();
    _timer = null;
    _until = null;
    state = null;
  }
}

final loginLockProvider = NotifierProvider<LoginLock, Duration?>(LoginLock.new);

/// Whole seconds left, rounded up (0.2 s left shows as 1 s, never 0).
int lockSecondsLeft(Duration left) => (left.inMilliseconds / 1000).ceil();

/// `m:ss` for the minutes message, e.g. 4:09.
String lockMinutesText(Duration left) {
  final s = lockSecondsLeft(left);
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}
