import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:pos/core/utils/logger.dart';

/// Thin wrapper over `local_auth` (fingerprint / face). Nothing secret is
/// stored here: the phone checks the finger, we only get yes / no.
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
    } on PlatformException catch (e) {
      AppLogger.e('Biometric check failed', error: e, tag: 'bio');
      return false;
    }
  }

  /// Shows the system fingerprint / face prompt. Never throws.
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
      );
    } on PlatformException catch (e) {
      AppLogger.e('Biometric prompt failed', error: e, tag: 'bio');
      return false;
    }
  }
}

final biometricServiceProvider = Provider<BiometricService>(
  (ref) => BiometricService(),
);
