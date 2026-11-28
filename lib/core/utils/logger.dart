import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Tiny logger. Use this instead of `print`. Silent in release builds.
class AppLogger {
  const AppLogger._();

  static void d(String message, {String tag = 'app'}) {
    if (kDebugMode) developer.log(message, name: tag);
  }

  static void e(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String tag = 'app',
  }) {
    if (kDebugMode) {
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
