import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/router/app_redirect.dart';
import 'package:pos/modules/salon/salon_module.dart';
import 'package:pos/platform/shell/shell_nav.dart';

void main() {
  const salon = SalonModule();
  const owner = Session(role: UserRole.owner);
  const staff = Session(
    role: UserRole.staff,
    permissions: {'accessPosCheckout': true},
  );

  String? go(AsyncValue<Session?> s, String loc, {bool dev = false}) =>
      computeRedirect(
        session: s,
        location: loc,
        module: salon,
        perms: Permissions(s.value),
        debugScreens: dev,
      );

  test('first run (no language) → language picker; chosen → login', () {
    const out = AsyncData<Session?>(null);
    String? run(String loc, {required bool chosen}) => computeRedirect(
      session: out,
      location: loc,
      module: salon,
      perms: Permissions(null),
      languageChosen: chosen,
    );
    expect(run(AppPaths.splash, chosen: false), AppPaths.language);
    expect(run(AppPaths.language, chosen: false), isNull);
    expect(run(AppPaths.language, chosen: true), AppPaths.login);
  });

  test('splash waits for the animation', () {
    const o = AsyncData<Session?>(owner);
    expect(
      computeRedirect(
        session: o,
        location: AppPaths.splash,
        module: salon,
        perms: Permissions(owner),
        splashDone: false,
      ),
      isNull,
    );
  });

  test('start-up not finished: every page waits on the splash', () {
    const o = AsyncData<Session?>(owner);
    for (final loc in ['/', SalonModule.dashboardPath, AppPaths.login]) {
      expect(
        computeRedirect(
          session: o,
          location: loc,
          module: salon,
          perms: Permissions(owner),
          splashDone: false,
        ),
        AppPaths.splash,
        reason: loc,
      );
    }
  });

  test('loading → splash', () {
    expect(go(const AsyncLoading(), '/login'), AppPaths.splash);
    expect(go(const AsyncLoading(), AppPaths.splash), isNull);
  });

  test('logged out → login; login stays', () {
    const out = AsyncData<Session?>(null);
    expect(go(out, SalonModule.dashboardPath), AppPaths.login);
    expect(go(out, AppPaths.login), isNull);
    expect(go(out, AppPaths.devGallery), AppPaths.login);
    expect(go(out, AppPaths.devGallery, dev: true), isNull);
  });

  test('logged in leaves splash/login for the first allowed tab', () {
    const o = AsyncData<Session?>(owner);
    expect(go(o, AppPaths.splash), SalonModule.dashboardPath);
    expect(go(o, AppPaths.login), SalonModule.dashboardPath);
    const s = AsyncData<Session?>(staff);
    // The dashboard is open to everyone (it hides what staff may not see).
    expect(go(s, AppPaths.login), SalonModule.dashboardPath);
  });

  test('staff is blocked from pages without permission', () {
    const s = AsyncData<Session?>(staff);
    expect(go(s, SalonModule.customersPath), AppPaths.noAccess);
    expect(go(s, SalonModule.dashboardPath), isNull);
    expect(go(s, SalonModule.checkoutPath), isNull);
    expect(go(s, AppPaths.profile), isNull);
  });

  test('owner can open any salon page; other modules go home', () {
    const o = AsyncData<Session?>(owner);
    expect(go(o, SalonModule.customersPath), isNull);
    expect(go(o, '/retail/home'), SalonModule.dashboardPath);
  });

  test('locked app (biometric) only shows the unlock screen', () {
    const s = AsyncData<Session?>(owner);
    String? run(String loc, {required bool locked}) => computeRedirect(
      session: s,
      location: loc,
      module: salon,
      perms: Permissions(owner),
      locked: locked,
    );
    expect(run(SalonModule.dashboardPath, locked: true), AppPaths.unlock);
    expect(run(AppPaths.unlock, locked: true), isNull);
    // Unlocked: leaving the unlock screen goes home.
    expect(run(AppPaths.unlock, locked: false), SalonModule.dashboardPath);
  });

  group('always lands on the Dashboard', () {
    const noPerms = Session(role: UserRole.staff); // staff with no keys at all
    final users = {
      'owner': owner,
      'staff': staff,
      'no-permission staff': noPerms,
    };

    for (final e in users.entries) {
      final s = AsyncData<Session?>(e.value);
      test('${e.key}: login -> dashboard', () {
        expect(go(s, AppPaths.login), SalonModule.dashboardPath);
      });
      test('${e.key}: cold start while logged in -> dashboard', () {
        expect(go(s, AppPaths.splash), SalonModule.dashboardPath);
        expect(go(s, '/'), SalonModule.dashboardPath);
      });
      test('${e.key}: unlock -> dashboard', () {
        final r = computeRedirect(
          session: s,
          location: AppPaths.unlock,
          module: salon,
          perms: Permissions(e.value),
          locked: false,
        );
        expect(r, SalonModule.dashboardPath);
      });
      test('${e.key}: logout from More, then login -> dashboard', () {
        // 1. Logged in on More, user logs out: must go to login.
        const out = AsyncData<Session?>(null);
        expect(go(out, AppPaths.profile), AppPaths.login);
        // 2. Logging in again from the login screen: Dashboard, not More.
        expect(go(s, AppPaths.login), SalonModule.dashboardPath);
      });
    }

    test('homePath is never More for a salon user', () {
      for (final u in users.values) {
        expect(homePath(salon, Permissions(u)), isNot(AppPaths.profile));
      }
    });
  });
}
