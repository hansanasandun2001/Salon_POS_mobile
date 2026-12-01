import 'package:flutter/foundation.dart';

/// App settings that come from `--dart-define` at run/build time.
/// Example: flutter run --dart-define=API_BASE_URL=https://example.com
class Env {
  const Env._();

  /// Backend base URL. No default on purpose: if it is missing we want to know.
  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Public catalog / booking site that service and product links point to
  /// (web default). Override with `--dart-define=SHARE_WEB_URL=...`.
  static const String shareWebUrl = String.fromEnvironment(
    'SHARE_WEB_URL',
    defaultValue: 'https://salorashare.netlify.app',
  );

  /// Main Salora web site (web `SALORA_WEB_URL`). Override with
  /// `--dart-define=SALORA_WEB_URL=...`.
  static const String saloraWebUrl = String.fromEnvironment(
    'SALORA_WEB_URL',
    defaultValue: 'https://salora.lk',
  );

  /// Web registration page (the referral link uses the same path).
  static String get registerUrl => '$saloraWebUrl/register';

  static const bool _devToolsFlag = bool.fromEnvironment('DEV_TOOLS');

  /// Dev-only buttons/screens (fake sign-in, widget gallery). Can never be
  /// on in a release build, even if DEV_TOOLS=true is passed by mistake.
  static bool get devTools => kDebugMode && _devToolsFlag;

  /// True when API_BASE_URL was given AND is safe: HTTPS only. Plain http is
  /// allowed in debug builds only (local backend / emulator).
  static bool get hasApiBaseUrl => isSafeBaseUrl(apiBaseUrl);

  /// HTTPS only; http only when [allowHttp] (debug builds).
  static bool isSafeBaseUrl(String url, {bool? allowHttp}) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || uri.host.isEmpty) return false;
    if (uri.scheme == 'https') return true;
    return uri.scheme == 'http' && (allowHttp ?? kDebugMode);
  }
}
