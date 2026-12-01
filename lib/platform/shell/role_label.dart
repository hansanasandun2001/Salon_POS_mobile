import 'package:pos/core/auth/session.dart';

/// Role text for display: backend role with '_' as spaces, first letter
/// upper-cased (web: login/index.tsx). Empty role → '' (the caller shows
/// nothing rather than an untranslated word).
String roleLabel(Session s) {
  final raw = s.roleName.replaceAll('_', ' ').trim();
  if (raw.isEmpty) return '';
  return raw[0].toUpperCase() + raw.substring(1);
}

/// Name to show: full name; else made from the e-mail like the web
/// (`formatDisplayName`: "anju.perera@x.lk" → "Anju Perera"); else the
/// business name.
String displayName(Session s) {
  if (s.userName.trim().isNotEmpty) return s.userName.trim();
  final local = s.userEmail.split('@').first;
  final words = local
      .split(RegExp(r'[._\-+0-9]+'))
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase());
  final name = words.join(' ');
  if (name.isNotEmpty) return name;
  return s.businessName;
}
