import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/app.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/l10n/locale_provider.dart';

/// Session that is always "logged out" (no phone storage in tests).
class _LoggedOut extends SessionController {
  @override
  Future<Session?> build() async => null;
}

void main() {
  testWidgets('logged-out user ends up on the login screen', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(_LoggedOut.new),
          initialLocaleCodeProvider.overrideWithValue('en'),
        ],
        child: const SaloraApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 3)); // splash animation
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
  });
}
