import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/app.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';

/// Session that is always "logged out" (no phone storage in tests).
class _LoggedOut extends SessionController {
  @override
  Future<Session?> build() async => null;
}

void main() {
  testWidgets('logged-out user ends up on the login screen', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionProvider.overrideWith(_LoggedOut.new)],
        child: const SaloraApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
  });
}
