// Frame-time measurement (docs/PERFORMANCE.md). Runs only when a QA login is
// passed at run time; the login is NEVER stored in the repo:
//   flutter drive --profile --driver=test_driver/perf_driver.dart \
//     --target=integration_test/perf_test.dart \
//     --dart-define-from-file=env/prod.json \
//     --dart-define=QA_EMAIL=... --dart-define=QA_PASSWORD=...
// Writes build/perf/<screen>.json (frame build / raster times, missed frames).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pos/core/widgets/app_nav_bar.dart';
import 'package:pos/main.dart' as app;

import 'helpers.dart';

const _email = String.fromEnvironment('QA_EMAIL');
const _password = String.fromEnvironment('QA_PASSWORD');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('scroll the main screens', skip: _email.isEmpty, (tester) async {
    await app.main();
    await reachLogin(tester);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), _email);
    await tester.enterText(fields.at(1), _password);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await pumpUntil(tester, find.byType(AppNavBar));
    final notNow = find.text('Not now');
    await pumpFor(tester, const Duration(seconds: 2));
    if (notNow.evaluate().isNotEmpty) await tester.tap(notNow);

    Future<void> scroll() async {
      final list = find.byType(Scrollable).first;
      for (var i = 0; i < 3; i++) {
        await tester.fling(list, const Offset(0, -900), 2500);
        await pumpFor(tester, const Duration(milliseconds: 900));
      }
      for (var i = 0; i < 3; i++) {
        await tester.fling(list, const Offset(0, 900), 2500);
        await pumpFor(tester, const Duration(milliseconds: 900));
      }
    }

    Future<void> measure(String key, Future<void> Function() open) async {
      await open();
      // Let the screen load its data from the server first.
      await pumpFor(tester, const Duration(seconds: 12));
      await binding.watchPerformance(scroll, reportKey: key);
    }

    Future<void> tab(String label) async {
      await tester.tap(
        find.descendant(of: find.byType(AppNavBar), matching: find.text(label)),
      );
    }

    await measure('dashboard', () async {});
    await measure('appointments', () => tab('Appt'));
    await measure('pos', () => tab('POS'));
    await measure('customers', () async {
      await tab('More');
      await pumpFor(tester, const Duration(seconds: 1));
      await tester.tap(find.text('Customers').last);
    });
  });
}
