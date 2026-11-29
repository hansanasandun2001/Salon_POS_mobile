/// Tolerant JSON readers. The backend sends both snake_case and camelCase in
/// different places (docs/WEB_REFERENCE.md), so every reader takes a list of
/// possible keys and returns a safe default instead of throwing.
class J {
  const J._();

  static Object? _pick(Map<String, dynamic> m, List<String> keys) {
    for (final k in keys) {
      final v = m[k];
      if (v != null) return v;
    }
    return null;
  }

  static String str(
    Map<String, dynamic> m,
    List<String> keys, [
    String d = '',
  ]) {
    final v = _pick(m, keys);
    return v == null ? d : v.toString();
  }

  static String? strOrNull(Map<String, dynamic> m, List<String> keys) {
    final v = _pick(m, keys);
    if (v == null) return null;
    final s = v.toString();
    return s.isEmpty ? null : s;
  }

  static num number(Map<String, dynamic> m, List<String> keys, [num d = 0]) {
    final v = _pick(m, keys);
    if (v is num) return v;
    return num.tryParse('${v ?? ''}') ?? d;
  }

  static int integer(Map<String, dynamic> m, List<String> keys, [int d = 0]) =>
      number(m, keys, d).toInt();

  static bool boolean(
    Map<String, dynamic> m,
    List<String> keys, [
    bool d = false,
  ]) {
    final v = _pick(m, keys);
    if (v is bool) return v;
    if (v is String) return v.toLowerCase() == 'true';
    if (v is num) return v != 0;
    return d;
  }

  static List<Map<String, dynamic>> list(
    Map<String, dynamic> m,
    List<String> keys,
  ) {
    final v = _pick(m, keys);
    if (v is! List) return const [];
    return v.whereType<Map<String, dynamic>>().toList();
  }

  static Map<String, dynamic> map(Map<String, dynamic> m, List<String> keys) {
    final v = _pick(m, keys);
    return v is Map<String, dynamic> ? v : const {};
  }

  static List<String> strings(Map<String, dynamic> m, List<String> keys) {
    final v = _pick(m, keys);
    if (v is! List) return const [];
    return v.map((e) => e.toString()).toList();
  }

  /// `YYYY-MM-DD` from "2026-11-30" or "2026-11-30T10:00:00".
  static String date(Map<String, dynamic> m, List<String> keys) {
    final s = str(m, keys);
    return s.length >= 10 ? s.substring(0, 10) : s;
  }
}
