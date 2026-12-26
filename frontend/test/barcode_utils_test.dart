import 'package:flutter_test/flutter_test.dart';
import 'package:smart_billing/features/barcode/domain/barcode_utils.dart';

void main() {
  group('BarcodeUtils', () {
    test('computes and validates EAN-13 GS1 check digits accurately', () {
      const base12 = '890123456789';
      final digit = BarcodeUtils.computeEan13CheckDigit(base12);
      final validEan = '$base12$digit';
      expect(BarcodeUtils.isValidEan13(validEan), isTrue);
      expect(BarcodeUtils.detectFormat(validEan), 'EAN13');

      final badDigit = (digit + 1) % 10;
      expect(BarcodeUtils.isValidEan13('$base12$badDigit'), isFalse);
    });

    test('generates internal Code 128 identifiers without invalid EAN claims', () {
      final code = BarcodeUtils.generateInternalCode128(prefix: 'APX');
      expect(code.startsWith('APX-'), isTrue);
      expect(BarcodeUtils.detectFormat(code), 'CODE128');
    });
  });
}
