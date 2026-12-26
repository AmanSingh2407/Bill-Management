import 'package:flutter_test/flutter_test.dart';
import 'package:smart_billing/core/utils/money_utils.dart';

void main() {
  group('MoneyUtils', () {
    test('formats paise into Indian Rupee format without float arithmetic', () {
      expect(MoneyUtils.formatPaise(0), '₹0.00');
      expect(MoneyUtils.formatPaise(2360000), '₹23,600.00');
      expect(MoneyUtils.formatPaise(123456789), '₹12,34,567.89');
      expect(MoneyUtils.formatPaise(-505), '-₹5.05');
    });

    test('parses decimal rupee strings to exact integer paise', () {
      expect(MoneyUtils.parseRupeesToPaise('20,000.00'), 2000000);
      expect(MoneyUtils.parseRupeesToPaise('19.99'), 1999);
      expect(MoneyUtils.parseRupeesToPaise('500'), 50000);
      expect(MoneyUtils.parseRupeesToPaise('-12.5'), -1250);
    });

    test('validates Indian GSTIN format and checksum', () {
      expect(MoneyUtils.isValidGstin('27AAPFU0939F1ZV'), isTrue);
      expect(MoneyUtils.isValidGstin('27AAPFU0939F1ZA'), isFalse);
      expect(MoneyUtils.isValidGstin('99AAPFU0939F1ZV'), isFalse);
    });
  });
}
