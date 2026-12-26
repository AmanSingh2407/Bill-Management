class InvoiceItemDraft {
  const InvoiceItemDraft({
    required this.id,
    this.productId,
    this.lineOrder = 0,
    required this.itemName,
    this.description,
    this.sku,
    this.hsnSac,
    this.unitCode,
    this.quantity = 1.0,
    required this.unitPricePaise,
    this.discountPaise = 0,
    this.isTaxInclusive = false,
    this.gstRateBps = 0,
    this.taxablePaise = 0,
    this.cgstPaise = 0,
    this.sgstPaise = 0,
    this.igstPaise = 0,
    this.lineTotalPaise = 0,
    this.isCustomItem = false,
  });

  final String id;
  final String? productId;
  final int lineOrder;
  final String itemName;
  final String? description;
  final String? sku;
  final String? hsnSac;
  final String? unitCode;
  final double quantity;
  final int unitPricePaise;
  final int discountPaise;
  final bool isTaxInclusive;
  final int gstRateBps;
  final int taxablePaise;
  final int cgstPaise;
  final int sgstPaise;
  final int igstPaise;
  final int lineTotalPaise;
  final bool isCustomItem;

  InvoiceItemDraft copyWith({
    String? id,
    String? productId,
    int? lineOrder,
    String? itemName,
    String? description,
    String? sku,
    String? hsnSac,
    String? unitCode,
    double? quantity,
    int? unitPricePaise,
    int? discountPaise,
    bool? isTaxInclusive,
    int? gstRateBps,
    int? taxablePaise,
    int? cgstPaise,
    int? sgstPaise,
    int? igstPaise,
    int? lineTotalPaise,
    bool? isCustomItem,
  }) {
    return InvoiceItemDraft(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      lineOrder: lineOrder ?? this.lineOrder,
      itemName: itemName ?? this.itemName,
      description: description ?? this.description,
      sku: sku ?? this.sku,
      hsnSac: hsnSac ?? this.hsnSac,
      unitCode: unitCode ?? this.unitCode,
      quantity: quantity ?? this.quantity,
      unitPricePaise: unitPricePaise ?? this.unitPricePaise,
      discountPaise: discountPaise ?? this.discountPaise,
      isTaxInclusive: isTaxInclusive ?? this.isTaxInclusive,
      gstRateBps: gstRateBps ?? this.gstRateBps,
      taxablePaise: taxablePaise ?? this.taxablePaise,
      cgstPaise: cgstPaise ?? this.cgstPaise,
      sgstPaise: sgstPaise ?? this.sgstPaise,
      igstPaise: igstPaise ?? this.igstPaise,
      lineTotalPaise: lineTotalPaise ?? this.lineTotalPaise,
      isCustomItem: isCustomItem ?? this.isCustomItem,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'productId': productId,
        'lineOrder': lineOrder,
        'itemName': itemName,
        if (description != null) 'description': description,
        if (sku != null) 'sku': sku,
        if (hsnSac != null) 'hsnSac': hsnSac,
        if (unitCode != null) 'unitCode': unitCode,
        'quantity': quantity,
        'unitPricePaise': unitPricePaise,
        'discountPaise': discountPaise,
        'isTaxInclusive': isTaxInclusive,
        'gstRateBps': gstRateBps,
        'isCustomItem': isCustomItem,
      };
}

class InvoicePaymentRecord {
  const InvoicePaymentRecord({
    required this.id,
    required this.businessId,
    required this.invoiceId,
    this.customerId,
    required this.mode,
    required this.amountPaise,
    this.isRefund = false,
    this.status = 'VERIFIED',
    this.paymentSource = 'LOCALLY_RECORDED',
    this.referenceNo,
    required this.idempotencyKey,
    this.notes,
    required this.paidAt,
    this.syncStatus = 'PENDING',
  });

  final String id;
  final String businessId;
  final String invoiceId;
  final String? customerId;
  final String mode;
  final int amountPaise;
  final bool isRefund;
  final String status;
  final String paymentSource;
  final String? referenceNo;
  final String idempotencyKey;
  final String? notes;
  final DateTime paidAt;
  final String syncStatus;

  String get sourceLabel {
    switch (paymentSource) {
      case 'GATEWAY_VERIFIED':
        return 'Gateway Verified';
      case 'SERVER_RECORDED':
        return 'Server Synced';
      default:
        return syncStatus == 'SYNCED' ? 'Synced (Manual)' : 'Locally Recorded';
    }
  }
}

class InvoiceDraftModel {
  const InvoiceDraftModel({
    required this.id,
    required this.businessId,
    this.customerId,
    this.customerName,
    this.invoiceType = 'GST_TAX_INVOICE',
    this.invoiceNumber,
    required this.tempLocalNumber,
    this.financialYear = '2026-27',
    this.status = 'DRAFT',
    required this.issueDate,
    this.dueDate,
    this.placeOfSupplyState,
    this.isInterState = false,
    this.isReverseCharge = false,
    this.isTaxInclusive = false,
    this.subtotalPaise = 0,
    this.itemDiscountPaise = 0,
    this.invoiceDiscountPaise = 0,
    this.taxablePaise = 0,
    this.cgstPaise = 0,
    this.sgstPaise = 0,
    this.igstPaise = 0,
    this.shippingPaise = 0,
    this.otherChargesPaise = 0,
    this.roundOffPaise = 0,
    this.grandTotalPaise = 0,
    this.paidPaise = 0,
    this.balancePaise = 0,
    this.notes,
    this.terms,
    this.customerSnapshot,
    this.businessSnapshot,
    this.items = const [],
    this.payments = const [],
    this.version = 1,
    this.syncStatus = 'PENDING',
    this.updatedAt,
  });

  final String id;
  final String businessId;
  final String? customerId;
  final String? customerName;
  final String invoiceType;
  final String? invoiceNumber;
  final String tempLocalNumber;
  final String financialYear;
  final String status;
  final DateTime issueDate;
  final DateTime? dueDate;
  final String? placeOfSupplyState;
  final bool isInterState;
  final bool isReverseCharge;
  final bool isTaxInclusive;
  final int subtotalPaise;
  final int itemDiscountPaise;
  final int invoiceDiscountPaise;
  final int taxablePaise;
  final int cgstPaise;
  final int sgstPaise;
  final int igstPaise;
  final int shippingPaise;
  final int otherChargesPaise;
  final int roundOffPaise;
  final int grandTotalPaise;
  final int paidPaise;
  final int balancePaise;
  final String? notes;
  final String? terms;
  final Map<String, dynamic>? customerSnapshot;
  final Map<String, dynamic>? businessSnapshot;
  final List<InvoiceItemDraft> items;
  final List<InvoicePaymentRecord> payments;
  final int version;
  final String syncStatus;
  final DateTime? updatedAt;

  String get displayNumber =>
      (invoiceNumber != null && invoiceNumber!.isNotEmpty) ? invoiceNumber! : tempLocalNumber;

  int get totalTaxPaise => cgstPaise + sgstPaise + igstPaise;
}

class InvoiceCalculationResult {
  const InvoiceCalculationResult({
    required this.items,
    required this.subtotalPaise,
    required this.itemDiscountPaise,
    required this.invoiceDiscountPaise,
    required this.taxablePaise,
    required this.cgstPaise,
    required this.sgstPaise,
    required this.igstPaise,
    required this.shippingPaise,
    required this.otherChargesPaise,
    required this.roundOffPaise,
    required this.grandTotalPaise,
  });

  final List<InvoiceItemDraft> items;
  final int subtotalPaise;
  final int itemDiscountPaise;
  final int invoiceDiscountPaise;
  final int taxablePaise;
  final int cgstPaise;
  final int sgstPaise;
  final int igstPaise;
  final int shippingPaise;
  final int otherChargesPaise;
  final int roundOffPaise;
  final int grandTotalPaise;
}

class InvoiceCalculator {
  InvoiceCalculator._();

  static InvoiceCalculationResult compute({
    required List<InvoiceItemDraft> items,
    bool isInterState = false,
    bool applyGst = true,
    int invoiceDiscountPaise = 0,
    int shippingPaise = 0,
    int otherChargesPaise = 0,
  }) {
    var subtotal = 0;
    var itemDiscount = 0;
    var taxable = 0;
    var cgst = 0;
    var sgst = 0;
    var igst = 0;

    final computed = <InvoiceItemDraft>[];
    for (var i = 0; i < items.length; i++) {
      final it = items[i];
      final gross = (it.quantity * it.unitPricePaise).round();
      final disc = it.discountPaise.clamp(0, gross);
      final net = gross - disc;
      final rateBps = applyGst ? it.gstRateBps : 0;

      final int lineTaxable;
      final int lineTax;
      if (rateBps <= 0) {
        lineTaxable = net;
        lineTax = 0;
      } else if (it.isTaxInclusive) {
        lineTaxable = ((net * 10000) / (10000 + rateBps)).round();
        lineTax = net - lineTaxable;
      } else {
        lineTaxable = net;
        lineTax = ((lineTaxable * rateBps) / 10000).round();
      }

      var lineCgst = 0;
      var lineSgst = 0;
      var lineIgst = 0;
      if (isInterState) {
        lineIgst = lineTax;
      } else {
        lineCgst = lineTax ~/ 2;
        lineSgst = lineTax - lineCgst;
      }

      final lineTotal = lineTaxable + lineTax;
      subtotal += gross;
      itemDiscount += disc;
      taxable += lineTaxable;
      cgst += lineCgst;
      sgst += lineSgst;
      igst += lineIgst;

      computed.add(
        it.copyWith(
          lineOrder: i,
          taxablePaise: lineTaxable,
          cgstPaise: lineCgst,
          sgstPaise: lineSgst,
          igstPaise: lineIgst,
          lineTotalPaise: lineTotal,
        ),
      );
    }

    final rawTotal =
        (taxable + cgst + sgst + igst + shippingPaise + otherChargesPaise - invoiceDiscountPaise)
            .clamp(0, 1 << 60);
    final roundedTotal = ((rawTotal + 50) ~/ 100) * 100;
    final roundOff = roundedTotal - rawTotal;

    return InvoiceCalculationResult(
      items: computed,
      subtotalPaise: subtotal,
      itemDiscountPaise: itemDiscount,
      invoiceDiscountPaise: invoiceDiscountPaise,
      taxablePaise: taxable,
      cgstPaise: cgst,
      sgstPaise: sgst,
      igstPaise: igst,
      shippingPaise: shippingPaise,
      otherChargesPaise: otherChargesPaise,
      roundOffPaise: roundOff,
      grandTotalPaise: roundedTotal,
    );
  }
}
