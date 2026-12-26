class TemplateElementBlock {
  const TemplateElementBlock({
    required this.id,
    required this.type,
    required this.label,
    this.visible = true,
    required this.order,
    this.align = 'LEFT',
    this.widthPct = 100,
    this.heightPx = 0,
    this.fontSize = 9.5,
    this.fontWeight = 'NORMAL',
    this.textColorHex = '#0F172A',
    this.bgColorHex,
    this.borderWidth = 0,
    this.borderColorHex = '#CBD5E1',
    this.paddingPx = 6,
    this.marginBottomPx = 8,
    this.customText,
  });

  final String id;
  final String type; // header, businessInfo, customerInfo, productTable, taxSummary, totals, paymentDetails, signature, footer, customText, divider
  final String label;
  final bool visible;
  final int order;
  final String align; // LEFT, CENTER, RIGHT
  final double widthPct;
  final double heightPx;
  final double fontSize;
  final String fontWeight; // NORMAL, MEDIUM, BOLD
  final String textColorHex;
  final String? bgColorHex;
  final double borderWidth;
  final String borderColorHex;
  final double paddingPx;
  final double marginBottomPx;
  final String? customText;

  TemplateElementBlock copyWith({
    String? id,
    String? type,
    String? label,
    bool? visible,
    int? order,
    String? align,
    double? widthPct,
    double? heightPx,
    double? fontSize,
    String? fontWeight,
    String? textColorHex,
    String? bgColorHex,
    bool clearBgColor = false,
    double? borderWidth,
    String? borderColorHex,
    double? paddingPx,
    double? marginBottomPx,
    String? customText,
  }) {
    return TemplateElementBlock(
      id: id ?? this.id,
      type: type ?? this.type,
      label: label ?? this.label,
      visible: visible ?? this.visible,
      order: order ?? this.order,
      align: align ?? this.align,
      widthPct: widthPct ?? this.widthPct,
      heightPx: heightPx ?? this.heightPx,
      fontSize: fontSize ?? this.fontSize,
      fontWeight: fontWeight ?? this.fontWeight,
      textColorHex: textColorHex ?? this.textColorHex,
      bgColorHex: clearBgColor ? null : (bgColorHex ?? this.bgColorHex),
      borderWidth: borderWidth ?? this.borderWidth,
      borderColorHex: borderColorHex ?? this.borderColorHex,
      paddingPx: paddingPx ?? this.paddingPx,
      marginBottomPx: marginBottomPx ?? this.marginBottomPx,
      customText: customText ?? this.customText,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'label': label,
        'visible': visible,
        'order': order,
        'align': align,
        'widthPct': widthPct,
        'heightPx': heightPx,
        'fontSize': fontSize,
        'fontWeight': fontWeight,
        'textColorHex': textColorHex,
        if (bgColorHex != null) 'bgColorHex': bgColorHex,
        'borderWidth': borderWidth,
        'borderColorHex': borderColorHex,
        'paddingPx': paddingPx,
        'marginBottomPx': marginBottomPx,
        if (customText != null) 'customText': customText,
      };

  factory TemplateElementBlock.fromJson(Map<String, dynamic> json) => TemplateElementBlock(
        id: (json['id'] as String?) ?? 'el-${json['type'] ?? 'custom'}',
        type: (json['type'] as String?) ?? 'customText',
        label: (json['label'] as String?) ?? 'Section',
        visible: (json['visible'] as bool?) ?? true,
        order: ((json['order'] ?? 0) as num).toInt(),
        align: (json['align'] as String?) ?? 'LEFT',
        widthPct: ((json['widthPct'] ?? 100) as num).toDouble(),
        heightPx: ((json['heightPx'] ?? 0) as num).toDouble(),
        fontSize: ((json['fontSize'] ?? 9.5) as num).toDouble(),
        fontWeight: (json['fontWeight'] as String?) ?? 'NORMAL',
        textColorHex: (json['textColorHex'] as String?) ?? '#0F172A',
        bgColorHex: json['bgColorHex'] as String?,
        borderWidth: ((json['borderWidth'] ?? 0) as num).toDouble(),
        borderColorHex: (json['borderColorHex'] as String?) ?? '#CBD5E1',
        paddingPx: ((json['paddingPx'] ?? 6) as num).toDouble(),
        marginBottomPx: ((json['marginBottomPx'] ?? 8) as num).toDouble(),
        customText: json['customText'] as String?,
      );
}

class ProductColumnConfig {
  const ProductColumnConfig({
    required this.key,
    required this.label,
    this.visible = true,
    required this.order,
    this.widthWeight = 1.0,
    this.align = 'LEFT',
  });

  final String key; // sr, name, description, sku, barcode, hsn, qty, unit, rate, disc, gst, cgst, sgst, igst, taxable, total
  final String label;
  final bool visible;
  final int order;
  final double widthWeight;
  final String align; // LEFT, CENTER, RIGHT

  ProductColumnConfig copyWith({
    String? label,
    bool? visible,
    int? order,
    double? widthWeight,
    String? align,
  }) {
    return ProductColumnConfig(
      key: key,
      label: label ?? this.label,
      visible: visible ?? this.visible,
      order: order ?? this.order,
      widthWeight: widthWeight ?? this.widthWeight,
      align: align ?? this.align,
    );
  }

  Map<String, dynamic> toJson() => {
        'key': key,
        'label': label,
        'visible': visible,
        'order': order,
        'widthWeight': widthWeight,
        'align': align,
      };

  factory ProductColumnConfig.fromJson(Map<String, dynamic> json) => ProductColumnConfig(
        key: (json['key'] as String?) ?? 'name',
        label: (json['label'] as String?) ?? 'Column',
        visible: (json['visible'] as bool?) ?? true,
        order: ((json['order'] ?? 0) as num).toInt(),
        widthWeight: ((json['widthWeight'] ?? 1.0) as num).toDouble(),
        align: (json['align'] as String?) ?? 'LEFT',
      );
}

class InvoiceTemplateConfig {
  const InvoiceTemplateConfig({
    this.id,
    this.name = 'Professional Blue',
    this.description = 'Clean enterprise Navy & Blue layout balanced for B2B & GST invoices.',
    this.presetKey = 'professional_blue',
    this.supportedDocTypes = const [
      'GST_TAX_INVOICE',
      'BILL_OF_SUPPLY',
      'NON_GST_INVOICE',
      'QUOTATION',
      'PROFORMA_INVOICE',
    ],
    this.pageSize = 'A4',
    this.orientation = 'PORTRAIT',
    this.customWidthMm = 210,
    this.customHeightMm = 297,
    this.marginTopMm = 10,
    this.marginRightMm = 10,
    this.marginBottomMm = 10,
    this.marginLeftMm = 10,
    this.sectionSpacingPx = 10,
    this.pageBorderWidth = 0,
    this.showPageNumbers = true,
    this.primaryColorHex = '#0B2545',
    this.accentColorHex = '#1D63DC',
    this.backgroundColorHex = '#FFFFFF',
    this.fontFamily = 'NotoSans',
    this.baseFontSize = 9.0,
    this.headingScale = 1.6,
    this.showLogo = true,
    this.showBusinessAddress = true,
    this.showBusinessPhone = true,
    this.showBusinessEmail = true,
    this.showBusinessWebsite = false,
    this.tagline,
    this.showGstin = true,
    this.showShippingAddress = true,
    this.showHsnSac = true,
    this.showDiscountColumn = true,
    this.showTaxBreakdown = true,
    this.showProductTaxColumns = false,
    this.showAmountInWords = true,
    this.showBankDetails = true,
    this.showUpiQr = true,
    this.showSignature = true,
    this.showStamp = false,
    this.showTableHeaderRepeat = true,
    this.tableBorderStyle = 'GRID',
    this.tableRowPaddingPx = 5.0,
    this.logoUrl,
    this.signatureUrl,
    this.stampUrl,
    this.logoLocalPath,
    this.signatureLocalPath,
    this.stampLocalPath,
    this.customTerms,
    this.returnPolicy,
    this.paymentInstructions,
    this.footerText = 'Thank you for your business!',
    this.elements,
    this.productColumns,
    this.version = 1,
    this.activeVersionNumber = 1,
    this.isDefault = false,
    this.syncStatus = 'SYNCED',
  });

  final String? id;
  final String name;
  final String? description;
  final String? presetKey;
  final List<String> supportedDocTypes;
  final String pageSize; // A4, A5, THERMAL_80MM, THERMAL_58MM, CUSTOM
  final String orientation; // PORTRAIT, LANDSCAPE
  final double customWidthMm;
  final double customHeightMm;
  final double marginTopMm;
  final double marginRightMm;
  final double marginBottomMm;
  final double marginLeftMm;
  final double sectionSpacingPx;
  final double pageBorderWidth;
  final bool showPageNumbers;
  final String primaryColorHex;
  final String accentColorHex;
  final String backgroundColorHex;
  final String fontFamily; // NotoSans, Helvetica, Times, Courier
  final double baseFontSize;
  final double headingScale;
  final bool showLogo;
  final bool showBusinessAddress;
  final bool showBusinessPhone;
  final bool showBusinessEmail;
  final bool showBusinessWebsite;
  final String? tagline;
  final bool showGstin;
  final bool showShippingAddress;
  final bool showHsnSac;
  final bool showDiscountColumn;
  final bool showTaxBreakdown;
  final bool showProductTaxColumns;
  final bool showAmountInWords;
  final bool showBankDetails;
  final bool showUpiQr;
  final bool showSignature;
  final bool showStamp;
  final bool showTableHeaderRepeat;
  final String tableBorderStyle; // GRID, HORIZONTAL, MINIMAL
  final double tableRowPaddingPx;
  final String? logoUrl;
  final String? signatureUrl;
  final String? stampUrl;
  final String? logoLocalPath;
  final String? signatureLocalPath;
  final String? stampLocalPath;
  final String? customTerms;
  final String? returnPolicy;
  final String? paymentInstructions;
  final String footerText;
  final List<TemplateElementBlock>? elements;
  final List<ProductColumnConfig>? productColumns;
  final int version;
  final int activeVersionNumber;
  final bool isDefault;
  final String syncStatus;

  static List<TemplateElementBlock> defaultElements() => const [
        TemplateElementBlock(
          id: 'el-header',
          type: 'header',
          label: 'Header Banner & Logo',
          order: 0,
          fontSize: 14,
          fontWeight: 'BOLD',
          textColorHex: '#0B2545',
        ),
        TemplateElementBlock(
          id: 'el-parties',
          type: 'customerInfo',
          label: 'Bill To, Shipping & Invoice Meta',
          order: 1,
          fontSize: 9,
          paddingPx: 8,
          marginBottomPx: 10,
        ),
        TemplateElementBlock(
          id: 'el-items',
          type: 'productTable',
          label: 'Product / Service Table',
          order: 2,
          fontSize: 8.5,
          paddingPx: 5,
          marginBottomPx: 10,
        ),
        TemplateElementBlock(
          id: 'el-tax',
          type: 'taxSummary',
          label: 'HSN / GST Tax Summary',
          order: 3,
          fontSize: 8.5,
          paddingPx: 5,
          marginBottomPx: 10,
        ),
        TemplateElementBlock(
          id: 'el-totals-pay',
          type: 'totals',
          label: 'Totals, Amount in Words & UPI QR',
          order: 4,
          fontSize: 9.5,
          fontWeight: 'BOLD',
          textColorHex: '#0B2545',
        ),
        TemplateElementBlock(
          id: 'el-sign',
          type: 'signature',
          label: 'Authorized Signature & Stamp',
          order: 5,
          align: 'RIGHT',
          fontSize: 8.5,
          fontWeight: 'BOLD',
        ),
        TemplateElementBlock(
          id: 'el-footer',
          type: 'footer',
          label: 'Footer & Legal Declaration',
          order: 6,
          align: 'CENTER',
          fontSize: 8,
          textColorHex: '#475569',
        ),
      ];

  static List<ProductColumnConfig> defaultProductColumns() => const [
        ProductColumnConfig(key: 'sr', label: '#', order: 0, widthWeight: 0.55, align: 'CENTER'),
        ProductColumnConfig(key: 'name', label: 'Item Description', order: 1, widthWeight: 3.0, align: 'LEFT'),
        ProductColumnConfig(key: 'description', label: 'Details', visible: false, order: 2, widthWeight: 1.8),
        ProductColumnConfig(key: 'sku', label: 'SKU', visible: false, order: 3, widthWeight: 1.0),
        ProductColumnConfig(key: 'barcode', label: 'Barcode', visible: false, order: 4, widthWeight: 1.2),
        ProductColumnConfig(key: 'hsn', label: 'HSN/SAC', order: 5, widthWeight: 1.0, align: 'CENTER'),
        ProductColumnConfig(key: 'qty', label: 'Qty', order: 6, widthWeight: 0.85, align: 'RIGHT'),
        ProductColumnConfig(key: 'unit', label: 'Unit', visible: false, order: 7, widthWeight: 0.75, align: 'CENTER'),
        ProductColumnConfig(key: 'rate', label: 'Rate', order: 8, widthWeight: 1.2, align: 'RIGHT'),
        ProductColumnConfig(key: 'disc', label: 'Disc', order: 9, widthWeight: 1.0, align: 'RIGHT'),
        ProductColumnConfig(key: 'gst', label: 'GST%', order: 10, widthWeight: 0.85, align: 'RIGHT'),
        ProductColumnConfig(key: 'taxable', label: 'Taxable', visible: false, order: 11, widthWeight: 1.2, align: 'RIGHT'),
        ProductColumnConfig(key: 'cgst', label: 'CGST', visible: false, order: 12, widthWeight: 1.0, align: 'RIGHT'),
        ProductColumnConfig(key: 'sgst', label: 'SGST', visible: false, order: 13, widthWeight: 1.0, align: 'RIGHT'),
        ProductColumnConfig(key: 'igst', label: 'IGST', visible: false, order: 14, widthWeight: 1.0, align: 'RIGHT'),
        ProductColumnConfig(key: 'total', label: 'Total', order: 15, widthWeight: 1.35, align: 'RIGHT'),
      ];

  List<TemplateElementBlock> get resolvedElements {
    final list = [...(elements ?? defaultElements())];
    list.sort((a, b) => a.order.compareTo(b.order));
    return list;
  }

  List<ProductColumnConfig> get resolvedColumns {
    final list = [...(productColumns ?? defaultProductColumns())];
    list.sort((a, b) => a.order.compareTo(b.order));
    return list;
  }

  InvoiceTemplateConfig copyWith({
    String? id,
    String? name,
    String? description,
    String? presetKey,
    List<String>? supportedDocTypes,
    String? pageSize,
    String? orientation,
    double? customWidthMm,
    double? customHeightMm,
    double? marginTopMm,
    double? marginRightMm,
    double? marginBottomMm,
    double? marginLeftMm,
    double? sectionSpacingPx,
    double? pageBorderWidth,
    bool? showPageNumbers,
    String? primaryColorHex,
    String? accentColorHex,
    String? backgroundColorHex,
    String? fontFamily,
    double? baseFontSize,
    double? headingScale,
    bool? showLogo,
    bool? showBusinessAddress,
    bool? showBusinessPhone,
    bool? showBusinessEmail,
    bool? showBusinessWebsite,
    String? tagline,
    bool? showGstin,
    bool? showShippingAddress,
    bool? showHsnSac,
    bool? showDiscountColumn,
    bool? showTaxBreakdown,
    bool? showProductTaxColumns,
    bool? showAmountInWords,
    bool? showBankDetails,
    bool? showUpiQr,
    bool? showSignature,
    bool? showStamp,
    bool? showTableHeaderRepeat,
    String? tableBorderStyle,
    double? tableRowPaddingPx,
    String? logoUrl,
    String? signatureUrl,
    String? stampUrl,
    String? logoLocalPath,
    String? signatureLocalPath,
    String? stampLocalPath,
    String? customTerms,
    String? returnPolicy,
    String? paymentInstructions,
    String? footerText,
    List<TemplateElementBlock>? elements,
    List<ProductColumnConfig>? productColumns,
    int? version,
    int? activeVersionNumber,
    bool? isDefault,
    String? syncStatus,
  }) {
    return InvoiceTemplateConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      presetKey: presetKey ?? this.presetKey,
      supportedDocTypes: supportedDocTypes ?? this.supportedDocTypes,
      pageSize: pageSize ?? this.pageSize,
      orientation: orientation ?? this.orientation,
      customWidthMm: customWidthMm ?? this.customWidthMm,
      customHeightMm: customHeightMm ?? this.customHeightMm,
      marginTopMm: marginTopMm ?? this.marginTopMm,
      marginRightMm: marginRightMm ?? this.marginRightMm,
      marginBottomMm: marginBottomMm ?? this.marginBottomMm,
      marginLeftMm: marginLeftMm ?? this.marginLeftMm,
      sectionSpacingPx: sectionSpacingPx ?? this.sectionSpacingPx,
      pageBorderWidth: pageBorderWidth ?? this.pageBorderWidth,
      showPageNumbers: showPageNumbers ?? this.showPageNumbers,
      primaryColorHex: primaryColorHex ?? this.primaryColorHex,
      accentColorHex: accentColorHex ?? this.accentColorHex,
      backgroundColorHex: backgroundColorHex ?? this.backgroundColorHex,
      fontFamily: fontFamily ?? this.fontFamily,
      baseFontSize: baseFontSize ?? this.baseFontSize,
      headingScale: headingScale ?? this.headingScale,
      showLogo: showLogo ?? this.showLogo,
      showBusinessAddress: showBusinessAddress ?? this.showBusinessAddress,
      showBusinessPhone: showBusinessPhone ?? this.showBusinessPhone,
      showBusinessEmail: showBusinessEmail ?? this.showBusinessEmail,
      showBusinessWebsite: showBusinessWebsite ?? this.showBusinessWebsite,
      tagline: tagline ?? this.tagline,
      showGstin: showGstin ?? this.showGstin,
      showShippingAddress: showShippingAddress ?? this.showShippingAddress,
      showHsnSac: showHsnSac ?? this.showHsnSac,
      showDiscountColumn: showDiscountColumn ?? this.showDiscountColumn,
      showTaxBreakdown: showTaxBreakdown ?? this.showTaxBreakdown,
      showProductTaxColumns: showProductTaxColumns ?? this.showProductTaxColumns,
      showAmountInWords: showAmountInWords ?? this.showAmountInWords,
      showBankDetails: showBankDetails ?? this.showBankDetails,
      showUpiQr: showUpiQr ?? this.showUpiQr,
      showSignature: showSignature ?? this.showSignature,
      showStamp: showStamp ?? this.showStamp,
      showTableHeaderRepeat: showTableHeaderRepeat ?? this.showTableHeaderRepeat,
      tableBorderStyle: tableBorderStyle ?? this.tableBorderStyle,
      tableRowPaddingPx: tableRowPaddingPx ?? this.tableRowPaddingPx,
      logoUrl: logoUrl ?? this.logoUrl,
      signatureUrl: signatureUrl ?? this.signatureUrl,
      stampUrl: stampUrl ?? this.stampUrl,
      logoLocalPath: logoLocalPath ?? this.logoLocalPath,
      signatureLocalPath: signatureLocalPath ?? this.signatureLocalPath,
      stampLocalPath: stampLocalPath ?? this.stampLocalPath,
      customTerms: customTerms ?? this.customTerms,
      returnPolicy: returnPolicy ?? this.returnPolicy,
      paymentInstructions: paymentInstructions ?? this.paymentInstructions,
      footerText: footerText ?? this.footerText,
      elements: elements ?? this.elements,
      productColumns: productColumns ?? this.productColumns,
      version: version ?? this.version,
      activeVersionNumber: activeVersionNumber ?? this.activeVersionNumber,
      isDefault: isDefault ?? this.isDefault,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        if (description != null) 'description': description,
        if (presetKey != null) 'presetKey': presetKey,
        'supportedDocTypes': supportedDocTypes,
        'pageSize': pageSize,
        'orientation': orientation,
        'customWidthMm': customWidthMm,
        'customHeightMm': customHeightMm,
        'marginTopMm': marginTopMm,
        'marginRightMm': marginRightMm,
        'marginBottomMm': marginBottomMm,
        'marginLeftMm': marginLeftMm,
        'sectionSpacingPx': sectionSpacingPx,
        'pageBorderWidth': pageBorderWidth,
        'showPageNumbers': showPageNumbers,
        'primaryColorHex': primaryColorHex,
        'accentColorHex': accentColorHex,
        'backgroundColorHex': backgroundColorHex,
        'fontFamily': fontFamily,
        'baseFontSize': baseFontSize,
        'headingScale': headingScale,
        'showLogo': showLogo,
        'showBusinessAddress': showBusinessAddress,
        'showBusinessPhone': showBusinessPhone,
        'showBusinessEmail': showBusinessEmail,
        'showBusinessWebsite': showBusinessWebsite,
        if (tagline != null) 'tagline': tagline,
        'showGstin': showGstin,
        'showShippingAddress': showShippingAddress,
        'showHsnSac': showHsnSac,
        'showDiscountColumn': showDiscountColumn,
        'showTaxBreakdown': showTaxBreakdown,
        'showProductTaxColumns': showProductTaxColumns,
        'showAmountInWords': showAmountInWords,
        'showBankDetails': showBankDetails,
        'showUpiQr': showUpiQr,
        'showSignature': showSignature,
        'showStamp': showStamp,
        'showTableHeaderRepeat': showTableHeaderRepeat,
        'tableBorderStyle': tableBorderStyle,
        'tableRowPaddingPx': tableRowPaddingPx,
        if (logoUrl != null) 'logoUrl': logoUrl,
        if (signatureUrl != null) 'signatureUrl': signatureUrl,
        if (stampUrl != null) 'stampUrl': stampUrl,
        if (customTerms != null) 'customTerms': customTerms,
        if (returnPolicy != null) 'returnPolicy': returnPolicy,
        if (paymentInstructions != null) 'paymentInstructions': paymentInstructions,
        'footerText': footerText,
        'elements': resolvedElements.map((e) => e.toJson()).toList(),
        'productColumns': resolvedColumns.map((c) => c.toJson()).toList(),
      };

  factory InvoiceTemplateConfig.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const InvoiceTemplateConfig();
    final rawElements = json['elements'] as List<dynamic>?;
    final rawCols = json['productColumns'] as List<dynamic>?;
    return InvoiceTemplateConfig(
      id: json['id'] as String?,
      name: (json['name'] as String?) ?? 'Professional Blue',
      description: json['description'] as String?,
      presetKey: json['presetKey'] as String?,
      supportedDocTypes: (json['supportedDocTypes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['GST_TAX_INVOICE', 'BILL_OF_SUPPLY', 'NON_GST_INVOICE', 'QUOTATION', 'PROFORMA_INVOICE'],
      pageSize: (json['pageSize'] as String?) ?? 'A4',
      orientation: (json['orientation'] as String?) ?? 'PORTRAIT',
      customWidthMm: ((json['customWidthMm'] ?? 210) as num).toDouble(),
      customHeightMm: ((json['customHeightMm'] ?? 297) as num).toDouble(),
      marginTopMm: ((json['marginTopMm'] ?? 10) as num).toDouble(),
      marginRightMm: ((json['marginRightMm'] ?? 10) as num).toDouble(),
      marginBottomMm: ((json['marginBottomMm'] ?? 10) as num).toDouble(),
      marginLeftMm: ((json['marginLeftMm'] ?? 10) as num).toDouble(),
      sectionSpacingPx: ((json['sectionSpacingPx'] ?? 10) as num).toDouble(),
      pageBorderWidth: ((json['pageBorderWidth'] ?? 0) as num).toDouble(),
      showPageNumbers: (json['showPageNumbers'] as bool?) ?? true,
      primaryColorHex: (json['primaryColorHex'] as String?) ?? '#0B2545',
      accentColorHex: (json['accentColorHex'] as String?) ?? '#1D63DC',
      backgroundColorHex: (json['backgroundColorHex'] as String?) ?? '#FFFFFF',
      fontFamily: (json['fontFamily'] as String?) ?? 'NotoSans',
      baseFontSize: ((json['baseFontSize'] ?? 9.0) as num).toDouble(),
      headingScale: ((json['headingScale'] ?? 1.6) as num).toDouble(),
      showLogo: (json['showLogo'] as bool?) ?? true,
      showBusinessAddress: (json['showBusinessAddress'] as bool?) ?? true,
      showBusinessPhone: (json['showBusinessPhone'] as bool?) ?? true,
      showBusinessEmail: (json['showBusinessEmail'] as bool?) ?? true,
      showBusinessWebsite: (json['showBusinessWebsite'] as bool?) ?? false,
      tagline: json['tagline'] as String?,
      showGstin: (json['showGstin'] as bool?) ?? true,
      showShippingAddress: (json['showShippingAddress'] as bool?) ?? true,
      showHsnSac: (json['showHsnSac'] as bool?) ?? true,
      showDiscountColumn: (json['showDiscountColumn'] as bool?) ?? true,
      showTaxBreakdown: (json['showTaxBreakdown'] as bool?) ?? true,
      showProductTaxColumns: (json['showProductTaxColumns'] as bool?) ?? false,
      showAmountInWords: (json['showAmountInWords'] as bool?) ?? true,
      showBankDetails: (json['showBankDetails'] as bool?) ?? true,
      showUpiQr: (json['showUpiQr'] as bool?) ?? true,
      showSignature: (json['showSignature'] as bool?) ?? true,
      showStamp: (json['showStamp'] as bool?) ?? false,
      showTableHeaderRepeat: (json['showTableHeaderRepeat'] as bool?) ?? true,
      tableBorderStyle: (json['tableBorderStyle'] as String?) ?? 'GRID',
      tableRowPaddingPx: ((json['tableRowPaddingPx'] ?? 5.0) as num).toDouble(),
      logoUrl: json['logoUrl'] as String?,
      signatureUrl: json['signatureUrl'] as String?,
      stampUrl: json['stampUrl'] as String?,
      customTerms: json['customTerms'] as String?,
      returnPolicy: json['returnPolicy'] as String?,
      paymentInstructions: json['paymentInstructions'] as String?,
      footerText: (json['footerText'] as String?) ?? 'Thank you for your business!',
      elements: rawElements
          ?.map((e) => TemplateElementBlock.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      productColumns: rawCols
          ?.map((c) => ProductColumnConfig.fromJson(Map<String, dynamic>.from(c as Map)))
          .toList(),
      version: ((json['version'] ?? 1) as num).toInt(),
      activeVersionNumber: ((json['activeVersionNumber'] ?? 1) as num).toInt(),
      isDefault: (json['isDefault'] as bool?) ?? false,
    );
  }
}
