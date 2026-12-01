import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Tiny logger. Use this instead of `print`. Silent in release builds.
class AppLogger {
  const AppLogger._();

  /// Debug builds only. Also printed with `debugPrint` so it shows in
  /// `adb logcat -s flutter` (developer.log is only visible in DevTools).
  static void d(String message, {String tag = 'app'}) {
    if (kDebugMode) {
      developer.log(message, name: tag);
      debugPrint('[$tag] $message');
    }
  }

  static void e(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String tag = 'app',
  }) {
    if (kDebugMode) {
      debugPrint('[$tag] ERROR $message ${error ?? ''}');
      developer.log(
        message,
        name: tag,
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
