// Smoke test on a real device / emulator:
//   flutter test integration_test/app_smoke_test.dart \
//     --dart-define-from-file=env/prod.json [--dart-define=DEV_TOOLS=true]
// App start -> (first run: language picker -> English) -> Login renders.
// With DEV_TOOLS=true (debug only): fake owner sign-in -> the shell with the
// bottom nav (Dashboard) renders.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pos/core/config/env.dart';
import 'package:pos/core/widgets/app_nav_bar.dart';
import 'package:pos/main.dart' as app;
import 'package:pos/platform/auth/login_screen.dart';

import 'helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app starts on the login screen', (tester) async {
    // main() installs the friendly error card; the test framework wants the
    // original builder back when the test ends.
    final errorBuilder = ErrorWidget.builder;
    await app.main();
    await reachLogin(tester);
    expect(find.byType(LoginScreen), findsOneWidget);

    if (!Env.devTools) {
      ErrorWidget.builder = errorBuilder;
      return;
    }
    final dev = find.text('DEV: sign in as owner');
    await tester.ensureVisible(dev);
    await tester.pump();
    await tester.tap(dev);
    await pumpUntil(tester, find.byType(AppNavBar));
    expect(find.byType(AppNavBar), findsOneWidget);
    ErrorWidget.builder = errorBuilder;
  });
}
