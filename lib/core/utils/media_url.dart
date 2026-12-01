import 'package:pos/core/config/env.dart';

/// Relative upload paths (`/uploads/logo.png`) are served by the API host,
/// so they need the API base URL in front (web fix C11). Full URLs are kept.
String resolveMediaUrl(String url) {
  final u = url.trim();
  if (u.isEmpty) return '';
  if (u.startsWith('http://') || u.startsWith('https://')) return u;
  final base = Env.apiBaseUrl.replaceAll(RegExp(r'/+$'), '');
  return u.startsWith('/') ? '$base$u' : '$base/$u';
}
