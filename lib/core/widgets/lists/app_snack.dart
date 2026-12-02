import 'package:flutter/material.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Snackbar helpers + one place that turns any error into a friendly text.
class AppSnack {
  const AppSnack._();

  static void success(BuildContext context, String message) =>
      _show(context, message);

  /// Neutral hint, e.g. "Press back again to exit".
  static void info(BuildContext context, String message) =>
      _show(context, message);

  static void error(BuildContext context, Object error) =>
      _show(context, errorText(context, error));

  static void _show(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Localized text for an error. Backend messages are shown for 4xx (they say
/// what is wrong); network / permission / server errors use our own words.
String errorText(BuildContext context, Object error) {
  final t = AppLocalizations.of(context);
  if (error is ApiException) {
    if (error.type == ApiErrorType.timeout) return t.errorTimeout;
    if (error.isOffline) return t.errorNetwork;
    // 4xx with the backend's own reason (web shows detail too), e.g. 403
    // "Plan limit reached: ... allows up to 10 staff members".
    final code = error.statusCode ?? 0;
    if (error.hasDetail && code >= 400 && code < 500) return error.message;
    if (error.type == ApiErrorType.forbidden) return t.errorForbidden;
    // 5xx: say it is the server, with the code, so it can be reported.
    if (error.type == ApiErrorType.server) return t.errorServer('$code');
  }
  return t.errorGeneric;
}
