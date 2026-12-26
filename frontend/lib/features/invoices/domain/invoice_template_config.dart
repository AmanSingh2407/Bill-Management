class InvoiceTemplateConfig {
  const InvoiceTemplateConfig({
    this.name = 'Enterprise Classic',
    this.pageSize = 'A4',
    this.orientation = 'PORTRAIT',
    this.customWidthMm = 210,
    this.customHeightMm = 297,
    this.primaryColorHex = '#0B2545',
    this.accentColorHex = '#1D63DC',
    this.showLogo = true,
    this.showBusinessAddress = true,
    this.showGstin = true,
    this.showHsnSac = true,
    this.showDiscountColumn = true,
    this.showTaxBreakdown = true,
    this.showAmountInWords = true,
    this.showBankDetails = true,
    this.showUpiQr = true,
    this.showSignature = true,
    this.footerText = 'Thank you for your business!',
  });

  final String name;
  final String pageSize; // A4, A5, THERMAL_80MM, THERMAL_58MM, CUSTOM
  final String orientation; // PORTRAIT, LANDSCAPE
  final double customWidthMm;
  final double customHeightMm;
  final String primaryColorHex;
  final String accentColorHex;
  final bool showLogo;
  final bool showBusinessAddress;
  final bool showGstin;
  final bool showHsnSac;
  final bool showDiscountColumn;
  final bool showTaxBreakdown;
  final bool showAmountInWords;
  final bool showBankDetails;
  final bool showUpiQr;
  final bool showSignature;
  final String footerText;

  InvoiceTemplateConfig copyWith({
    String? name,
    String? pageSize,
    String? orientation,
    double? customWidthMm,
    double? customHeightMm,
    String? primaryColorHex,
    String? accentColorHex,
    bool? showLogo,
    bool? showBusinessAddress,
    bool? showGstin,
    bool? showHsnSac,
    bool? showDiscountColumn,
    bool? showTaxBreakdown,
    bool? showAmountInWords,
    bool? showBankDetails,
    bool? showUpiQr,
    bool? showSignature,
    String? footerText,
  }) {
    return InvoiceTemplateConfig(
      name: name ?? this.name,
      pageSize: pageSize ?? this.pageSize,
      orientation: orientation ?? this.orientation,
      customWidthMm: customWidthMm ?? this.customWidthMm,
      customHeightMm: customHeightMm ?? this.customHeightMm,
      primaryColorHex: primaryColorHex ?? this.primaryColorHex,
      accentColorHex: accentColorHex ?? this.accentColorHex,
      showLogo: showLogo ?? this.showLogo,
      showBusinessAddress: showBusinessAddress ?? this.showBusinessAddress,
      showGstin: showGstin ?? this.showGstin,
      showHsnSac: showHsnSac ?? this.showHsnSac,
      showDiscountColumn: showDiscountColumn ?? this.showDiscountColumn,
      showTaxBreakdown: showTaxBreakdown ?? this.showTaxBreakdown,
      showAmountInWords: showAmountInWords ?? this.showAmountInWords,
      showBankDetails: showBankDetails ?? this.showBankDetails,
      showUpiQr: showUpiQr ?? this.showUpiQr,
      showSignature: showSignature ?? this.showSignature,
      footerText: footerText ?? this.footerText,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'pageSize': pageSize,
        'orientation': orientation,
        'customWidthMm': customWidthMm,
        'customHeightMm': customHeightMm,
        'primaryColorHex': primaryColorHex,
        'accentColorHex': accentColorHex,
        'showLogo': showLogo,
        'showBusinessAddress': showBusinessAddress,
        'showGstin': showGstin,
        'showHsnSac': showHsnSac,
        'showDiscountColumn': showDiscountColumn,
        'showTaxBreakdown': showTaxBreakdown,
        'showAmountInWords': showAmountInWords,
        'showBankDetails': showBankDetails,
        'showUpiQr': showUpiQr,
        'showSignature': showSignature,
        'footerText': footerText,
      };

  factory InvoiceTemplateConfig.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const InvoiceTemplateConfig();
    return InvoiceTemplateConfig(
      name: (json['name'] as String?) ?? 'Enterprise Classic',
      pageSize: (json['pageSize'] as String?) ?? 'A4',
      orientation: (json['orientation'] as String?) ?? 'PORTRAIT',
      customWidthMm: ((json['customWidthMm'] ?? 210) as num).toDouble(),
      customHeightMm: ((json['customHeightMm'] ?? 297) as num).toDouble(),
      primaryColorHex: (json['primaryColorHex'] as String?) ?? '#0B2545',
      accentColorHex: (json['accentColorHex'] as String?) ?? '#1D63DC',
      showLogo: (json['showLogo'] as bool?) ?? true,
      showBusinessAddress: (json['showBusinessAddress'] as bool?) ?? true,
      showGstin: (json['showGstin'] as bool?) ?? true,
      showHsnSac: (json['showHsnSac'] as bool?) ?? true,
      showDiscountColumn: (json['showDiscountColumn'] as bool?) ?? true,
      showTaxBreakdown: (json['showTaxBreakdown'] as bool?) ?? true,
      showAmountInWords: (json['showAmountInWords'] as bool?) ?? true,
      showBankDetails: (json['showBankDetails'] as bool?) ?? true,
      showUpiQr: (json['showUpiQr'] as bool?) ?? true,
      showSignature: (json['showSignature'] as bool?) ?? true,
      footerText: (json['footerText'] as String?) ?? 'Thank you for your business!',
    );
  }
}
