import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/app_lock.dart';
import 'package:pos/core/auth/idle_minutes.dart';
import 'package:pos/core/auth/session_provider.dart';

/// Locks (biometric on) or signs the user out after this long without a touch
/// (or after the app was in the background this long). Same idea as the web
/// auto logout. The time is a device setting (Settings > Security),
/// default [defaultIdleMinutes].

/// Wrap the whole app. Any touch restarts the timer. Does nothing while
/// nobody is logged in.
class IdleLogout extends ConsumerStatefulWidget {
  const IdleLogout({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<IdleLogout> createState() => _IdleLogoutState();
}

class _IdleLogoutState extends ConsumerState<IdleLogout>
    with WidgetsBindingObserver {
  Timer? _timer;
  DateTime _lastTouch = DateTime.now();

  Duration get _after => Duration(
    minutes: ref.read(idleMinutesProvider).value ?? defaultIdleMinutes,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _restart();
    // A new idle time applies straight away.
    ref.listenManual(idleMinutesProvider, (_, _) => _restart());
    // Unlocked or signed in: the idle clock starts again. Without this the
    // fingerprint prompt's pause/resume saw the OLD last touch and locked
    // the app again right after unlocking (lock loop, found 2026-12-01).
    ref.listenManual(appLockProvider, (prev, next) {
      if (prev?.value == true && next.value == false) _restart();
    });
    ref.listenManual(sessionProvider, (prev, next) {
      if (prev?.value == null && next.value != null) _restart();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  void _restart() {
    _lastTouch = DateTime.now();
    _timer?.cancel();
    _timer = Timer(_after, _expire);
  }

  Future<void> _expire() async {
    if (ref.read(sessionProvider).value == null) return;
    // Already locked (e.g. resume while the unlock prompt is open).
    if (ref.read(appLockProvider).value == true) return;
    // Biometric login on: only lock (unlock with finger / face, the stored
    // refresh token keeps the session). Off: full logout as before.
    if (await ref.read(appLockProvider.notifier).lockIfEnabled()) return;
    await ref.read(sessionProvider.notifier).signOut();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        DateTime.now().difference(_lastTouch) >= _after) {
      _expire();
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (_) => _restart(),
    onPointerMove: (_) => _lastTouch = DateTime.now(),
    child: widget.child,
  );
}
