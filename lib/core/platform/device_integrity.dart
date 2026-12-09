import 'package:flutter/services.dart';
import 'package:pos/core/utils/logger.dart';

/// Result of the native root / emulator check (MainActivity "integrity").
class DeviceRisk {
  const DeviceRisk({this.rooted = false, this.emulator = false});
  final bool rooted;
  final bool emulator;

  /// Warn only on a real rooted phone. Emulators (our test devices) are
  /// often "rooted" images; they are only logged.
  bool get shouldWarn => rooted && !emulator;
}

/// Package-free root check (owner decision 2026-12-09: warn, never block).
class DeviceIntegrity {
  const DeviceIntegrity._();

  static const _channel = MethodChannel('lk.salora.pos/screen');

  static Future<DeviceRisk> check() async {
    try {
      final m = await _channel.invokeMapMethod<String, Object?>('integrity');
      final risk = DeviceRisk(
        rooted: m?['rooted'] == true,
        emulator: m?['emulator'] == true,
      );
      if (risk.rooted) {
        AppLogger.d('device rooted (emulator: ${risk.emulator})', tag: 'sec');
      }
      return risk;
    } on MissingPluginException {
      return const DeviceRisk(); // widget tests / non-Android
    } on PlatformException catch (e, st) {
      AppLogger.e('integrity check failed', error: e, stackTrace: st);
      return const DeviceRisk();
    }
  }
}
