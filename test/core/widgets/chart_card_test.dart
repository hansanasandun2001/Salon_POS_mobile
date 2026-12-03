import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/widgets/dashboard/chart_card.dart';

const _chipKey = Key('chip');

Future<void> _pump(WidgetTester tester, String title, double scale) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(360, 800),
          textScaler: TextScaler.linear(scale),
        ),
        child: Scaffold(
          body: ChartCard(
            title: title,
            trailing: Container(
              key: _chipKey,
              width: 110,
              height: 32,
              color: Colors.pink,
            ),
            child: const SizedBox(height: 10),
          ),
        ),
      ),
    ),
  );
}

void main() {
  const titles = {
    'short': 'Sales',
    'en': 'Orders Based on Services',
    'si': 'සේවා මත පදනම් වූ ඇණවුම්',
    'ta': 'சேவைகளின் அடிப்படையிலான ஆர்டர்கள்',
  };

  for (final scale in [1.0, 1.3]) {
    for (final e in titles.entries) {
      testWidgets('${e.key} @ $scale: title and chip never overlap', (
        tester,
      ) async {
        await _pump(tester, e.value, scale);
        expect(tester.takeException(), isNull);
        final title = tester.getRect(find.text(e.value));
        final chip = tester.getRect(find.byKey(_chipKey));
        expect(title.overlaps(chip), isFalse);
        // Either beside (chip right of the title) or under it.
        expect(chip.left >= title.right || chip.top >= title.bottom, isTrue);
      });
    }
  }

  testWidgets('a short title keeps the chip on the same row', (tester) async {
    await _pump(tester, 'Sales', 1.0);
    final title = tester.getRect(find.text('Sales'));
    final chip = tester.getRect(find.byKey(_chipKey));
    expect(chip.top, lessThan(title.bottom));
  });

  testWidgets('a long title puts the chip under it', (tester) async {
    const long = 'Orders Based on Services and Products for Every Staff';
    await _pump(tester, long, 1.3);
    final title = tester.getRect(find.text(long));
    final chip = tester.getRect(find.byKey(_chipKey));
    expect(chip.top, greaterThanOrEqualTo(title.bottom));
  });
}
