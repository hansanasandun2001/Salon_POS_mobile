import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:pos/core/auth/biometric_service.dart';

/// Throws like the real plugin does on cancel / lock-out.
class _Throwing extends LocalAuthentication {
  _Throwing(this.error);
  final Object error;

  @override
  Future<bool> authenticate({
    required String localizedReason,
    Iterable<Object> authMessages = const [],
    bool biometricOnly = false,
    bool sensitiveTransaction = true,
    bool persistAcrossBackgrounding = false,
  }) async => throw error;

  @override
  Future<bool> isDeviceSupported() async => throw error;
}

void main() {
  // Bug A4: LocalAuthException on cancel was not caught, the unlock screen
  // spun forever and "Use password" stayed disabled.
  for (final error in <Object>[
    PlatformException(code: 'NotAvailable'),
    Exception('userCanceled'),
    StateError('anything'),
  ]) {
    test('authenticate never throws (${error.runtimeType})', () async {
      final s = BiometricService(_Throwing(error));
      expect(await s.authenticate('x'), isFalse);
      expect(await s.isAvailable(), isFalse);
    });
  }
}
