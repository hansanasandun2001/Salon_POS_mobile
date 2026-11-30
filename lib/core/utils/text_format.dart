/// "senior hair stylist" / "bank_transfer" -> "Senior Hair Stylist" /
/// "Bank Transfer". The backend stores some labels as lowercase keys.
String titleCase(String raw) {
  final words = raw.replaceAll('_', ' ').trim().split(RegExp(r'\s+'));
  return words
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1))
      .join(' ');
}
