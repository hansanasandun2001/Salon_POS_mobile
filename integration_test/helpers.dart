import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/platform/auth/login_screen.dart';

/// Pumps frames (100 ms each) until [finder] finds something or [timeout].
/// Network calls in these tests hit the real server, which can be slow.
Future<void> pumpUntil(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 60),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
  // Say what WAS on screen (error text, dialog ...), to make a failure clear.
  final texts = find
      .byType(Text)
      .evaluate()
      .map((e) => (e.widget as Text).data)
      .whereType<String>()
      .take(30)
      .join(' | ');
  throw TestFailure('Timed out waiting for $finder. On screen: $texts');
}

/// Pumps for a fixed time (lets data load; never waits for "settle",
/// because skeletons animate forever).
Future<void> pumpFor(WidgetTester tester, Duration d) async {
  final end = DateTime.now().add(d);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// From a fresh start: picks English on the first-run language picker if it
/// shows, then waits for the login screen.
Future<void> reachLogin(WidgetTester tester) async {
  final english = find.text('English');
  final login = find.byType(LoginScreen);
  final end = DateTime.now().add(const Duration(seconds: 60));
  while (login.evaluate().isEmpty && DateTime.now().isBefore(end)) {
    if (english.evaluate().isNotEmpty) await tester.tap(english.first);
    await tester.pump(const Duration(milliseconds: 200));
  }
  await pumpUntil(tester, login);
}
