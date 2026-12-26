import 'dart:math';
import 'package:barcode/barcode.dart';

class BarcodeUtils {
  BarcodeUtils._();

  static final _random = Random.secure();

  static int computeEan13CheckDigit(String first12) {
    if (!RegExp(r'^[0-9]{12}$').hasMatch(first12)) {
      throw ArgumentError('EAN-13 base must be exactly 12 digits');
    }
    var sum = 0;
    for (var i = 0; i < 12; i++) {
      final d = int.parse(first12[i]);
      sum += (i % 2 == 0) ? d : d * 3;
    }
    return (10 - (sum % 10)) % 10;
  }

  static bool isValidEan13(String code) {
    if (!RegExp(r'^[0-9]{13}$').hasMatch(code)) return false;
    final expected = computeEan13CheckDigit(code.substring(0, 12));
    return int.parse(code[12]) == expected;
  }

  static String detectFormat(String code) {
    final trimmed = code.trim();
    if (isValidEan13(trimmed)) return 'EAN13';
    if (RegExp(r'^[0-9]{8}$').hasMatch(trimmed)) return 'EAN8';
    if (RegExp(r'^[0-9]{12}$').hasMatch(trimmed)) return 'UPCA';
    if (trimmed.contains('http') || trimmed.length > 40) return 'QR';
    return 'CODE128';
  }

  /// Generates an internal business-specific Code 128 identifier.
  /// Never fabricates external GS1 retail EAN/UPC codes.
  static String generateInternalCode128({String prefix = 'SB'}) {
    final cleanPrefix = prefix.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    final safePrefix = cleanPrefix.isEmpty ? 'SB' : cleanPrefix.substring(0, min(4, cleanPrefix.length));
    final ts = (DateTime.now().millisecondsSinceEpoch % 1000000).toString().padLeft(6, '0');
    final rand = _random.nextInt(900) + 100;
    return '$safePrefix-$ts$rand';
  }

  static Barcode resolveBarcodeEncoder(String format, String data) {
    switch (format.toUpperCase()) {
      case 'EAN13':
        if (isValidEan13(data)) return Barcode.ean13();
        return Barcode.code128();
      case 'QR':
        return Barcode.qrCode();
      default:
        return Barcode.code128();
    }
  }
}
