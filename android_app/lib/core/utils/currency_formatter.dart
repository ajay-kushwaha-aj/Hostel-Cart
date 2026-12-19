import 'package:intl/intl.dart';

/// Integer-paise currency utilities.
/// Never use floating-point rupees for financial calculations.
abstract final class CurrencyFormatter {
  static final NumberFormat _wholeInr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _decimalInr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  /// Formats integer paise as Indian-grouped INR (e.g. `124000` -> `₹1,240`).
  static String formatPaise(int paise) {
    final isNegative = paise < 0;
    final absPaise = paise.abs();
    final hasRemainder = absPaise % 100 != 0;
    final formatted = hasRemainder
        ? _decimalInr.format(absPaise / 100)
        : _wholeInr.format(absPaise ~/ 100);
    return isNegative ? '-$formatted' : formatted;
  }

  /// Safely computes `unitPricePaise * quantity` using integer arithmetic.
  static int itemSubtotalPaise({
    required int unitPricePaise,
    required int quantity,
  }) {
    if (unitPricePaise < 0 || quantity < 0) {
      throw ArgumentError('unitPricePaise and quantity must be non-negative.');
    }
    return unitPricePaise * quantity;
  }
}
