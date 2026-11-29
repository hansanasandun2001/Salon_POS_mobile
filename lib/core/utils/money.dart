import 'package:intl/intl.dart';

/// Formats LKR amounts, e.g. `Rs. 24,800.00`.
class Money {
  const Money._();

  static final NumberFormat _fmt = NumberFormat('#,##0.00', 'en');

  static String format(num amount) => 'Rs. ${_fmt.format(amount)}';

  /// Short form for chart axes: 1.2K, 3.5M.
  static String compact(num amount) =>
      NumberFormat.compact(locale: 'en').format(amount);
}
