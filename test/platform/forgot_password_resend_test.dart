import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/auth/data/password_reset_repository.dart';
import 'package:pos/platform/auth/forgot_password_page.dart';

class _NoClient implements ApiClient {
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Live server shape: resend answers WITHOUT masked_email.
class _FakeReset extends PasswordResetRepository {
  _FakeReset() : super(_NoClient());
  String? resentWith;

  @override
  Future<ResetCodeSent> initiate(String email) async => const ResetCodeSent(
    sessionId: 's1',
    maskedEmail: 'h***1@gmail.com',
    cooldownSeconds: 0,
  );

  @override
  Future<ResetCodeSent> resend(String sessionId, String email) async {
    resentWith = sessionId;
    return const ResetCodeSent(sessionId: '', cooldownSeconds: 0);
  }
}

void main() {
  testWidgets('after Resend the e-mail and session are kept', (tester) async {
    final repo = _FakeReset();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [passwordResetRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ForgotPasswordPage(),
        ),
      ),
    );
    final t = lookupAppLocalizations(const Locale('en'));
    await tester.enterText(find.byType(TextField).first, 'owner@test.lk');
    await tester.tap(find.text(t.resetContinue));
    await tester.pumpAndSettle();
    final hint = t.resetCodeHint('h***1@gmail.com');
    expect(find.text(hint), findsOneWidget);

    await tester.tap(find.text(t.resetResend));
    await tester.pumpAndSettle();
    expect(repo.resentWith, 's1');
    expect(find.text(hint), findsOneWidget, reason: 'not "sent to ."');
  });
}
