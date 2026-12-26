import '../../invoices/domain/invoice_models.dart';

class GstStates {
  GstStates._();

  static const List<(String code, String name)> list = [
    ('01', '01 - Jammu & Kashmir'),
    ('02', '02 - Himachal Pradesh'),
    ('03', '03 - Punjab'),
    ('04', '04 - Chandigarh'),
    ('05', '05 - Uttarakhand'),
    ('06', '06 - Haryana'),
    ('07', '07 - Delhi'),
    ('08', '08 - Rajasthan'),
    ('09', '09 - Uttar Pradesh'),
    ('10', '10 - Bihar'),
    ('18', '18 - Assam'),
    ('19', '19 - West Bengal'),
    ('21', '21 - Odisha'),
    ('22', '22 - Chhattisgarh'),
    ('23', '23 - Madhya Pradesh'),
    ('24', '24 - Gujarat'),
    ('27', '27 - Maharashtra'),
    ('29', '29 - Karnataka'),
    ('30', '30 - Goa'),
    ('32', '32 - Kerala'),
    ('33', '33 - Tamil Nadu'),
    ('36', '36 - Telangana'),
    ('37', '37 - Andhra Pradesh'),
  ];
}

class GstTaxBreakdownRow {
  const GstTaxBreakdownRow({
    this.hsnSac,
    required this.taxRateBps,
    required this.taxablePaise,
    required this.cgstPaise,
    required this.sgstPaise,
    required this.igstPaise,
    this.cessPaise = 0,
    required this.totalTaxPaise,
  });

  final String? hsnSac;
  final int taxRateBps;
  final int taxablePaise;
  final int cgstPaise;
  final int sgstPaise;
  final int igstPaise;
  final int cessPaise;
  final int totalTaxPaise;
}

class GstCalculationResult {
  const GstCalculationResult({
    required this.isTaxableDocument,
    required this.isInterState,
    this.placeOfSupplyState,
    required this.items,
    required this.taxSummary,
    required this.subtotalPaise,
    required this.itemDiscountPaise,
    required this.invoiceDiscountType,
    required this.invoiceDiscountValue,
    required this.invoiceDiscountPaise,
    required this.taxablePaise,
    required this.cgstPaise,
    required this.sgstPaise,
    required this.igstPaise,
    required this.cessPaise,
    required this.shippingPaise,
    required this.otherChargesPaise,
    required this.roundOffPaise,
    required this.grandTotalPaise,
  });

  final bool isTaxableDocument;
  final bool isInterState;
  final String? placeOfSupplyState;
  final List<InvoiceItemDraft> items;
  final List<GstTaxBreakdownRow> taxSummary;
  final int subtotalPaise;
  final int itemDiscountPaise;
  final String invoiceDiscountType;
  final int invoiceDiscountValue;
  final int invoiceDiscountPaise;
  final int taxablePaise;
  final int cgstPaise;
  final int sgstPaise;
  final int igstPaise;
  final int cessPaise;
  final int shippingPaise;
  final int otherChargesPaise;
  final int roundOffPaise;
  final int grandTotalPaise;
}

class GstEngine {
  GstEngine._();

  static const Set<String> _nonGstTypes = {
    'BILL_OF_SUPPLY',
    'NON_GST_INVOICE',
    'DELIVERY_CHALLAN',
    'PAYMENT_RECEIPT',
  };

  static int _roundHalfUp(int numerator, int denominator) {
    if (denominator == 0) return 0;
    final neg = (numerator < 0) != (denominator < 0);
    final absNum = numerator.abs();
    final absDen = denominator.abs();
    final q = (absNum + (absDen ~/ 2)) ~/ absDen;
    return neg ? -q : q;
  }

  static int _scaleQuantityMillis(double quantity) {
    if (quantity <= 0) return 0;
    return (quantity * 1000).round();
  }

  static ({bool isTaxable, bool isInterState, String? placeOfSupply}) determineTreatment({
    String invoiceType = 'GST_TAX_INVOICE',
    bool isGstEnabled = true,
    String registrationType = 'REGULAR',
    String? supplierStateCode,
    String? placeOfSupplyState,
    String? customerStateCode,
    bool? isInterStateOverride,
    bool isSez = false,
  }) {
    final reg = registrationType.toUpperCase();
    final isTaxable =
        isGstEnabled && reg != 'UNREGISTERED' && reg != 'COMPOSITION' && !_nonGstTypes.contains(invoiceType);

    final pos = (placeOfSupplyState ?? customerStateCode ?? supplierStateCode ?? '').trim().toUpperCase();
    final sup = (supplierStateCode ?? '').trim().toUpperCase();

    var interState = false;
    if (isInterStateOverride != null) {
      interState = isInterStateOverride;
    } else if (isSez) {
      interState = true;
    } else if (sup.isNotEmpty && pos.isNotEmpty) {
      interState = sup != pos;
    }

    return (
      isTaxable: isTaxable,
      isInterState: interState,
      placeOfSupply: pos.isEmpty ? null : pos,
    );
  }

  static GstCalculationResult calculate({
    required List<InvoiceItemDraft> items,
    String invoiceType = 'GST_TAX_INVOICE',
    bool isGstEnabled = true,
    String registrationType = 'REGULAR',
    String? supplierStateCode,
    String? placeOfSupplyState,
    String? customerStateCode,
    bool? isInterState,
    bool isTaxInclusive = false,
    String invoiceDiscountType = 'AMOUNT',
    int invoiceDiscountValue = 0,
    int shippingPaise = 0,
    int otherChargesPaise = 0,
    bool enableRoundOff = true,
    bool isSez = false,
  }) {
    final treatment = determineTreatment(
      invoiceType: invoiceType,
      isGstEnabled: isGstEnabled,
      registrationType: registrationType,
      supplierStateCode: supplierStateCode,
      placeOfSupplyState: placeOfSupplyState,
      customerStateCode: customerStateCode,
      isInterStateOverride: isInterState,
      isSez: isSez,
    );

    final prelim = <({
      InvoiceItemDraft item,
      int gross,
      int itemDisc,
      int netAfterItemDisc,
      bool inclusive,
      int rateBps,
    })>[];

    for (final it in items) {
      final qtyMillis = _scaleQuantityMillis(it.quantity);
      final gross = _roundHalfUp(qtyMillis * it.unitPricePaise, 1000);
      final discType = it.discountType.toUpperCase();
      final int itemDisc;
      if (discType == 'PERCENTAGE') {
        final bps = it.discountValue.clamp(0, 10000);
        itemDisc = _roundHalfUp(gross * bps, 10000);
      } else {
        final rawAmt = it.discountValue > 0 ? it.discountValue : it.discountPaise;
        itemDisc = rawAmt.clamp(0, gross);
      }

      final netAfterItemDisc = (gross - itemDisc).clamp(0, gross);
      final rateBps = (!treatment.isTaxable || it.isExempt) ? 0 : it.gstRateBps;
      prelim.add((
        item: it,
        gross: gross,
        itemDisc: itemDisc,
        netAfterItemDisc: netAfterItemDisc,
        inclusive: it.isTaxInclusive || isTaxInclusive,
        rateBps: rateBps,
      ));
    }

    final netSum = prelim.fold<int>(0, (s, p) => s + p.netAfterItemDisc);
    final invDiscType = invoiceDiscountType.toUpperCase();
    var totalInvDisc = 0;
    if (netSum > 0 && invoiceDiscountValue > 0) {
      if (invDiscType == 'PERCENTAGE') {
        totalInvDisc = _roundHalfUp(netSum * invoiceDiscountValue.clamp(0, 10000), 10000);
      } else {
        totalInvDisc = invoiceDiscountValue.clamp(0, netSum);
      }
    }

    var remainingInvDisc = totalInvDisc;
    var subtotal = 0;
    var itemDiscountTotal = 0;
    var taxableTotal = 0;
    var cgstTotal = 0;
    var sgstTotal = 0;
    var igstTotal = 0;

    final taxMap = <String, GstTaxBreakdownRow>{};
    final computed = <InvoiceItemDraft>[];

    for (var i = 0; i < prelim.length; i++) {
      final line = prelim[i];
      var allocInvDisc = 0;
      if (totalInvDisc > 0 && netSum > 0) {
        if (i == prelim.length - 1) {
          allocInvDisc = remainingInvDisc.clamp(0, line.netAfterItemDisc);
        } else {
          allocInvDisc = _roundHalfUp(totalInvDisc * line.netAfterItemDisc, netSum)
              .clamp(0, line.netAfterItemDisc);
          remainingInvDisc -= allocInvDisc;
        }
      }

      final netPayable = line.netAfterItemDisc - allocInvDisc;
      final int taxable;
      final int taxTotal;
      if (line.rateBps <= 0) {
        taxable = netPayable;
        taxTotal = 0;
      } else if (line.inclusive) {
        taxable = _roundHalfUp(netPayable * 10000, 10000 + line.rateBps);
        taxTotal = netPayable - taxable;
      } else {
        taxable = netPayable;
        taxTotal = _roundHalfUp(taxable * line.rateBps, 10000);
      }

      var cgst = 0;
      var sgst = 0;
      var igst = 0;
      if (treatment.isInterState) {
        igst = taxTotal;
      } else {
        cgst = taxTotal ~/ 2;
        sgst = taxTotal - cgst;
      }

      final lineTotal = taxable + taxTotal;
      subtotal += line.gross;
      itemDiscountTotal += line.itemDisc;
      taxableTotal += taxable;
      cgstTotal += cgst;
      sgstTotal += sgst;
      igstTotal += igst;

      final hsnKey = '${line.item.hsnSac ?? ''}|${line.rateBps}';
      final prev = taxMap[hsnKey];
      taxMap[hsnKey] = GstTaxBreakdownRow(
        hsnSac: line.item.hsnSac,
        taxRateBps: line.rateBps,
        taxablePaise: (prev?.taxablePaise ?? 0) + taxable,
        cgstPaise: (prev?.cgstPaise ?? 0) + cgst,
        sgstPaise: (prev?.sgstPaise ?? 0) + sgst,
        igstPaise: (prev?.igstPaise ?? 0) + igst,
        totalTaxPaise: (prev?.totalTaxPaise ?? 0) + taxTotal,
      );

      computed.add(
        line.item.copyWith(
          lineOrder: i,
          discountPaise: line.itemDisc,
          taxablePaise: taxable,
          cgstPaise: cgst,
          sgstPaise: sgst,
          igstPaise: igst,
          lineTotalPaise: lineTotal,
        ),
      );
    }

    final preRound = taxableTotal +
        cgstTotal +
        sgstTotal +
        igstTotal +
        shippingPaise.clamp(0, 1 << 60) +
        otherChargesPaise.clamp(0, 1 << 60);

    var grandTotal = preRound;
    var roundOff = 0;
    if (enableRoundOff) {
      final roundedRupees = _roundHalfUp(preRound, 100);
      grandTotal = roundedRupees * 100;
      roundOff = grandTotal - preRound;
    }

    return GstCalculationResult(
      isTaxableDocument: treatment.isTaxable,
      isInterState: treatment.isInterState,
      placeOfSupplyState: treatment.placeOfSupply,
      items: computed,
      taxSummary: taxMap.values.toList(),
      subtotalPaise: subtotal,
      itemDiscountPaise: itemDiscountTotal,
      invoiceDiscountType: invDiscType,
      invoiceDiscountValue: invoiceDiscountValue,
      invoiceDiscountPaise: totalInvDisc,
      taxablePaise: taxableTotal,
      cgstPaise: cgstTotal,
      sgstPaise: sgstTotal,
      igstPaise: igstTotal,
      cessPaise: 0,
      shippingPaise: shippingPaise,
      otherChargesPaise: otherChargesPaise,
      roundOffPaise: roundOff,
      grandTotalPaise: grandTotal,
    );
  }
}
