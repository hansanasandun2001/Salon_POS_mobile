import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:pos/core/utils/logger.dart';

/// Thin wrapper over `local_auth` (fingerprint / face). Nothing secret is
/// stored here: the phone checks the finger, we only get yes / no.
///
/// Every error is caught: `local_auth` throws `LocalAuthException` on cancel,
/// lock-out or "no hardware" (older versions threw `PlatformException`). An
/// uncaught one left the unlock screen spinning forever (bug A4).
class BiometricService {
  BiometricService([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  /// True when the phone has the hardware AND at least one finger / face
  /// enrolled. False on devices without biometrics (the app then simply never
  /// offers the feature).
  Future<bool> isAvailable() async {
    try {
      if (!await _auth.isDeviceSupported()) return false;
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
    } catch (e) {
      AppLogger.e('Biometric check failed', error: e, tag: 'bio');
      return false;
    }
  }

  /// Shows the system fingerprint / face prompt. Never throws: cancel,
  /// too many wrong fingers or any error = `false`.
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
      );
    } catch (e) {
      AppLogger.e('Biometric prompt failed', error: e, tag: 'bio');
      return false;
    }
  }
}

final biometricServiceProvider = Provider<BiometricService>(
  (ref) => BiometricService(),
);
