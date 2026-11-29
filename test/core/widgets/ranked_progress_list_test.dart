import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/widgets/dashboard/ranked_progress_list.dart';

void main() {
  test('bar length = value / highest value', () {
    final items = RankedProgressList.fromCounts([
      ('Haircut', 12),
      ('Facial', 6),
      ('Nails', 3),
    ]);
    expect(items.map((i) => i.fraction), [1.0, 0.5, 0.25]);
  });

  test('all zero gives empty bars, not full', () {
    final items = RankedProgressList.fromCounts([('A', 0), ('B', 0)]);
    expect(items.every((i) => i.fraction == 0), isTrue);
  });
}
