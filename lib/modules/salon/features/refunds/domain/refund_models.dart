import 'package:pos/core/data/json_read.dart';

/// Why money goes back (reason is required; "other" needs a text).
enum RefundReason { wrongItem, unhappy, notDone, other }

/// One bill line and how many of it are refunded now.
class RefundLine {
  const RefundLine({
    required this.name,
    required this.unitPrice,
    required this.sold,
    this.alreadyRefunded = 0,
    this.quantity = 0,
  });

  final String name;
  final num unitPrice;
  final int sold;
  final int alreadyRefunded;
  final int quantity;

  int get refundable => sold - alreadyRefunded < 0 ? 0 : sold - alreadyRefunded;
  num get amount => unitPrice * quantity;

  RefundLine withQuantity(int q) => RefundLine(
    name: name,
    unitPrice: unitPrice,
    sold: sold,
    alreadyRefunded: alreadyRefunded,
    quantity: q.clamp(0, refundable),
  );
}

/// A refund already made (bill history / refund receipt).
class Refund {
  const Refund({
    required this.id,
    required this.amount,
    this.reason = '',
    this.method = '',
    this.createdAt = '',
    this.by = '',
  });

  final String id;
  final num amount;
  final String reason;
  final String method;
  final String createdAt;
  final String by;

  factory Refund.fromJson(Map<String, dynamic> j) => Refund(
    id: J.str(j, ['id', 'refund_id']),
    amount: J.number(j, ['amount', 'refund_amount']),
    reason: J.str(j, ['reason']),
    method: J.str(j, ['method', 'payment_method', 'refund_method']),
    createdAt: J.str(j, ['created_at', 'createdAt', 'date']),
    by: J.str(j, ['processed_by', 'created_by_name', 'by']),
  );
}

/// What the owner / staff asks for.
class RefundRequest {
  const RefundRequest({
    required this.invoiceId,
    required this.lines,
    required this.reason,
    this.reasonText = '',
    required this.method,
  });

  final String invoiceId;
  final List<RefundLine> lines;
  final RefundReason reason;
  final String reasonText;
  final String method;

  num get amount => lines.fold<num>(0, (a, l) => a + l.amount);

  /// "Wrong item", "Customer unhappy: ...", sent as the backend `reason`.
  String reasonFor(String label) =>
      reasonText.trim().isEmpty ? label : '$label: ${reasonText.trim()}';
}

/// Why the refund cannot be done (null = OK). Pure, unit tested.
enum RefundBlock { tooOld, nothingSelected, tooMuch, reasonMissing }

class RefundRules {
  const RefundRules._();

  /// Refunds are allowed for this many days after the bill (owner rule).
  static const days = 7;

  static bool withinWindow(DateTime billDate, DateTime now) =>
      !now.isAfter(billDate.add(const Duration(days: days)));

  /// Money that can still go back: paid minus earlier refunds.
  static num left(num paid, List<Refund> before) {
    final done = before.fold<num>(0, (a, r) => a + r.amount);
    return paid - done < 0 ? 0 : paid - done;
  }

  static RefundBlock? check({
    required DateTime billDate,
    required DateTime now,
    required num paid,
    required List<Refund> before,
    required RefundRequest request,
  }) {
    if (!withinWindow(billDate, now)) return RefundBlock.tooOld;
    if (request.amount <= 0) return RefundBlock.nothingSelected;
    if (request.amount > left(paid, before)) return RefundBlock.tooMuch;
    if (request.reason == RefundReason.other &&
        request.reasonText.trim().isEmpty) {
      return RefundBlock.reasonMissing;
    }
    return null;
  }
}
