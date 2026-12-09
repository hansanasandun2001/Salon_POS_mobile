import 'package:pos/core/auth/permissions.dart';
import 'package:pos/modules/pos_module.dart';

/// Platform profile page (who am I, businesses, language, logout). Every POS
/// type gets it; everyone may open it (avatar in the header, drawer header).
const String profilePath = '/profile';

/// Bottom tabs this user may see: the module tabs filtered by permission.
/// Everything else is in the side drawer (1.1.2: no "More" tab).
List<NavItem> visibleNavItems(PosModule module, Permissions perms) =>
    perms.filter(module.bottomNav, (i) => i.permission);

/// Where to land after login: first allowed tab (falls back to Profile).
String homePath(PosModule module, Permissions perms) {
  final items = visibleNavItems(module, perms);
  return items.isEmpty ? profilePath : items.first.path;
}
