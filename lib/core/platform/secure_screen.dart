import 'package:flutter/services.dart';
import 'package:pos/core/utils/logger.dart';

/// Blocks screenshots / screen recording / the Recents thumbnail
/// (Android FLAG_SECURE) while a sensitive screen is shown. Used on the lock
/// screen only (owner decision 2026-12-03). Failures are logged, never shown:
/// the screen still works without the flag (e.g. in tests).
class SecureScreen {
  const SecureScreen._();

  static const _channel = MethodChannel('lk.salora.pos/screen');

  static Future<void> set(bool secure) async {
    try {
      await _channel.invokeMethod<void>('secure', secure);
    } on MissingPluginException {
      // Widget tests / non-Android: nothing to do.
    } on PlatformException catch (e, st) {
      AppLogger.e('FLAG_SECURE failed', error: e, stackTrace: st);
    }
  }
}
