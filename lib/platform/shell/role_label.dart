import 'package:pos/core/auth/session.dart';

/// Role text for display: "salon_manager" -> "Salon manager".
/// Falls back to Owner / Staff when the backend role text is unknown.
String roleLabel(Session s) {
  final raw = s.roleName.replaceAll('_', ' ').trim();
  if (raw.isEmpty) return s.isOwner ? 'Owner' : 'Staff';
  return raw[0].toUpperCase() + raw.substring(1);
}

/// Name to show: full name, else e-mail, else business name.
String displayName(Session s) {
  if (s.userName.isNotEmpty) return s.userName;
  if (s.userEmail.isNotEmpty) return s.userEmail;
  return s.businessName;
}
