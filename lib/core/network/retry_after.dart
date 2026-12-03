import 'dart:io' show HttpDate;

/// Longest wait we ever show (a wrong value must not lock the screen for days).
const maxRetryAfter = Duration(hours: 1);

/// Server said "too many attempts" in words (login lock, e.g. "Account locked").
final _lockText = RegExp(
  r'too many|locked|lockout|lock out|rate.?limit',
  caseSensitive: false,
);

/// True when a 4xx message says the caller is rate limited / locked out.
bool looksRateLimited(String? message) =>
    message != null && _lockText.hasMatch(message);

final _amount = RegExp(
  r'(\d+)\s*(minutes?|mins?|seconds?|secs?)\b',
  caseSensitive: false,
);

/// How long to wait, from the `Retry-After` header (seconds or an HTTP date)
/// or from words in the message ("try again in 5 minutes", "300 seconds").
/// `null` when the server gave no usable time. Result is 1 s .. [maxRetryAfter].
/// Pure; unit tested.
Duration? parseRetryAfter({String? header, String? message, DateTime? now}) {
  Duration? d;
  final h = header?.trim();
  if (h != null && h.isNotEmpty) {
    final secs = int.tryParse(h);
    if (secs != null) {
      d = Duration(seconds: secs);
    } else {
      try {
        d = HttpDate.parse(h).difference((now ?? DateTime.now()).toUtc());
      } catch (_) {
        // Not a date either: fall through to the message.
      }
    }
  }
  if (d == null && message != null) {
    final m = _amount.firstMatch(message);
    if (m != null) {
      final n = int.parse(m.group(1)!);
      d = m.group(2)!.toLowerCase().startsWith('m')
          ? Duration(minutes: n)
          : Duration(seconds: n);
    }
  }
  if (d == null) return null;
  if (d < const Duration(seconds: 1)) return const Duration(seconds: 1);
  return d > maxRetryAfter ? maxRetryAfter : d;
}
