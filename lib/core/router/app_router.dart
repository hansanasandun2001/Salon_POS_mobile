import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/auth/app_lock.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/config/env.dart';
import 'package:pos/core/l10n/locale_provider.dart';
import 'package:pos/core/router/app_redirect.dart';
import 'package:pos/core/utils/logger.dart';
import 'package:pos/core/widgets/gallery/widget_gallery_screen.dart';
import 'package:pos/core/widgets/no_access_view.dart';
import 'package:pos/modules/module_registry.dart';
import 'package:pos/platform/auth/language_picker_screen.dart';
import 'package:pos/platform/auth/login_screen.dart';
import 'package:pos/platform/auth/splash_screen.dart';
import 'package:pos/platform/auth/unlock_screen.dart';
import 'package:pos/platform/profile/more_screen.dart';
import 'package:pos/platform/shell/home_shell.dart';

/// The router's redirect, wired to the providers (tested in
/// test/core/router/app_router_test.dart).
///
/// Permissions and module are built from the session read RIGHT NOW. Using
/// `ref.read(permissionsProvider)` here returned the value from before the
/// session loaded (nothing allowed), so "home" became Profile after login
/// and on start (bug A3, seen in the route trace `/ -> /more`).
String? redirectFor(Ref ref, String location) {
  final session = ref.read(sessionProvider);
  final to = computeRedirect(
    session: session,
    location: location,
    module: moduleFor(session.value?.posType ?? 'salon'),
    perms: Permissions(session.value),
    debugScreens: Env.devTools,
    languageChosen: ref.read(localeProvider) != null,
    // Stay on the splash until we know whether the app starts locked.
    splashDone:
        ref.read(splashDoneProvider).hasValue &&
        ref.read(appLockProvider).hasValue,
    locked: ref.read(appLockProvider).value ?? false,
  );
  // Route trace in `adb logcat -s flutter` (debug builds only).
  AppLogger.d('$location -> ${to ?? 'stay'}', tag: 'router');
  return to;
}

/// The app's single GoRouter. Re-checks redirects whenever the session
/// changes (login, logout, token refresh failed).
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  GoRouter? routerRef;
  ref.listen(sessionProvider, (prev, next) {
    refresh.value++;
    // Fresh sign-in always lands on the home tab (Dashboard), never on a
    // page left over from the previous session (e.g. Profile).
    if (prev?.value == null && next.value != null) routerRef?.go('/');
  });
  ref.listen(localeProvider, (_, _) => refresh.value++);
  ref.listen(splashDoneProvider, (_, _) => refresh.value++);
  ref.listen(appLockProvider, (prev, next) {
    refresh.value++;
    // Unlocked with fingerprint / face: always show the Dashboard, never a
    // page restored from before the lock (e.g. Profile).
    if (prev?.value == true && next.value == false) routerRef?.go('/');
  });
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: AppPaths.splash,
    refreshListenable: refresh,
    redirect: (context, state) => redirectFor(ref, state.uri.path),
    routes: [
      GoRoute(path: AppPaths.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: AppPaths.language,
        builder: (_, _) => const LanguagePickerScreen(),
      ),
      GoRoute(path: AppPaths.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: AppPaths.unlock, builder: (_, _) => const UnlockScreen()),
      if (Env.devTools)
        GoRoute(
          path: AppPaths.devGallery,
          builder: (_, _) => const WidgetGalleryScreen(),
        ),
      // Home: bottom nav + tab pages of the module.
      ShellRoute(
        builder: (_, _, child) => HomeShell(child: child),
        routes: [
          for (final m in allModules) ...m.routes,
          GoRoute(
            path: AppPaths.more,
            pageBuilder: (_, _) => const NoTransitionPage(child: MoreScreen()),
          ),
          GoRoute(
            path: AppPaths.noAccess,
            pageBuilder: (_, _) =>
                const NoTransitionPage(child: Scaffold(body: NoAccessView())),
          ),
        ],
      ),
    ],
  );
  routerRef = router;
  ref.onDispose(router.dispose);
  return router;
});
