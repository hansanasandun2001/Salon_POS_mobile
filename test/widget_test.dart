import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/main.dart';

void main() {
  testWidgets('shows Hello', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: HelloApp()));
    expect(find.text('Hello'), findsOneWidget);
  });
}
