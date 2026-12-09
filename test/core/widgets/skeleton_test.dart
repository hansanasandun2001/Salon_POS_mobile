import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/core/widgets/skeleton.dart';

Widget _app(Widget child, {bool still = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(size: const Size(360, 800), disableAnimations: still),
    child: Scaffold(body: child),
  ),
);

double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.descendant(
        of: find.byType(SkeletonPulse),
        matching: find.byType(FadeTransition),
      ),
    )
    .opacity
    .value;

void main() {
  testWidgets('list skeleton = row-shaped cards that pulse', (tester) async {
    await tester.pumpWidget(_app(const LoadingView(itemCount: 3)));
    expect(find.byType(SkeletonRow), findsNWidgets(3));
    final a = _opacity(tester);
    await tester.pump(const Duration(milliseconds: 450));
    expect(_opacity(tester), isNot(a));
  });

  testWidgets('"Remove animations": skeleton stays still', (tester) async {
    await tester.pumpWidget(_app(const LoadingView(), still: true));
    final a = _opacity(tester);
    await tester.pump(const Duration(milliseconds: 450));
    expect(_opacity(tester), a);
    expect(a, 1);
  });

  testWidgets('grid skeleton: 2 columns, no overflow at 360 dp', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const SkeletonGrid(count: 3)));
    expect(find.byType(SkeletonBox), findsNWidgets(3));
    // Like the real grid: the lonely last card is full width.
    final boxes = tester.widgetList<SkeletonBox>(find.byType(SkeletonBox));
    expect(boxes.last.width, greaterThan(boxes.first.width! * 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('motionDuration is zero with "Remove animations"', (
    tester,
  ) async {
    late Duration d;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (c) {
            d = motionDuration(c);
            return const SizedBox();
          },
        ),
        still: true,
      ),
    );
    expect(d, Duration.zero);
  });
}
