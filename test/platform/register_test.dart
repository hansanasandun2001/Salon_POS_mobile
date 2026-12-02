import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/theme/app_theme.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/auth/register/data/register_models.dart';
import 'package:pos/platform/auth/register/presentation/register_draft.dart';
import 'package:pos/platform/auth/register/presentation/widgets/register_owner_step.dart';

void main() {
  group('register JSON', () {
    test('initiate / resend answer', () {
      final s = RegisterCodeSent.fromJson({
        'success': true,
        'session_id': 'S1',
        'masked_email': 'h***@gmail.com',
        'masked_phone': '077****567',
        'expires_in': 600,
        'cooldown_seconds': 45,
      });
      expect(s.sessionId, 'S1');
      expect(s.maskedEmail, 'h***@gmail.com');
      expect(s.maskedPhone, '077****567');
      expect(s.cooldownSeconds, 45);
      expect(
        RegisterCodeSent.fromJson({'session_id': 'x'}).cooldownSeconds,
        60,
      );
    });

    test('referral + slug answers', () {
      final r = ReferralCheck.fromJson({
        'valid': true,
        'referral_code': 'GLAM-1',
        'referrer_name': 'Glam',
        'reward_hint': '1 month free',
      }, 'glam-1');
      expect(r.valid, isTrue);
      expect(r.referrerName, 'Glam');
      final bad = ReferralCheck.fromJson({
        'valid': false,
        'message': 'No',
      }, 'X');
      expect(bad.valid, isFalse);
      expect(bad.code, 'X');
      final s = SlugCheck.fromJson({'available': false, 'slug': 'a'}, 'a');
      expect(s.available, isFalse);
    });

    test('complete answer maps to the login shape', () {
      final r = RegisterResult.fromJson({
        'success': true,
        'access_token': 'A',
        'refresh_token': 'R',
        'token_type': 'bearer',
        'expires_in': 3600,
        'user': {
          'id': 'U',
          'email': 'o@x.lk',
          'full_name': 'Owner',
          'role': 'owner',
        },
        'salon': {
          'id': 'S',
          'name': 'Glam',
          'slug': 'glam',
          'referral_code': 'GLAM-9',
          'currency': 'LKR',
          'timezone': 'Asia/Colombo',
        },
      });
      expect(r.referralCode, 'GLAM-9');
      final j = r.toLoginJson();
      expect(j['access_token'], 'A');
      expect(j['refresh_token'], 'R');
      expect(j['user_id'], 'U');
      expect(j['salon_id'], 'S');
      expect(j['salon_name'], 'Glam');
      expect(j['role'], 'owner');
      expect(
        RegisterResult.fromJson({'access_token': 'A'}).refreshToken,
        isNull,
      );
    });

    test('complete body: optional fields left out, referral upper-cased', () {
      const f = RegisterForm(
        fullName: ' Kasun ',
        email: 'k@x.lk',
        phone: '0711415147',
        password: 'secret',
        referralCode: 'glam-1',
        salonName: 'Glam',
        city: 'Colombo',
      );
      final b = f.completeJson('TOKEN');
      expect(b['verification_token'], 'TOKEN');
      expect(b['full_name'], 'Kasun');
      expect(b['referral_code'], 'GLAM-1');
      expect(b.containsKey('slug'), isFalse);
      expect(b.containsKey('address'), isFalse);
      expect(b['currency'], 'LKR');
      expect(b['timezone'], 'Asia/Colombo');
      expect(f.ownerJson().containsKey('salon_name'), isFalse);
    });

    test('slugify', () {
      expect(slugify('Glamour Hair & Beauty!'), 'glamour-hair-beauty');
      expect(slugify('  --Sri  Bees-- '), 'sri-bees');
    });
  });

  group('step 1 validation', () {
    late RegisterDraft d;
    setUp(() => d = RegisterDraft());
    tearDown(() => d.dispose());

    test('empty form has every error', () {
      final e = RegisterOwnerStep.validate(d);
      expect([
        e.name,
        e.email,
        e.phone,
        e.password,
        e.terms,
      ], everyElement(isTrue));
    });

    test('valid form passes; 6-char password ok; mismatch caught', () {
      d.fullName.text = 'Kasun';
      d.email.text = 'k@x.lk';
      d.phone.text = '711415147';
      d.password.text = '123456';
      d.password2.text = '123456';
      d.agreed = true;
      expect(RegisterOwnerStep.validate(d).any, isFalse);
      d.password2.text = '1234567';
      expect(RegisterOwnerStep.validate(d).match, isTrue);
      d.password.text = '12345';
      expect(RegisterOwnerStep.validate(d).password, isTrue);
    });
  });

  testWidgets('step 1 shows errors and does not submit an empty form', (
    tester,
  ) async {
    final d = RegisterDraft();
    var submitted = false;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: RegisterOwnerStep(
                draft: d,
                busy: false,
                onSubmit: () => submitted = true,
                onSignIn: () {},
              ),
            ),
          ),
        ),
      ),
    );
    final button = find.text('Continue to Verification');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
    expect(submitted, isFalse);
    expect(find.text('Please enter your full name.'), findsOneWidget);
    expect(find.text('Phone number is required.'), findsOneWidget);
    expect(find.text('Please agree to the Terms of Service.'), findsOneWidget);
    d.dispose();
  });
}
