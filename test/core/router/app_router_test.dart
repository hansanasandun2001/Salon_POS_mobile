import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/auth/app_lock.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/l10n/locale_provider.dart';
import 'package:pos/core/router/app_redirect.dart';
import 'package:pos/core/router/app_router.dart';
import 'package:pos/modules/salon/salon_module.dart';
import 'package:pos/platform/auth/splash_screen.dart';

class _Session extends SessionController {
  _Session(this._start);
  final Session? _start;

  @override
  Future<Session?> build() async => _start;

  void set(Session? s) => state = AsyncData(s);
}

class _Lock extends AppLock {
  @override
  Future<bool> build() async => false;
  void lock() => state = const AsyncData(true);
}

/// Calls the REAL router redirect (same providers as the app).
final _redirect = Provider<String? Function(String)>(
  (ref) =>
      (location) => redirectFor(ref, location),
);

Future<ProviderContainer> _container(Session? start) async {
  final c = ProviderContainer(
    overrides: [
      sessionProvider.overrideWith(() => _Session(start)),
      appLockProvider.overrideWith(_Lock.new),
      initialLocaleCodeProvider.overrideWithValue('en'),
      splashDoneProvider.overrideWith((ref) async {}),
    ],
  );
  await c.read(sessionProvider.future);
  await c.read(appLockProvider.future);
  await c.read(splashDoneProvider.future);
  return c;
}

void main() {
  const owner = Session(role: UserRole.owner, roleName: 'admin');
  const staff = Session(
    role: UserRole.staff,
    permissions: {'viewAppointments': true},
  );

  for (final user in {'owner': owner, 'staff': staff}.entries) {
    test('${user.key}: login lands on Dashboard, not Profile', () async {
      final c = await _container(null);
      addTearDown(c.dispose);
      // The old code cached "no session = nothing allowed" here.
      c.read(permissionsProvider);
      final go = c.read(_redirect);
      expect(go(AppPaths.login), isNull);

      (c.read(sessionProvider.notifier) as _Session).set(user.value);
      expect(go('/'), SalonModule.dashboardPath);
      expect(go(AppPaths.login), SalonModule.dashboardPath);
    });

    test('${user.key}: cold start while logged in -> Dashboard', () async {
      final c = await _container(user.value);
      addTearDown(c.dispose);
      final go = c.read(_redirect);
      expect(go(AppPaths.splash), SalonModule.dashboardPath);
      expect(go('/'), SalonModule.dashboardPath);
    });

    test(
      '${user.key}: logout from Profile, login again -> Dashboard',
      () async {
        final c = await _container(user.value);
        addTearDown(c.dispose);
        final go = c.read(_redirect);
        expect(go(AppPaths.profile), isNull);
        final s = c.read(sessionProvider.notifier) as _Session;
        s.set(null);
        expect(go(AppPaths.profile), AppPaths.login);
        s.set(user.value);
        expect(go(AppPaths.login), SalonModule.dashboardPath);
      },
    );

    test('${user.key}: biometric unlock -> Dashboard', () async {
      final c = await _container(user.value);
      addTearDown(c.dispose);
      final go = c.read(_redirect);
      final lock = c.read(appLockProvider.notifier) as _Lock;
      lock.lock();
      expect(go(SalonModule.dashboardPath), AppPaths.unlock);
      lock.unlock();
      expect(go(AppPaths.unlock), SalonModule.dashboardPath);
    });
  }
}
