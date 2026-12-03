import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/theme/app_theme.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/auth/login_screen.dart';

void main() {
  testWidgets('email: Next moves to the password field and trims spaces', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LoginScreen(),
        ),
      ),
    );
    final fields = find.byType(TextField);
    final email = tester.widget<TextField>(fields.at(0));
    expect(email.keyboardType, TextInputType.emailAddress);
    expect(email.autofillHints, contains(AutofillHints.email));
    expect(email.textInputAction, TextInputAction.next);

    await tester.enterText(fields.at(0), '  owner@salon.lk ');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();

    expect(email.controller!.text, 'owner@salon.lk');
    final password = tester.widget<TextField>(fields.at(1));
    expect(password.focusNode!.hasFocus, isTrue);
  });
}
