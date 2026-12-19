import 'package:flutter_test/flutter_test.dart';
import 'package:hostelcart/core/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats whole rupees with Indian grouping', () {
      expect(CurrencyFormatter.formatPaise(0), '₹0');
      expect(CurrencyFormatter.formatPaise(19900), '₹199');
      expect(CurrencyFormatter.formatPaise(124000), '₹1,240');
      expect(CurrencyFormatter.formatPaise(12345600), '₹1,23,456');
    });

    test('formats paise remainders with two decimals', () {
      expect(CurrencyFormatter.formatPaise(124050), '₹1,240.50');
      expect(CurrencyFormatter.formatPaise(-500), '-₹5');
      expect(CurrencyFormatter.formatPaise(-525), '-₹5.25');
    });

    test('computes item subtotal using integer paise math', () {
      expect(
        CurrencyFormatter.itemSubtotalPaise(unitPricePaise: 6500, quantity: 3),
        19500,
      );
      expect(
        () => CurrencyFormatter.itemSubtotalPaise(
          unitPricePaise: -100,
          quantity: 1,
        ),
        throwsArgumentError,
      );
    });
  });
}
