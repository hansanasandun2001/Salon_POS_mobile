import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/widgets/slow_server_hint.dart';

Widget _wrap(bool waiting) => MaterialApp(
  home: Scaffold(
    body: SlowServerHint(waiting: waiting, message: 'Server is slow'),
  ),
);

void main() {
  testWidgets('shows the hint only after 8 s of waiting', (tester) async {
    await tester.pumpWidget(_wrap(true));
    await tester.pump(const Duration(seconds: 7));
    expect(find.text('Server is slow'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Server is slow'), findsOneWidget);

    // Done -> hidden at once.
    await tester.pumpWidget(_wrap(false));
    expect(find.text('Server is slow'), findsNothing);
  });
}
