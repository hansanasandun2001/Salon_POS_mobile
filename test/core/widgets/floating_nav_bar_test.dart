import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/widgets/floating_nav_bar.dart';

void main() {
  const items = [
    FloatingNavItem(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      label: 'Dashboard',
    ),
    FloatingNavItem(
      icon: Icons.event_outlined,
      selectedIcon: Icons.event,
      label: 'Appointments',
    ),
  ];

  testWidgets('shows label only on the selected tab and reports taps', (
    tester,
  ) async {
    var tapped = -1;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: FloatingNavBar(
            items: items,
            selectedIndex: 0,
            onSelected: (i) => tapped = i,
          ),
        ),
      ),
    );
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Appointments'), findsNothing);
    await tester.tap(find.byIcon(Icons.event_outlined));
    expect(tapped, 1);
  });

  testWidgets('no tab selected shows no label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: FloatingNavBar(
            items: items,
            selectedIndex: null,
            onSelected: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('Dashboard'), findsNothing);
  });
}
