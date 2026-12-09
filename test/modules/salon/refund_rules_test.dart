import 'package:flutter_test/flutter_test.dart';
import 'package:pos/modules/salon/features/refunds/data/api_refund_repository.dart';
import 'package:pos/modules/salon/features/refunds/domain/refund_models.dart';

void main() {
  final bill = DateTime(2026, 12, 9, 10);
  const cut = RefundLine(name: 'Cut', unitPrice: 1500, sold: 1);
  const gel = RefundLine(
    name: 'Gel',
    unitPrice: 900,
    sold: 3,
    alreadyRefunded: 1,
  );

  RefundRequest req(
    List<RefundLine> lines, {
    RefundReason r = RefundReason.wrongItem,
    String text = '',
  }) => RefundRequest(
    invoiceId: 'i1',
    lines: lines,
    reason: r,
    reasonText: text,
    method: 'cash',
  );

  RefundBlock? check(
    RefundRequest r, {
    DateTime? now,
    num paid = 4200,
    List<Refund> before = const [],
  }) => RefundRules.check(
    billDate: bill,
    now: now ?? bill.add(const Duration(days: 1)),
    paid: paid,
    before: before,
    request: r,
  );

  test('full and partial refunds inside 7 days are OK', () {
    expect(check(req([cut.withQuantity(1), gel.withQuantity(2)])), isNull);
    expect(check(req([gel.withQuantity(1)])), isNull);
  });

  test('quantity cannot pass what is left of a line', () {
    expect(gel.refundable, 2);
    expect(gel.withQuantity(5).quantity, 2);
  });

  test('after 7 days: blocked', () {
    expect(
      check(
        req([cut.withQuantity(1)]),
        now: bill.add(const Duration(days: 7, minutes: 1)),
      ),
      RefundBlock.tooOld,
    );
    expect(
      check(req([cut.withQuantity(1)]), now: bill.add(const Duration(days: 7))),
      isNull,
    );
  });

  test('cannot refund more than paid minus earlier refunds', () {
    const before = [Refund(id: 'r1', amount: 3000)];
    expect(
      check(req([cut.withQuantity(1)]), before: before),
      RefundBlock.tooMuch,
    );
    expect(RefundRules.left(4200, before), 1200);
  });

  test('nothing selected, and "other" needs a text', () {
    expect(check(req([cut])), RefundBlock.nothingSelected);
    expect(
      check(req([cut.withQuantity(1)], r: RefundReason.other)),
      RefundBlock.reasonMissing,
    );
    expect(
      check(req([cut.withQuantity(1)], r: RefundReason.other, text: 'Late')),
      isNull,
    );
    expect(req([cut], text: ' late ').reasonFor('Other'), 'Other: late');
  });

  test('fake repository keeps history per bill', () async {
    final repo = FakeRefundRepository();
    await repo.refund(req([cut.withQuantity(1)]), reason: 'Wrong item');
    final h = await repo.history('i1');
    expect(h.single.amount, 1500);
    expect(await repo.history('other'), isEmpty);
  });
}
