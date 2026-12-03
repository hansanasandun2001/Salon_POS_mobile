import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/widgets/dashboard/gradient_stat_card.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: SizedBox(width: 180, child: child)),
);

void main() {
  testWidgets('shows the signed change pill, subtitle and an up arrow', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const GradientStatCard(
          gradient: [Colors.blue, Colors.indigo],
          icon: Icons.payments_outlined,
          label: 'Revenues',
          value: 'Rs. 9,180.50',
          changeText: '+18%',
          changeSubtitle: 'vs yesterday',
          ringPercent: 18,
          ringIcon: Icons.trending_up_rounded,
        ),
      ),
    );
    expect(find.text('+18%'), findsOneWidget);
    expect(find.text('vs yesterday'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_upward_rounded), findsOneWidget);
    expect(find.byIcon(Icons.trending_up_rounded), findsOneWidget);
    final ring = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(ring.value, closeTo(0.18, 0.001));
    expect(tester.takeException(), isNull);
  });

  testWidgets('negative change shows a down arrow; no ring without percent', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const GradientStatCard(
          gradient: [Colors.red, Colors.pink],
          icon: Icons.shopping_bag_outlined,
          label: 'Sold Products',
          value: '6',
          changeText: '-5%',
          changeUp: false,
          changeSubtitle: 'vs last month',
        ),
      ),
    );
    expect(find.text('-5%'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_downward_rounded), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('no change -> no pill', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const GradientStatCard(
          gradient: [Colors.green, Colors.teal],
          icon: Icons.people_outline_rounded,
          label: 'Customers',
          value: '3',
        ),
      ),
    );
    expect(find.byIcon(Icons.arrow_upward_rounded), findsNothing);
    expect(find.byIcon(Icons.arrow_downward_rounded), findsNothing);
  });
}
