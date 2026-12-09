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
  static const language = '/language';
  static const login = '/login';
  static const unlock = '/unlock';
  static const noAccess = '/no-access';
  static const profile = profilePath;

  /// Debug-only screens (not reachable in release builds).
  static const devGallery = '/dev/widgets';
}

/// Decides where the user must go. `null` = stay where you are.
/// Pure function (no Flutter, no providers) so it is easy to test.
///
/// Rules:
/// 0. Splash stays until the session is read AND the splash animation is done.
/// 1. Session still loading → splash.
/// 1b. Logged out + no language chosen yet (first run) → language picker.
/// 2. Logged out → login (only login + debug screens are open).
/// 3. Logged in on splash / login / "/" → first allowed tab.
/// 4. Pages of another POS type → home.
/// 3b. Logged in but the app is locked (biometric) → unlock screen only.
/// 5. Page needs a permission the user lacks → no-access.
String? computeRedirect({
  required AsyncValue<Session?> session,
  required String location,
  required PosModule module,
  required Permissions perms,
  bool debugScreens = false,
  bool languageChosen = true,
  bool splashDone = true,
  bool locked = false,
}) {
  // Until we know the session AND whether the app starts locked, every
  // route waits on the splash. Otherwise a cold start with biometric on
  // showed the Dashboard for a moment before the lock (found 2026-12-01).
  if (!splashDone) return location == AppPaths.splash ? null : AppPaths.splash;

  if (session.isLoading && !session.hasValue) {
    return location == AppPaths.splash ? null : AppPaths.splash;
  }

  final loggedIn = session.value != null;
  final isDev = debugScreens && location.startsWith('/dev/');

  if (!loggedIn) {
    if (!languageChosen) {
      return location == AppPaths.language ? null : AppPaths.language;
    }
    if (location == AppPaths.language) return AppPaths.login;
    if (location == AppPaths.login || isDev) return null;
    return AppPaths.login;
  }

  if (isDev) return null;

  if (locked) return location == AppPaths.unlock ? null : AppPaths.unlock;

  final home = homePath(module, perms);
  if (location == AppPaths.splash ||
      location == AppPaths.login ||
      location == AppPaths.language ||
      location == AppPaths.unlock ||
      location == '/') {
    return home;
  }

  // Salon user must not open /retail/... pages.
  for (final m in allModules) {
    if (m.id != module.id && location.startsWith('/${m.id}/')) return home;
  }

  if (location == AppPaths.profile || location == AppPaths.noAccess) {
    return null;
  }
  return perms.redirectIfDenied(
    module.permissionFor(location),
    AppPaths.noAccess,
  );
}
