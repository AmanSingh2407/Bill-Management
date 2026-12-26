class AmountInWords {
  AmountInWords._();

  static const List<String> _ones = [
    '',
    'One',
    'Two',
    'Three',
    'Four',
    'Five',
    'Six',
    'Seven',
    'Eight',
    'Nine',
    'Ten',
    'Eleven',
    'Twelve',
    'Thirteen',
    'Fourteen',
    'Fifteen',
    'Sixteen',
    'Seventeen',
    'Eighteen',
    'Nineteen',
  ];

  static const List<String> _tens = [
    '',
    '',
    'Twenty',
    'Thirty',
    'Forty',
    'Fifty',
    'Sixty',
    'Seventy',
    'Eighty',
    'Ninety',
  ];

  static String _twoDigits(int n) {
    if (n == 0) return '';
    if (n < 20) return _ones[n];
    final t = n ~/ 10;
    final o = n % 10;
    return o == 0 ? _tens[t] : '${_tens[t]} ${_ones[o]}';
  }

  static String _threeDigits(int n) {
    if (n == 0) return '';
    final h = n ~/ 100;
    final rest = n % 100;
    final parts = <String>[];
    if (h > 0) parts.add('${_ones[h]} Hundred');
    if (rest > 0) parts.add(_twoDigits(rest));
    return parts.join(' ');
  }

  static String integerToIndianWords(int num) {
    if (num == 0) return 'Zero';
    final parts = <String>[];
    var n = num;

    final crore = n ~/ 10000000;
    n %= 10000000;
    if (crore > 0) parts.add('${integerToIndianWords(crore)} Crore');

    final lakh = n ~/ 100000;
    n %= 100000;
    if (lakh > 0) parts.add('${_twoDigits(lakh)} Lakh');

    final thousand = n ~/ 1000;
    n %= 1000;
    if (thousand > 0) parts.add('${_twoDigits(thousand)} Thousand');

    if (n > 0) parts.add(_threeDigits(n));
    return parts.join(' ').trim();
  }

  static String convertInr(int paise) {
    final isNeg = paise < 0;
    final abs = paise.abs();
    final rupees = abs ~/ 100;
    final remPaise = abs % 100;
    final prefix = isNeg ? 'Minus ' : '';
    final rupeeWords = integerToIndianWords(rupees);

    if (remPaise == 0) {
      return '${prefix}Rupees $rupeeWords Only.';
    }
    final paiseWords = _twoDigits(remPaise);
    if (rupees == 0) {
      return '$prefix$paiseWords Paise Only.';
    }
    return '${prefix}Rupees $rupeeWords and $paiseWords Paise Only.';
  }
}
