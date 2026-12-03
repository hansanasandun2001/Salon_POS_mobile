import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/widgets/app_nav_bar.dart';
import 'package:pos/l10n/app_localizations.dart';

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

  testWidgets('shows every label and reports taps', (tester) async {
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

  for (final code in ['en', 'si', 'ta']) {
    testWidgets('$code @ 360 dp, font 1.3: 5 labels fit and never touch', (
      tester,
    ) async {
      final t = lookupAppLocalizations(Locale(code));
      final labels = [
        t.navDashboardShort,
        t.navAppointmentsShort,
        t.navPosShort,
        t.navProductsShort,
        t.navMoreShort,
      ];
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 640),
              textScaler: TextScaler.linear(1.3),
            ),
            child: Scaffold(
              bottomNavigationBar: AppNavBar(
                items: [
                  for (final l in labels)
                    AppNavItem(
                      icon: Icons.circle_outlined,
                      selectedIcon: Icons.circle,
                      label: l,
                    ),
                ],
                selectedIndex: 0,
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      // The real painted size of each label (after FittedBox shrinking).
      final rects = [
        for (final l in labels)
          () {
            final box = tester.renderObject<RenderBox>(find.text(l));
            final tl = box.localToGlobal(Offset.zero);
            final br = box.localToGlobal(box.size.bottomRight(Offset.zero));
            return Rect.fromPoints(tl, br);
          }(),
      ];
      for (var i = 0; i < rects.length - 1; i++) {
        expect(rects[i].right, lessThan(rects[i + 1].left), reason: labels[i]);
        expect(rects[i].overlaps(rects[i + 1]), isFalse);
      }
      for (final r in rects) {
        expect(r.left, greaterThanOrEqualTo(0));
        expect(r.right, lessThanOrEqualTo(360));
      }
    });
  }

  testWidgets('no tab selected still shows labels, none selected', (
    tester,
  ) async {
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
