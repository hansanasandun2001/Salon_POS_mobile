import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/modules/module_registry.dart';
import 'package:pos/modules/pos_module.dart';
import 'package:pos/platform/shell/shell_nav.dart';

/// Route paths used by the router and by redirect rules.
class AppPaths {
  const AppPaths._();

  static const splash = '/splash';
  static const login = '/login';
  static const noAccess = '/no-access';
  static const more = morePath;

  /// Debug-only screens (not reachable in release builds).
  static const devGallery = '/dev/widgets';
}

/// Decides where the user must go. `null` = stay where you are.
/// Pure function (no Flutter, no providers) so it is easy to test.
///
/// Rules:
/// 1. Session still loading → splash.
/// 2. Logged out → login (only login + debug screens are open).
/// 3. Logged in on splash / login / "/" → first allowed tab.
/// 4. Pages of another POS type → home.
/// 5. Page needs a permission the user lacks → no-access.
String? computeRedirect({
  required AsyncValue<Session?> session,
  required String location,
  required PosModule module,
  required Permissions perms,
  bool debugScreens = false,
}) {
  if (session.isLoading && !session.hasValue) {
    return location == AppPaths.splash ? null : AppPaths.splash;
  }

  final loggedIn = session.value != null;
  final isDev = debugScreens && location.startsWith('/dev/');

  if (!loggedIn) {
    if (location == AppPaths.login || isDev) return null;
    return AppPaths.login;
  }

  if (isDev) return null;

  final home = homePath(module, perms);
  if (location == AppPaths.splash ||
      location == AppPaths.login ||
      location == '/') {
    return home;
  }

  // Salon user must not open /retail/... pages.
  for (final m in allModules) {
    if (m.id != module.id && location.startsWith('/${m.id}/')) return home;
  }

  if (location == AppPaths.more || location == AppPaths.noAccess) return null;
  return perms.redirectIfDenied(
    module.permissionFor(location),
    AppPaths.noAccess,
  );
}
