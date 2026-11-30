import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/app_lock.dart';
import 'package:pos/core/auth/session_provider.dart';

/// Locks (biometric on) or signs the user out after this long without a touch (or after the app was
/// in the background this long). Same idea as the web auto logout.
const Duration idleLogoutAfter = Duration(minutes: 15);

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _restart();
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
    _timer = Timer(idleLogoutAfter, _expire);
  }

  Future<void> _expire() async {
    if (ref.read(sessionProvider).value == null) return;
    // Biometric login on: only lock (unlock with finger / face, the stored
    // refresh token keeps the session). Off: full logout as before.
    if (await ref.read(appLockProvider.notifier).lockIfEnabled()) return;
    await ref.read(sessionProvider.notifier).signOut();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        DateTime.now().difference(_lastTouch) >= idleLogoutAfter) {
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
