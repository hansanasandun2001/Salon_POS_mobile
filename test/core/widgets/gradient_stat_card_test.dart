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
        ),
      ),
    );
    expect(find.text('+18%'), findsOneWidget);
    expect(find.text('vs yesterday'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_upward_rounded), findsOneWidget);
    // 1.1.2: no trend ring, no "Total Count" pill.
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.trending_up_rounded), findsNothing);
    expect(find.textContaining('Total Count'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('negative change shows a down arrow', (tester) async {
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
  });

  testWidgets('no change -> pill hidden but its space is kept', (tester) async {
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

  testWidgets('cards have the same height with long si/ta text, big numbers, '
      'no change yet, 360 dp and font scale 1.3', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const cards = [
      GradientStatCard(
        key: Key('a'),
        gradient: [Colors.blue, Colors.indigo],
        icon: Icons.payments_outlined,
        label: 'வருவாய்',
        value: 'Rs. 1,250,000.00',
        changeText: '-50%',
        changeUp: false,
        changeSubtitle: 'පසුගිය මාසයට සාපේක්ෂව',
      ),
      GradientStatCard(
        key: Key('b'),
        gradient: [Colors.orange, Colors.deepOrange],
        icon: Icons.event_available_outlined,
        label: 'முன்பதிவுகள்',
        value: '1',
      ),
      GradientStatCard(
        key: Key('c'),
        gradient: [Colors.green, Colors.teal],
        icon: Icons.people_outline_rounded,
        label: 'Customers',
        value: '0',
        changeText: 'New',
        changeSubtitle: 'vs yesterday',
      ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(1.3),
          ),
          child: Scaffold(
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final c in cards) Expanded(child: c)],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final h = tester.getSize(find.byKey(const Key('a'))).height;
    expect(tester.getSize(find.byKey(const Key('b'))).height, h);
    expect(tester.getSize(find.byKey(const Key('c'))).height, h);
  });
}
