import 'product_models.dart';

class VoiceProductDraft {
  const VoiceProductDraft({
    this.name,
    this.itemType,
    this.sellingPrice,
    this.purchasePrice,
    this.mrp,
    this.gstRateBps,
    this.isTaxInclusive,
    this.stockQty,
    this.minStockAlert,
    this.sku,
    this.hsnSac,
    this.unitId,
    this.unitCode,
    this.categoryId,
    this.categoryName,
    required this.rawTranscript,
    this.matchedSummary = const [],
  });

  final String? name;
  final String? itemType;
  final double? sellingPrice;
  final double? purchasePrice;
  final double? mrp;
  final int? gstRateBps;
  final bool? isTaxInclusive;
  final double? stockQty;
  final double? minStockAlert;
  final String? sku;
  final String? hsnSac;
  final String? unitId;
  final String? unitCode;
  final String? categoryId;
  final String? categoryName;
  final String rawTranscript;
  final List<String> matchedSummary;
}

class VoiceProductParser {
  VoiceProductParser._();

  static const Set<int> _validGstSlabs = {0, 5, 12, 18, 28};

  static const Map<String, List<String>> _unitAliases = {
    'KG': ['kg', 'kgs', 'kilogram', 'kilograms', 'kilo'],
    'GM': ['gm', 'gms', 'gram', 'grams'],
    'LTR': ['ltr', 'ltrs', 'litre', 'litres', 'liter', 'liters'],
    'ML': ['ml', 'millilitre', 'millilitres', 'milliliter', 'milliliters'],
    'PCS': ['pcs', 'pc', 'piece', 'pieces'],
    'BOX': ['box', 'boxes'],
    'PACKET': ['packet', 'packets', 'pkt', 'pkts', 'pack', 'packs'],
    'DOZEN': ['dozen', 'doz'],
    'SET': ['set', 'sets'],
    'MTR': ['mtr', 'mtrs', 'meter', 'meters', 'metre', 'metres'],
    'HOUR': ['hour', 'hours', 'hr', 'hrs'],
    'DAY': ['day', 'days'],
  };

  static VoiceProductDraft parse(
    String transcript, {
    List<CategoryModel> categories = const [],
    List<UnitModel> units = const [],
  }) {
    final normalized = _normalizeSpokenNumbers(transcript.trim());
    var remainder = ' $normalized ';
    final summary = <String>[];

    double? purchasePrice;
    double? sellingPrice;
    double? mrp;
    int? gstRateBps;
    bool? isTaxInclusive;
    double? stockQty;
    double? minStockAlert;
    String? sku;
    String? hsnSac;
    String? itemType;
    UnitModel? matchedUnit;
    CategoryModel? matchedCategory;

    // 1. Tax inclusive / exclusive
    final incRe = RegExp(
      r'\b(?:tax\s*inclusive|inclusive\s*(?:of\s*)?(?:gst|tax)|gst\s*included)\b',
      caseSensitive: false,
    );
    if (incRe.hasMatch(remainder)) {
      isTaxInclusive = true;
      remainder = remainder.replaceAll(incRe, ' ');
      summary.add('Tax Inclusive');
    } else {
      final excRe = RegExp(
        r'\b(?:tax\s*exclusive|exclusive\s*(?:of\s*)?(?:gst|tax)|plus\s*gst)\b',
        caseSensitive: false,
      );
      if (excRe.hasMatch(remainder)) {
        isTaxInclusive = false;
        remainder = remainder.replaceAll(excRe, ' ');
      }
    }

    // 2. HSN / SAC
    final hsnRe = RegExp(
      r'\b(?:hsn|sac)(?:\s*code)?(?:\s*(?:is|number|no\.?|:))?\s*([a-z0-9]{4,8})\b',
      caseSensitive: false,
    );
    final hsnMatch = hsnRe.firstMatch(remainder);
    if (hsnMatch != null) {
      hsnSac = hsnMatch.group(1)!.toUpperCase();
      remainder = remainder.replaceRange(hsnMatch.start, hsnMatch.end, ' ');
      summary.add('HSN/SAC: $hsnSac');
    }

    // 3. SKU
    final skuRe = RegExp(
      r'\bsku(?:\s*code)?(?:\s*(?:is|number|no\.?|:))?\s*([a-z0-9][a-z0-9\-_]{1,19})\b',
      caseSensitive: false,
    );
    final skuMatch = skuRe.firstMatch(remainder);
    if (skuMatch != null) {
      sku = skuMatch.group(1)!.toUpperCase();
      remainder = remainder.replaceRange(skuMatch.start, skuMatch.end, ' ');
      summary.add('SKU: $sku');
    }

    // 4. Explicit GST rate
    final gstBeforeRe = RegExp(
      r'\b(\d{1,2})\s*(?:%|percent|per\s*cent)?\s*(?:gst|tax)\b',
      caseSensitive: false,
    );
    final gstAfterRe = RegExp(
      r'\b(?:gst|tax)(?:\s*(?:rate|slab))?(?:\s*(?:is|at|of|:))?\s*(\d{1,2})\s*(?:%|percent|per\s*cent)?\b',
      caseSensitive: false,
    );
    final gstNilRe = RegExp(
      r'\b(?:nil|exempt|zero)\s*(?:gst|tax)\b|\b(?:gst|tax)\s*(?:nil|exempt|zero)\b',
      caseSensitive: false,
    );
    final gstM1 = gstBeforeRe.firstMatch(remainder);
    final gstM2 = gstM1 == null ? gstAfterRe.firstMatch(remainder) : null;
    if (gstM1 != null) {
      final slab = int.tryParse(gstM1.group(1)!);
      if (slab != null && _validGstSlabs.contains(slab)) {
        gstRateBps = slab * 100;
        remainder = remainder.replaceRange(gstM1.start, gstM1.end, ' ');
        summary.add('GST: $slab%');
      }
    } else if (gstM2 != null) {
      final slab = int.tryParse(gstM2.group(1)!);
      if (slab != null && _validGstSlabs.contains(slab)) {
        gstRateBps = slab * 100;
        remainder = remainder.replaceRange(gstM2.start, gstM2.end, ' ');
        summary.add('GST: $slab%');
      }
    } else if (gstNilRe.hasMatch(remainder)) {
      gstRateBps = 0;
      remainder = remainder.replaceAll(gstNilRe, ' ');
      summary.add('GST: 0%');
    }

    // 5. Min Stock Alert (must run before general stock)
    final minStockRe = RegExp(
      r'\b(?:min(?:imum)?\s*(?:stock|alert)|alert\s*(?:at|on)?)\s*(?:is|of|:)?\s*(\d+(?:\.\d{1,2})?)\b',
      caseSensitive: false,
    );
    final minStockMatch = minStockRe.firstMatch(remainder);
    if (minStockMatch != null) {
      minStockAlert = double.tryParse(minStockMatch.group(1)!);
      remainder = remainder.replaceRange(minStockMatch.start, minStockMatch.end, ' ');
      if (minStockAlert != null) {
        summary.add('Min Stock: ${_formatQty(minStockAlert)}');
      }
    }

    // 6. Opening stock / quantity
    final stockRe = RegExp(
      r'\b(?:opening\s*stock|stock|quantity|qty)\s*(?:is|of|:)?\s*(\d+(?:\.\d{1,2})?)\s*(?:pcs|pieces|units|boxes|packets|kg|kgs|ltr|gm)?\b',
      caseSensitive: false,
    );
    final stockSuffixRe = RegExp(
      r'\b(\d+(?:\.\d{1,2})?)\s*(?:pcs|pieces|units|boxes|packets)?\s*in\s*stock\b',
      caseSensitive: false,
    );
    final stockMatch = stockRe.firstMatch(remainder) ?? stockSuffixRe.firstMatch(remainder);
    if (stockMatch != null) {
      stockQty = double.tryParse(stockMatch.group(1)!);
      remainder = remainder.replaceRange(stockMatch.start, stockMatch.end, ' ');
      if (stockQty != null) {
        summary.add('Stock: ${_formatQty(stockQty)}');
      }
    }

    // 7. Purchase price
    final purchaseRe = RegExp(
      r'\b(?:purchase\s*price|buying\s*price|cost\s*price|cost|bought\s*(?:at|for))\s*(?:is|of|:)?\s*(?:rs\.?|rupees|rupay|inr|₹)?\s*(\d+(?:\.\d{1,2})?)\s*(?:rupees|rs\.?|rupay|inr|₹)?\b',
      caseSensitive: false,
    );
    final purchaseMatch = purchaseRe.firstMatch(remainder);
    if (purchaseMatch != null) {
      purchasePrice = double.tryParse(purchaseMatch.group(1)!);
      remainder = remainder.replaceRange(purchaseMatch.start, purchaseMatch.end, ' ');
      if (purchasePrice != null) {
        summary.add('Purchase: ₹${_formatMoney(purchasePrice)}');
      }
    }

    // 8. MRP
    final mrpRe = RegExp(
      r'\b(?:m\.?r\.?p\.?|maximum\s*retail\s*price)\s*(?:is|of|:)?\s*(?:rs\.?|rupees|rupay|inr|₹)?\s*(\d+(?:\.\d{1,2})?)\s*(?:rupees|rs\.?|rupay|inr|₹)?\b',
      caseSensitive: false,
    );
    final mrpMatch = mrpRe.firstMatch(remainder);
    if (mrpMatch != null) {
      mrp = double.tryParse(mrpMatch.group(1)!);
      remainder = remainder.replaceRange(mrpMatch.start, mrpMatch.end, ' ');
      if (mrp != null) {
        summary.add('MRP: ₹${_formatMoney(mrp)}');
      }
    }

    // 9. Selling price
    final sellingLabeledRe = RegExp(
      r'\b(?:selling\s*price|sale\s*price|price|rate|selling\s*at|for)\s*(?:is|of|:)?\s*(?:rs\.?|rupees|rupay|inr|₹)?\s*(\d+(?:\.\d{1,2})?)\s*(?:rupees|rs\.?|rupay|inr|₹)?\b',
      caseSensitive: false,
    );
    final sellingCurrencyRe = RegExp(
      r'(?:(?:\brs\.?|₹|\binr)\s*(\d+(?:\.\d{1,2})?))|(?:\b(\d+(?:\.\d{1,2})?)\s*(?:rupees|rupay|rs\.?|inr)\b)',
      caseSensitive: false,
    );
    final sMatch = sellingLabeledRe.firstMatch(remainder);
    if (sMatch != null) {
      sellingPrice = double.tryParse(sMatch.group(1)!);
      remainder = remainder.replaceRange(sMatch.start, sMatch.end, ' ');
    } else {
      final cMatch = sellingCurrencyRe.firstMatch(remainder);
      if (cMatch != null) {
        sellingPrice = double.tryParse(cMatch.group(1) ?? cMatch.group(2) ?? '');
        remainder = remainder.replaceRange(cMatch.start, cMatch.end, ' ');
      }
    }
    if (sellingPrice != null) {
      summary.insert(0, 'Price: ₹${_formatMoney(sellingPrice)}');
    }

    // 10. Category matching
    final catExplicitRe = RegExp(
      r'\bcategory\s*(?:is|:)?\s*([a-z0-9 &\-]+?)(?=\s+(?:price|gst|tax|stock|unit|mrp|hsn|sac|sku)\b|$)',
      caseSensitive: false,
    );
    final catExpMatch = catExplicitRe.firstMatch(remainder);
    if (catExpMatch != null) {
      final spokenCat = catExpMatch.group(1)!.trim().toLowerCase();
      for (final c in categories) {
        final cn = c.name.toLowerCase();
        if (cn == spokenCat || cn.contains(spokenCat) || spokenCat.contains(cn)) {
          matchedCategory = c;
          break;
        }
      }
      remainder = remainder.replaceRange(catExpMatch.start, catExpMatch.end, ' ');
    }
    if (matchedCategory == null) {
      final lowerText = normalized.toLowerCase();
      for (final c in categories) {
        final cn = c.name.toLowerCase();
        if (cn.length >= 3 && RegExp('\\b${RegExp.escape(cn)}\\b').hasMatch(lowerText)) {
          matchedCategory = c;
          break;
        }
      }
    }
    if (matchedCategory != null) {
      summary.add('Category: ${matchedCategory.name}');
    }

    // 11. Unit matching (note: we keep pack-size descriptors like "1 kg" inside the product name)
    final unitExplicitRe = RegExp(r'\bunit\s*(?:is|:)?\s*([a-z]+)\b', caseSensitive: false);
    final unitExpMatch = unitExplicitRe.firstMatch(remainder);
    final unitSearchSpace = unitExpMatch != null ? unitExpMatch.group(1)! : normalized;
    if (unitExpMatch != null) {
      remainder = remainder.replaceRange(unitExpMatch.start, unitExpMatch.end, ' ');
    }
    matchedUnit = _matchUnit(unitSearchSpace, units);
    if (matchedUnit != null) {
      summary.add('Unit: ${matchedUnit.code}');
    }

    // 12. Goods vs Service detection
    if (RegExp(
      r'\b(?:service|services|consulting|consultation|repair|maintenance|installation|subscription)\b',
      caseSensitive: false,
    ).hasMatch(normalized)) {
      itemType = 'SERVICE';
      summary.add('Type: Service');
    }

    // 13. Clean up remaining product / service name
    final commandPrefixesRe = RegExp(
      r'^\s*(?:please\s+)?(?:add|create|list|new|enter)\s+(?:a\s+|an\s+)?(?:product|service|item)?\s*',
      caseSensitive: false,
    );
    var cleanedName = remainder
        .replaceAll(commandPrefixesRe, ' ')
        .replaceAll(RegExp(r'\b(?:rupees|rs\.?|rupay|inr|gst|percent|per\s*cent)\b', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'[|,;]+'), ' ')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();

    // Trim dangling prepositions at edges
    cleanedName = cleanedName
        .replaceFirst(RegExp(r'^(?:and|with|for|at|of)\s+', caseSensitive: false), '')
        .replaceFirst(RegExp(r'\s+(?:and|with|for|at|of)$', caseSensitive: false), '')
        .trim();

    final formattedName = cleanedName.isEmpty ? null : _toSmartTitleCase(cleanedName);
    if (formattedName != null) {
      summary.insert(0, 'Name: $formattedName');
    }

    return VoiceProductDraft(
      name: formattedName,
      itemType: itemType,
      sellingPrice: sellingPrice,
      purchasePrice: purchasePrice,
      mrp: mrp,
      gstRateBps: gstRateBps,
      isTaxInclusive: isTaxInclusive,
      stockQty: stockQty,
      minStockAlert: minStockAlert,
      sku: sku,
      hsnSac: hsnSac,
      unitId: matchedUnit?.id,
      unitCode: matchedUnit?.code,
      categoryId: matchedCategory?.id,
      categoryName: matchedCategory?.name,
      rawTranscript: transcript,
      matchedSummary: summary,
    );
  }

  static UnitModel? _matchUnit(String text, List<UnitModel> units) {
    final lower = text.toLowerCase();
    for (final entry in _unitAliases.entries) {
      for (final alias in entry.value) {
        if (RegExp('(?:^|\\b|\\d)${RegExp.escape(alias)}\\b').hasMatch(lower)) {
          final found = units.where((u) => u.code.toUpperCase() == entry.key).firstOrNull;
          if (found != null) return found;
        }
      }
    }
    for (final u in units) {
      final code = u.code.toLowerCase();
      final name = u.name.toLowerCase();
      if (RegExp('\\b${RegExp.escape(code)}\\b').hasMatch(lower) ||
          RegExp('\\b${RegExp.escape(name)}\\b').hasMatch(lower)) {
        return u;
      }
    }
    return null;
  }

  static String _normalizeSpokenNumbers(String input) {
    const replacements = <String, String>{
      'zero': '0',
      'five': '5',
      'twelve': '12',
      'eighteen': '18',
      'twenty eight': '28',
      'twenty-eight': '28',
    };
    var out = input;
    for (final e in replacements.entries) {
      out = out.replaceAll(
        RegExp('\\b${RegExp.escape(e.key)}\\b', caseSensitive: false),
        e.value,
      );
    }
    return out;
  }

  static String _toSmartTitleCase(String text) {
    const keepLower = {'kg', 'gm', 'ml', 'ltr', 'pcs', 'mtr', 'box', 'and', 'of', 'in', 'per'};
    final words = text.split(' ').where((w) => w.isNotEmpty).toList();
    return words.asMap().entries.map((entry) {
      final i = entry.key;
      final w = entry.value;
      if (RegExp(r'^[A-Z0-9\-]{2,}$').hasMatch(w)) return w;
      final lower = w.toLowerCase();
      if (i > 0 && keepLower.contains(lower)) return lower;
      return '${w[0].toUpperCase()}${w.substring(1)}';
    }).join(' ');
  }

  static String _formatMoney(double value) =>
      value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(2);

  static String _formatQty(double value) =>
      value % 1 == 0 ? value.toInt().toString() : value.toString();
}
