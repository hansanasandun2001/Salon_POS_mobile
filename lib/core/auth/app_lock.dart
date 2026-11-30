import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/storage/secure_store.dart';

/// Is the app locked (waiting for fingerprint / face)?
///
/// Starts locked when the user turned biometric login on and a session is
/// stored. Idle time locks it again. Logout clears everything, so the lock
/// also opens (there is nothing left to protect).
class AppLock extends AsyncNotifier<bool> {
  SecureStore get _store => ref.read(secureStoreProvider);

  @override
  Future<bool> build() async {
    ref.listen(sessionProvider, (prev, next) {
      if (next.value == null && state.value == true) {
        state = const AsyncData(false);
      }
    });
    final session = await ref.read(sessionProvider.future);
    // Nobody logged in: nothing to lock (and no storage read needed).
    if (session == null) return false;
    return isEnabled();
  }

  /// Is biometric login switched on for this phone?
  /// A storage error counts as "off" so the app can never get stuck locked.
  Future<bool> isEnabled() async {
    try {
      return await _store.readBiometricChoice() ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> setEnabled(bool on) => _store.saveBiometricChoice(on);

  /// Idle timeout: lock when biometric is on. Returns false when it is off
  /// (the caller then logs out as before).
  Future<bool> lockIfEnabled() async {
    if (!await isEnabled()) return false;
    state = const AsyncData(true);
    return true;
  }

  void unlock() => state = const AsyncData(false);
}

final appLockProvider = AsyncNotifierProvider<AppLock, bool>(AppLock.new);
