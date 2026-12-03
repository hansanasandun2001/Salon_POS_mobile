import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/network/api_exception.dart';
import 'package:pos/core/theme/app_theme.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/auth/data/auth_repository.dart';
import 'package:pos/platform/auth/login_screen.dart';
import 'package:pos/platform/auth/presentation/login_lock.dart';

/// Login that always answers "too many attempts" (or a wrong password).
class _FakeAuth implements AuthRepository {
  _FakeAuth(this.error);
  ApiException error;
  int calls = 0;

  @override
  Future<void> login({required String email, required String password}) async {
    calls++;
    throw error;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _locked = ApiException(
  type: ApiErrorType.rateLimited,
  message: 'Too many attempts',
  statusCode: 429,
  retryAfter: Duration(minutes: 5),
);

void main() {
  group('LoginLock countdown', () {
    testWidgets('counts down once a second and unlocks at zero', (
      tester,
    ) async {
      var now = DateTime(2026, 12, 3, 10);
      final c = ProviderContainer(
        overrides: [loginLockClockProvider.overrideWithValue(() => now)],
      );
      addTearDown(c.dispose);
      c.listen(loginLockProvider, (_, _) {}); // keep it alive

      expect(c.read(loginLockProvider), isNull);
      c.read(loginLockProvider.notifier).lockFor(const Duration(seconds: 3));
      expect(c.read(loginLockProvider), const Duration(seconds: 3));

      now = now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(c.read(loginLockProvider), const Duration(seconds: 2));

      now = now.add(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 2));
      expect(c.read(loginLockProvider), isNull);
    });

    testWidgets('a phone that slept shows the real time left', (tester) async {
      var now = DateTime(2026, 12, 3, 10);
      final c = ProviderContainer(
        overrides: [loginLockClockProvider.overrideWithValue(() => now)],
      );
      addTearDown(c.dispose);
      c.listen(loginLockProvider, (_, _) {});
      c.read(loginLockProvider.notifier).lockFor(const Duration(minutes: 5));
      now = now.add(const Duration(minutes: 3, seconds: 20)); // time passed
      await tester.pump(const Duration(seconds: 1)); // one tick
      expect(
        c.read(loginLockProvider),
        const Duration(minutes: 1, seconds: 40),
      );
      c.read(loginLockProvider.notifier).clear(); // stop the timer
      expect(c.read(loginLockProvider), isNull);
    });

    test('text helpers', () {
      expect(lockMinutesText(const Duration(minutes: 4, seconds: 9)), '4:09');
      expect(lockMinutesText(const Duration(minutes: 5)), '5:00');
      expect(lockSecondsLeft(const Duration(milliseconds: 200)), 1);
      expect(lockSecondsLeft(const Duration(seconds: 59)), 59);
    });
  });

  for (final code in ['en', 'si', 'ta']) {
    group('Login screen locked ($code)', () {
      late _FakeAuth auth;
      late DateTime now;

      Future<void> pumpLogin(WidgetTester tester, ApiException error) async {
        auth = _FakeAuth(error);
        now = DateTime(2026, 12, 3, 10);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authRepositoryProvider.overrideWithValue(auth),
              loginLockClockProvider.overrideWithValue(() => now),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              locale: Locale(code),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const LoginScreen(),
            ),
          ),
        );
      }

      Future<void> signIn(WidgetTester tester) async {
        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), 'owner@salon.lk');
        await tester.enterText(fields.at(1), 'wrong-pass');
        final label = AppLocalizations.of(
          tester.element(find.byType(LoginScreen)),
        ).loginButton;
        await tester.ensureVisible(find.text(label));
        await tester.tap(find.text(label));
        await tester.pump();
        await tester.pump();
      }

      Future<void> wait(WidgetTester tester, Duration d) async {
        now = now.add(d);
        await tester.pump(d);
      }

      bool buttonDisabled(WidgetTester tester) {
        final label = AppLocalizations.of(
          tester.element(find.byType(LoginScreen)),
        ).loginButton;
        final b = tester.widget<AppButton>(
          find.widgetWithText(AppButton, label),
        );
        return b.onPressed == null;
      }

      testWidgets('429 shows the countdown and disables Sign in', (
        tester,
      ) async {
        await pumpLogin(tester, _locked);
        expect(find.byKey(const Key('loginLockText')), findsNothing);
        await signIn(tester);

        final t = AppLocalizations.of(tester.element(find.byType(LoginScreen)));
        expect(find.byKey(const Key('loginLockText')), findsOneWidget);
        expect(find.text(t.loginLockedMinutes('5:00')), findsOneWidget);
        expect(buttonDisabled(tester), isTrue);
        expect(auth.calls, 1);

        // The countdown moves.
        await wait(tester, const Duration(seconds: 1));
        expect(find.text(t.loginLockedMinutes('4:59')), findsOneWidget);
        await wait(tester, const Duration(minutes: 4));
        expect(find.text(t.loginLockedMinutes('0:59')), findsNothing);
        expect(find.text(t.loginLockedSeconds('59')), findsOneWidget);
        expect(buttonDisabled(tester), isTrue);
      });

      testWidgets('the keyboard Done key cannot send a request while locked', (
        tester,
      ) async {
        await pumpLogin(tester, _locked);
        await signIn(tester);
        expect(auth.calls, 1);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();
        expect(auth.calls, 1);
      });

      testWidgets('Sign in is enabled again when the time is over', (
        tester,
      ) async {
        await pumpLogin(tester, _locked);
        await signIn(tester);
        expect(buttonDisabled(tester), isTrue);

        await wait(tester, const Duration(minutes: 5));
        await tester.pump();
        expect(buttonDisabled(tester), isFalse);
        expect(find.byKey(const Key('loginLockText')), findsNothing);
        // The old "too many attempts" text is gone, not just hidden.
        final t = AppLocalizations.of(tester.element(find.byType(LoginScreen)));
        expect(find.text(t.loginInvalidCredentials), findsNothing);
      });

      testWidgets('a normal wrong password does not lock', (tester) async {
        await pumpLogin(
          tester,
          const ApiException(
            type: ApiErrorType.unauthorized,
            message: 'Invalid email or password',
            statusCode: 401,
          ),
        );
        await signIn(tester);
        final t = AppLocalizations.of(tester.element(find.byType(LoginScreen)));
        expect(find.byKey(const Key('loginLockText')), findsNothing);
        expect(find.text(t.loginInvalidCredentials), findsOneWidget);
        expect(buttonDisabled(tester), isFalse);
      });
    });
  }
}
