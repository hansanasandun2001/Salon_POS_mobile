import 'package:pos/core/data/json_read.dart';

/// Payment methods the ledger accepts (docs/WEB_REFERENCE.md §4).
const ledgerPaymentMethods = ['cash', 'card', 'bank'];

class IncomeRecord {
  const IncomeRecord({
    required this.id,
    this.saleId = '',
    this.customerName = '',
    this.type = 'service',
    this.amount = 0,
    this.paymentMethod = '',
    this.date = '',
    this.description = '',
  });

  final String id;
  final String saleId;
  final String customerName;
  final String type;
  final num amount;
  final String paymentMethod;
  final String date;
  final String description;

  factory IncomeRecord.fromJson(Map<String, dynamic> j) => IncomeRecord(
    id: J.str(j, ['id']),
    saleId: J.str(j, ['saleId', 'sale_id']),
    customerName: J.str(j, ['customerName', 'customer_name']),
    type: J.str(j, ['incomeType', 'income_type'], 'service'),
    amount: J.number(j, ['amount']),
    paymentMethod: J.str(j, ['paymentMethod', 'payment_method']),
    date: J.date(j, ['date']),
    description: J.str(j, ['description']),
  );
}

class ExpenseRecord {
  const ExpenseRecord({
    required this.id,
    this.title = '',
    this.category = '',
    this.amount = 0,
    this.paymentMethod = 'cash',
    this.date = '',
    this.description = '',
  });

  final String id;
  final String title;
  final String category;
  final num amount;
  final String paymentMethod;
  final String date;
  final String description;

  factory ExpenseRecord.fromJson(Map<String, dynamic> j) => ExpenseRecord(
    id: J.str(j, ['id']),
    title: J.str(j, ['title']),
    category: J.str(j, ['category']),
    amount: J.number(j, ['amount']),
    paymentMethod: J.str(j, ['paymentMethod', 'payment_method'], 'cash'),
    date: J.date(j, ['date']),
    description: J.str(j, ['description']),
  );
}

class ExpenseInput {
  const ExpenseInput({
    required this.title,
    required this.category,
    required this.amount,
    required this.paymentMethod,
    required this.date,
    this.description = '',
  });

  final String title;
  final String category;
  final num amount;
  final String paymentMethod;

  /// `YYYY-MM-DD`.
  final String date;
  final String description;

  Map<String, dynamic> toJson() => {
    'title': title,
    'category': category,
    'amount': amount,
    'paymentMethod': paymentMethod,
    'date': date,
    'description': description.isEmpty ? null : description,
  };
}

class TransactionRecord {
  const TransactionRecord({
    required this.id,
    this.reference = '',
    this.customerName = '',
    this.type = 'payment',
    this.paymentMethod = '',
    this.amount = 0,
    this.date = '',
    this.status = 'successful',
  });

  final String id;
  final String reference;
  final String customerName;
  final String type;
  final String paymentMethod;
  final num amount;
  final String date;
  final String status;

  bool get isRefund => type == 'refund';
  bool get ok => status == 'successful';

  factory TransactionRecord.fromJson(Map<String, dynamic> j) =>
      TransactionRecord(
        id: J.str(j, ['id']),
        reference: J.str(j, ['transactionId', 'transaction_id']),
        customerName: J.str(j, ['customerName', 'customer_name']),
        type: J.str(j, ['type'], 'payment'),
        paymentMethod: J.str(j, ['paymentMethod', 'payment_method']),
        amount: J.number(j, ['amount']),
        date: J.date(j, ['date']),
        status: J.str(j, ['status'], 'successful'),
      );
}

/// Numbers for the small stat boxes on top of each ledger screen.
class LedgerStats {
  const LedgerStats(this.values);
  final Map<String, num> values;

  num of(String key) => values[key] ?? 0;

  factory LedgerStats.fromJson(Map<String, dynamic> j, List<String> keys) =>
      LedgerStats({
        for (final k in keys) k: J.number(j, [k]),
      });
}
