// End-to-end flow on an emulator against the live / test backend:
// login -> Dashboard -> POS sale (1 item, Cash Full) -> receipt -> New sale
// -> drawer -> Logout -> Login.
// It makes ONE real sale, so use only the QA test salon (owner decision 6a).
// The login is passed at run time and NEVER stored in the repo:
//   flutter test integration_test/pos_sale_flow_test.dart \
//     --dart-define-from-file=env/prod.json \
//     --dart-define=QA_EMAIL=... --dart-define=QA_PASSWORD=... \
//     --dart-define=QA_SALON="<exact test salon name>"
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/widgets/app_nav_bar.dart';
import 'package:pos/main.dart' as app;
import 'package:pos/modules/salon/features/checkout/presentation/receipt_page.dart';
import 'package:pos/modules/salon/features/dashboard/presentation/dashboard_screen.dart';
import 'package:pos/platform/auth/login_screen.dart';

import 'helpers.dart';

const _email = String.fromEnvironment('QA_EMAIL');
const _password = String.fromEnvironment('QA_PASSWORD');

// Exact salon name of the TEST salon. The test makes a real sale, so it stops
// before the sale if the login belongs to any other salon (2026-12-09 lesson).
const _salon = String.fromEnvironment('QA_SALON');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'login -> POS sale -> receipt -> logout',
    skip: _email.isEmpty || _salon.isEmpty,
    (tester) async {
      final errorBuilder = ErrorWidget.builder;
      await app.main();
      await reachLogin(tester);

      // Device keyboards are not registered in tests: set the controllers.
      final fields = find.byType(TextField);
      tester.widget<TextField>(fields.at(0)).controller!.text = _email;
      tester.widget<TextField>(fields.at(1)).controller!.text = _password;
      await tester.pump();
      final signIn = find.text('Sign in');
      await tester.ensureVisible(signIn);
      await tester.tap(signIn);
      await pumpUntil(
        tester,
        find.byType(DashboardScreen),
        timeout: const Duration(seconds: 120),
      );
      // First-login dialogs (biometric offer, root warning) if they show.
      await pumpFor(tester, const Duration(seconds: 2));
      for (final close in ['Not now', 'I understand']) {
        if (find.text(close).evaluate().isNotEmpty) {
          await tester.tap(find.text(close));
          await pumpFor(tester, const Duration(milliseconds: 500));
        }
      }

      final session = ProviderScope.containerOf(
        tester.element(find.byType(DashboardScreen)),
      ).read(sessionProvider).value;
      expect(
        session?.businessName,
        _salon,
        reason: 'Not the test salon: no sale is made.',
      );

      // 4 bottom tabs, no "More".
      final nav = find.byType(AppNavBar);
      expect(
        find.descendant(of: nav, matching: find.text('More')),
        findsNothing,
      );

      // POS: add the first sellable item, pay cash in full.
      await tester.tap(find.descendant(of: nav, matching: find.text('POS')));
      // A salon may sell only services: switch tab when products are empty.
      try {
        await pumpUntil(
          tester,
          find.text('+ Add'),
          timeout: const Duration(seconds: 20),
        );
      } on TestFailure {
        await tester.tap(find.textContaining('Extra Services').first);
        await pumpUntil(tester, find.text('+ Add'));
      }
      await tester.tap(find.text('+ Add').first);
      await pumpFor(tester, const Duration(seconds: 4)); // "Added" snackbar
      final page = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Cash Full'),
        200,
        scrollable: page,
      );
      // Middle of the screen, not under the bottom bar.
      await Scrollable.ensureVisible(
        tester.element(find.text('Cash Full')),
        alignment: 0.5,
      );
      await tester.pump();
      await tester.tap(find.text('Cash Full'));
      await pumpFor(tester, const Duration(milliseconds: 500));
      final complete = find.text('Complete Checkout');
      await pumpUntil(tester, complete, timeout: const Duration(seconds: 5));
      final at = tester.getCenter(complete);
      await tester.tapAt(at);
      // Second tap of a double tap on the same spot: the button is busy now.
      await tester.tapAt(at);
      await pumpUntil(
        tester,
        find.byType(ReceiptPage),
        timeout: const Duration(seconds: 90),
      );
      expect(find.textContaining('Invoice'), findsWidgets);

      // Back to an empty POS, then log out from the drawer.
      await tester.tap(find.text('New sale'));
      await pumpFor(tester, const Duration(seconds: 1));
      await tester.tap(find.byTooltip('Menu').first);
      await pumpFor(tester, const Duration(seconds: 1));
      await tester.tap(find.text('Logout').last);
      await pumpUntil(tester, find.byType(LoginScreen));
      ErrorWidget.builder = errorBuilder;
    },
  );
}
