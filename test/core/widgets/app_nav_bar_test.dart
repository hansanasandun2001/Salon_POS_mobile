import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/widgets/app_nav_bar.dart';

void main() {
  const items = [
    AppNavItem(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      label: 'Dashboard',
    ),
    AppNavItem(
      icon: Icons.event_outlined,
      selectedIcon: Icons.event,
      label: 'Appointments',
    ),
  ];

  testWidgets('shows every label and reports taps', (
    tester,
  ) async {
    var tapped = -1;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppNavBar(
            items: items,
            selectedIndex: 0,
            onSelected: (i) => tapped = i,
          ),
        ),
      ),
    );
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Appointments'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.event_outlined));
    expect(tapped, 1);
  });

  testWidgets('no tab selected still shows labels, none selected', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppNavBar(
            items: items,
            selectedIndex: null,
            onSelected: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.byIcon(Icons.home), findsNothing);
  });
}
