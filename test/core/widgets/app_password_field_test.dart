import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/widgets/app_password_field.dart';
import 'package:pos/core/widgets/otp_code_field.dart';
import 'package:pos/l10n/app_localizations.dart';

Widget _wrap(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: Padding(padding: const EdgeInsets.all(16), child: child),
  ),
);

void main() {
  testWidgets('eye icon toggles obscureText', (tester) async {
    await tester.pumpWidget(_wrap(const AppPasswordField(label: 'Password')));
    TextField field() => tester.widget<TextField>(find.byType(TextField));

    expect(field().obscureText, isTrue);
    expect(find.byTooltip('Show password'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(field().obscureText, isFalse);
    expect(find.byTooltip('Hide password'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pump();
    expect(field().obscureText, isTrue);
  });

  testWidgets('OTP field keeps digits only and max 6 (paste "123 456 7")', (
    tester,
  ) async {
    final c = TextEditingController();
    String? done;
    await tester.pumpWidget(
      _wrap(OtpCodeField(controller: c, onCompleted: (v) => done = v)),
    );
    await tester.enterText(find.byType(TextField), '123 456 7');
    await tester.pump();
    expect(c.text, '123456');
    expect(done, '123456');
    expect(find.text('6'), findsOneWidget);
  });
}
