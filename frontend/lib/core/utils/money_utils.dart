class MoneyUtils {
  MoneyUtils._();

  static final RegExp _gstinRegex = RegExp(
    r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$',
  );
  static const String _gstinChars = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';

  /// Converts integer paise to formatted INR string without floating point math.
  static String formatPaise(int paise, {String symbol = '₹'}) {
    final isNegative = paise < 0;
    final absPaise = paise.abs();
    final rupees = absPaise ~/ 100;
    final remPaise = absPaise % 100;
    final rupeeStr = _formatIndianDigits(rupees.toString());
    final paiseStr = remPaise.toString().padLeft(2, '0');
    return '${isNegative ? '-' : ''}$symbol$rupeeStr.$paiseStr';
  }

  /// Parses decimal rupee string like "1234.50" directly into integer paise.
  static int parseRupeesToPaise(String input) {
    final cleaned = input.trim().replaceAll(',', '');
    if (cleaned.isEmpty) return 0;
    final negative = cleaned.startsWith('-');
    final unsigned = negative ? cleaned.substring(1) : cleaned;
    final parts = unsigned.split('.');
    final whole = int.tryParse(parts[0].isEmpty ? '0' : parts[0]) ?? 0;
    var frac = 0;
    if (parts.length > 1) {
      final padded = '${parts[1]}00'.substring(0, 2);
      frac = int.tryParse(padded) ?? 0;
    }
    final paise = whole * 100 + frac;
    return negative ? -paise : paise;
  }

  static String _formatIndianDigits(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    final rest = digits.substring(0, digits.length - 3);
    final buffer = StringBuffer();
    for (var i = 0; i < rest.length; i++) {
      final posFromRight = rest.length - i;
      buffer.write(rest[i]);
      if (posFromRight > 1 && posFromRight % 2 == 1) {
        buffer.write(',');
      }
    }
    return '${buffer.toString()},$lastThree';
  }

  static bool isValidGstin(String gstin) {
    final normalized = gstin.trim().toUpperCase();
    if (!_gstinRegex.hasMatch(normalized)) return false;
    final stateCode = int.tryParse(normalized.substring(0, 2)) ?? 0;
    if (stateCode < 1 || stateCode > 38) return false;

    var factor = 1;
    var sum = 0;
    for (var i = 0; i < 14; i++) {
      final codePoint = _gstinChars.indexOf(normalized[i]);
      if (codePoint == -1) return false;
      final digit = factor * codePoint;
      sum += (digit ~/ 36) + (digit % 36);
      factor = factor == 2 ? 1 : 2;
    }
    final expected = _gstinChars[(36 - (sum % 36)) % 36];
    return expected == normalized[14];
  }
}
