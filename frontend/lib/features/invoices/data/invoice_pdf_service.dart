import 'dart:io';
import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../core/utils/amount_in_words.dart';
import '../../../core/utils/money_utils.dart';
import '../domain/invoice_models.dart';
import '../domain/invoice_template_config.dart';

class InvoicePdfService {
  InvoicePdfService._();

  static Future<({pw.Font base, pw.Font bold, String currency, String sep})> _loadFonts(
    String family,
  ) async {
    switch (family) {
      case 'Times':
        return (
          base: pw.Font.times(),
          bold: pw.Font.timesBold(),
          currency: 'Rs. ',
          sep: ' | ',
        );
      case 'Courier':
        return (
          base: pw.Font.courier(),
          bold: pw.Font.courierBold(),
          currency: 'Rs. ',
          sep: ' | ',
        );
      case 'Helvetica':
        return (
          base: pw.Font.helvetica(),
          bold: pw.Font.helveticaBold(),
          currency: 'Rs. ',
          sep: ' | ',
        );
      default:
        try {
          final base = await PdfGoogleFonts.notoSansRegular();
          final bold = await PdfGoogleFonts.notoSansBold();
          if (!base.fontName.toLowerCase().contains('noto')) {
            return (
              base: pw.Font.helvetica(),
              bold: pw.Font.helveticaBold(),
              currency: 'Rs. ',
              sep: ' | ',
            );
          }
          return (base: base, bold: bold, currency: '₹', sep: ' • ');
        } catch (_) {
          return (
            base: pw.Font.helvetica(),
            bold: pw.Font.helveticaBold(),
            currency: 'Rs. ',
            sep: ' | ',
          );
        }
    }
  }

  static Future<Uint8List?> _readAssetBytes(String? localPath) async {
    if (localPath == null || localPath.isEmpty) return null;
    try {
      final f = File(localPath);
      if (await f.exists()) {
        return await f.readAsBytes();
      }
    } catch (_) {}
    return null;
  }

  static PdfPageFormat resolvePageFormat(InvoiceTemplateConfig tpl) {
    final mTop = tpl.marginTopMm * PdfPageFormat.mm;
    final mRight = tpl.marginRightMm * PdfPageFormat.mm;
    final mBottom = tpl.marginBottomMm * PdfPageFormat.mm;
    final mLeft = tpl.marginLeftMm * PdfPageFormat.mm;

    PdfPageFormat base;
    switch (tpl.pageSize) {
      case 'A5':
        base = PdfPageFormat.a5.copyWith(
          marginTop: mTop,
          marginRight: mRight,
          marginBottom: mBottom,
          marginLeft: mLeft,
        );
        break;
      case 'THERMAL_80MM':
        return const PdfPageFormat(
          80 * PdfPageFormat.mm,
          220 * PdfPageFormat.mm,
          marginAll: 4 * PdfPageFormat.mm,
        );
      case 'THERMAL_58MM':
        return const PdfPageFormat(
          58 * PdfPageFormat.mm,
          200 * PdfPageFormat.mm,
          marginAll: 3 * PdfPageFormat.mm,
        );
      case 'CUSTOM':
        base = PdfPageFormat(
          tpl.customWidthMm * PdfPageFormat.mm,
          tpl.customHeightMm * PdfPageFormat.mm,
          marginTop: mTop,
          marginRight: mRight,
          marginBottom: mBottom,
          marginLeft: mLeft,
        );
        break;
      default:
        base = PdfPageFormat.a4.copyWith(
          marginTop: mTop,
          marginRight: mRight,
          marginBottom: mBottom,
          marginLeft: mLeft,
        );
    }
    return tpl.orientation == 'LANDSCAPE' ? base.landscape : base;
  }

  static PdfColor _hexColor(String? hex, {int fallback = 0xFF0B2545}) {
    if (hex == null || hex.isEmpty) return PdfColor.fromInt(fallback);
    try {
      return PdfColor.fromHex(hex);
    } catch (_) {
      return PdfColor.fromInt(fallback);
    }
  }

  static pw.Alignment _alignFromStr(String align) {
    switch (align) {
      case 'CENTER':
        return pw.Alignment.center;
      case 'RIGHT':
        return pw.Alignment.centerRight;
      default:
        return pw.Alignment.centerLeft;
    }
  }

  static pw.TextAlign _textAlignFromStr(String align) {
    switch (align) {
      case 'CENTER':
        return pw.TextAlign.center;
      case 'RIGHT':
        return pw.TextAlign.right;
      default:
        return pw.TextAlign.left;
    }
  }

  static pw.TableBorder _tableBorder(InvoiceTemplateConfig tpl) {
    switch (tpl.tableBorderStyle) {
      case 'MINIMAL':
        return const pw.TableBorder(
          bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
          horizontalInside: pw.BorderSide(color: PdfColors.grey200, width: 0.4),
        );
      case 'HORIZONTAL':
        return const pw.TableBorder(
          top: pw.BorderSide(color: PdfColors.grey400, width: 0.6),
          bottom: pw.BorderSide(color: PdfColors.grey400, width: 0.6),
          horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
        );
      default:
        return pw.TableBorder.all(color: PdfColors.grey300, width: 0.6);
    }
  }

  static List<ProductColumnConfig> _effectiveColumns(
    InvoiceTemplateConfig tpl,
    InvoiceDraftModel invoice,
  ) {
    final isGstDoc = invoice.invoiceType == 'GST_TAX_INVOICE';
    final cols = tpl.resolvedColumns.where((c) {
      if (isGstDoc && (c.key == 'name' || c.key == 'qty' || c.key == 'rate' || c.key == 'total')) {
        return true;
      }
      if (c.key == 'hsn' && !tpl.showHsnSac) return false;
      if (c.key == 'disc' && !tpl.showDiscountColumn) return false;
      if ((c.key == 'cgst' || c.key == 'sgst' || c.key == 'igst') && !tpl.showProductTaxColumns) {
        return c.visible;
      }
      return c.visible;
    }).toList();

    if (cols.isEmpty) {
      return const [
        ProductColumnConfig(key: 'name', label: 'Item', order: 0, widthWeight: 3),
        ProductColumnConfig(key: 'qty', label: 'Qty', order: 1, widthWeight: 1, align: 'RIGHT'),
        ProductColumnConfig(key: 'rate', label: 'Rate', order: 2, widthWeight: 1.2, align: 'RIGHT'),
        ProductColumnConfig(key: 'total', label: 'Total', order: 3, widthWeight: 1.3, align: 'RIGHT'),
      ];
    }
    return cols;
  }

  static Future<Uint8List> buildPdf(
    InvoiceDraftModel invoice, {
    InvoiceTemplateConfig? overrideTemplate,
    Uint8List? logoBytes,
    Uint8List? signatureBytes,
    Uint8List? stampBytes,
  }) async {
    final tpl = overrideTemplate ?? InvoiceTemplateConfig.fromJson(invoice.templateSnapshot);
    final fonts = await _loadFonts(tpl.fontFamily);
    final pageFormat = resolvePageFormat(tpl);
    final isThermal = tpl.pageSize.startsWith('THERMAL');
    final primaryColor = _hexColor(tpl.primaryColorHex);
    final accentColor = _hexColor(tpl.accentColorHex, fallback: 0xFF1D63DC);
    final bgColor = _hexColor(tpl.backgroundColorHex, fallback: 0xFFFFFFFF);

    final resolvedLogo = logoBytes ?? await _readAssetBytes(tpl.logoLocalPath);
    final resolvedSig = signatureBytes ?? await _readAssetBytes(tpl.signatureLocalPath);
    final resolvedStamp = stampBytes ?? await _readAssetBytes(tpl.stampLocalPath);

    final doc = pw.Document(
      theme: pw.ThemeData.withFont(base: fonts.base, bold: fonts.bold),
    );

    final bizSnap = invoice.businessSnapshot ?? {};
    final custSnap = invoice.customerSnapshot ?? {};
    final sym = fonts.currency;
    String fmt(int paise) => MoneyUtils.formatPaise(paise, symbol: sym);

    if (isThermal) {
      doc.addPage(
        pw.MultiPage(
          pageFormat: pageFormat,
          build: (_) => _buildThermalBody(invoice, tpl, bizSnap, custSnap, fmt, resolvedLogo),
        ),
      );
      return doc.save();
    }

    final elements = tpl.resolvedElements;
    final headerEl = elements.where((e) => e.type == 'header').firstOrNull;
    final footerEl = elements.where((e) => e.type == 'footer').firstOrNull;

    final bodyWidgets = <pw.Widget>[];
    for (final el in elements) {
      if (!el.visible) continue;
      if (el.type == 'header' || el.type == 'footer') continue;

      pw.Widget? built;
      switch (el.type) {
        case 'customerInfo':
        case 'shippingInfo':
        case 'invoiceMeta':
          built = _buildPartyAndMetaBox(invoice, tpl, custSnap, el, fonts.sep);
          break;
        case 'productTable':
          built = _buildProductTable(invoice, tpl, primaryColor, fmt);
          break;
        case 'taxSummary':
          if (tpl.showTaxBreakdown && invoice.taxablePaise > 0) {
            built = _buildGstSummaryTable(invoice, tpl, primaryColor, fmt);
          }
          break;
        case 'totals':
        case 'paymentDetails':
        case 'upiQr':
          built = _buildTotalsAndPaymentRow(invoice, tpl, bizSnap, primaryColor, accentColor, fmt);
          break;
        case 'signature':
        case 'stamp':
          if (tpl.showSignature || tpl.showStamp) {
            built = _buildSignatureRow(tpl, bizSnap, el, resolvedSig, resolvedStamp);
          }
          break;
        case 'customText':
          built = _buildCustomTextBlock(el);
          break;
        case 'divider':
          built = pw.Divider(color: _hexColor(el.borderColorHex, fallback: 0xFFCBD5E1), thickness: el.borderWidth > 0 ? el.borderWidth : 0.8);
          break;
        case 'notesTerms':
          built = _buildNotesAndTermsBlock(invoice, tpl);
          break;
      }

      if (built != null) {
        bodyWidgets.add(
          pw.Padding(
            padding: pw.EdgeInsets.only(bottom: el.marginBottomPx > 0 ? el.marginBottomPx : tpl.sectionSpacingPx),
            child: built,
          ),
        );
      }
    }

    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: pageFormat,
          theme: pw.ThemeData.withFont(base: fonts.base, bold: fonts.bold),
          buildBackground: (_) => pw.FullPage(
            ignoreMargins: true,
            child: pw.Container(
              decoration: pw.BoxDecoration(
                color: bgColor,
                border: tpl.pageBorderWidth > 0
                    ? pw.Border.all(color: primaryColor, width: tpl.pageBorderWidth)
                    : null,
              ),
            ),
          ),
        ),
        header: (headerEl == null || headerEl.visible)
            ? (ctx) => _buildHeader(
                  invoice,
                  tpl,
                  bizSnap,
                  primaryColor,
                  accentColor,
                  resolvedLogo,
                  ctx.pageNumber,
                  fonts.sep,
                )
            : null,
        footer: (footerEl == null || footerEl.visible)
            ? (ctx) => pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 8),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(
                        child: pw.Text(
                          tpl.footerText,
                          textAlign: footerEl != null ? _textAlignFromStr(footerEl.align) : pw.TextAlign.left,
                          style: pw.TextStyle(fontSize: tpl.baseFontSize - 0.5, color: PdfColors.grey700),
                        ),
                      ),
                      if (tpl.showPageNumbers)
                        pw.Text(
                          'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
                          style: pw.TextStyle(fontSize: tpl.baseFontSize - 0.5, color: PdfColors.grey700),
                        ),
                    ],
                  ),
                )
            : null,
        build: (_) => bodyWidgets,
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildProductTable(
    InvoiceDraftModel invoice,
    InvoiceTemplateConfig tpl,
    PdfColor primaryColor,
    String Function(int) fmt,
  ) {
    final cols = _effectiveColumns(tpl, invoice);
    final headers = cols.map((c) => c.label).toList();
    final rows = <List<String>>[];

    for (var i = 0; i < invoice.items.length; i++) {
      final it = invoice.items[i];
      rows.add(cols.map((c) {
        switch (c.key) {
          case 'sr':
            return '${i + 1}';
          case 'name':
            return '${it.itemName}${it.sku != null && !cols.any((x) => x.key == 'sku' && x.visible) ? ' (${it.sku})' : ''}';
          case 'description':
            return it.description ?? '-';
          case 'sku':
            return it.sku ?? '-';
          case 'barcode':
            return it.sku ?? '-';
          case 'hsn':
            return it.hsnSac ?? '-';
          case 'qty':
            return '${it.quantity.toStringAsFixed(it.quantity % 1 == 0 ? 0 : 2)}${cols.any((x) => x.key == 'unit' && x.visible) ? '' : ' ${it.unitCode ?? ''}'}'.trim();
          case 'unit':
            return it.unitCode ?? 'PCS';
          case 'rate':
            return fmt(it.unitPricePaise);
          case 'disc':
            return fmt(it.discountPaise);
          case 'gst':
            return '${(it.gstRateBps / 100).toStringAsFixed(it.gstRateBps % 100 == 0 ? 0 : 1)}%';
          case 'taxable':
            return fmt(it.taxablePaise);
          case 'cgst':
            return fmt(it.cgstPaise);
          case 'sgst':
            return fmt(it.sgstPaise);
          case 'igst':
            return fmt(it.igstPaise);
          case 'total':
            return fmt(it.lineTotalPaise);
          default:
            return '-';
        }
      }).toList());
    }

    final colWidths = <int, pw.TableColumnWidth>{
      for (var i = 0; i < cols.length; i++) i: pw.FlexColumnWidth(cols[i].widthWeight),
    };
    final cellAligns = <int, pw.Alignment>{
      for (var i = 0; i < cols.length; i++) i: _alignFromStr(cols[i].align),
    };

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: rows,
      columnWidths: colWidths,
      cellAlignments: cellAligns,
      headerAlignment: pw.Alignment.centerLeft,
      headerStyle: pw.TextStyle(
        color: PdfColors.white,
        fontSize: tpl.baseFontSize - 0.5,
        fontWeight: pw.FontWeight.bold,
      ),
      headerDecoration: pw.BoxDecoration(color: primaryColor),
      cellStyle: pw.TextStyle(fontSize: tpl.baseFontSize - 0.5),
      cellPadding: pw.EdgeInsets.symmetric(horizontal: 4, vertical: tpl.tableRowPaddingPx),
      border: _tableBorder(tpl),
    );
  }

  static pw.Widget _buildTotalsAndPaymentRow(
    InvoiceDraftModel invoice,
    InvoiceTemplateConfig tpl,
    Map<String, dynamic> bizSnap,
    PdfColor primaryColor,
    PdfColor accentColor,
    String Function(int) fmt,
  ) {
    final upiId = bizSnap['upiId'] as String?;
    final upiAmount = (invoice.grandTotalPaise / 100).toStringAsFixed(2);
    final hasValidUpi = upiId != null && upiId.contains('@');
    final upiPayload = hasValidUpi
        ? 'upi://pay?pa=$upiId&pn=${Uri.encodeComponent((bizSnap['name'] as String?) ?? 'Merchant')}&am=$upiAmount&cu=INR&tn=${Uri.encodeComponent(invoice.displayNumber)}'
        : null;

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 3,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (tpl.showAmountInWords) ...[
                pw.Text('Amount in Words:',
                    style: pw.TextStyle(fontSize: tpl.baseFontSize - 0.5, fontWeight: pw.FontWeight.bold)),
                pw.Text(AmountInWords.convertInr(invoice.grandTotalPaise),
                    style: pw.TextStyle(fontSize: tpl.baseFontSize)),
                pw.SizedBox(height: 6),
              ],
              if (tpl.showBankDetails &&
                  ((bizSnap['bankName'] as String?)?.isNotEmpty == true || hasValidUpi)) ...[
                pw.Text('Bank & Payment Details:',
                    style: pw.TextStyle(fontSize: tpl.baseFontSize - 0.5, fontWeight: pw.FontWeight.bold, color: primaryColor)),
                if (bizSnap['bankName'] != null)
                  pw.Text(
                    '${bizSnap['bankName']} - A/C: ${bizSnap['bankAccountNumber'] ?? '-'} - IFSC: ${bizSnap['bankIfsc'] ?? '-'}',
                    style: pw.TextStyle(fontSize: tpl.baseFontSize - 1),
                  ),
                if (hasValidUpi)
                  pw.Text('UPI ID: $upiId', style: pw.TextStyle(fontSize: tpl.baseFontSize - 1)),
                if (tpl.paymentInstructions != null && tpl.paymentInstructions!.isNotEmpty)
                  pw.Text(tpl.paymentInstructions!, style: pw.TextStyle(fontSize: tpl.baseFontSize - 1, color: PdfColors.grey700)),
              ],
              _buildNotesAndTermsBlock(invoice, tpl),
            ],
          ),
        ),
        pw.SizedBox(width: 12),
        if (tpl.showUpiQr && upiPayload != null)
          pw.Container(
            margin: const pw.EdgeInsets.only(right: 10),
            padding: const pw.EdgeInsets.all(4),
            decoration: pw.BoxDecoration(border: pw.Border.all(color: accentColor, width: 0.7)),
            child: pw.Column(
              children: [
                pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(),
                  data: upiPayload,
                  width: 54,
                  height: 54,
                ),
                pw.SizedBox(height: 2),
                pw.Text('Scan UPI QR', style: const pw.TextStyle(fontSize: 7)),
              ],
            ),
          ),
        pw.Expanded(
          flex: 2,
          child: _buildTotalsBox(invoice, tpl, primaryColor, fmt),
        ),
      ],
    );
  }

  static pw.Widget _buildNotesAndTermsBlock(InvoiceDraftModel invoice, InvoiceTemplateConfig tpl) {
    final notesText = invoice.notes;
    final termsText = (invoice.terms != null && invoice.terms!.isNotEmpty) ? invoice.terms : tpl.customTerms;
    if ((notesText == null || notesText.isEmpty) &&
        (termsText == null || termsText.isEmpty) &&
        (tpl.returnPolicy == null || tpl.returnPolicy!.isEmpty)) {
      return pw.SizedBox.shrink();
    }
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (notesText != null && notesText.isNotEmpty) ...[
          pw.SizedBox(height: 4),
          pw.Text('Notes: $notesText', style: pw.TextStyle(fontSize: tpl.baseFontSize - 1)),
        ],
        if (termsText != null && termsText.isNotEmpty) ...[
          pw.SizedBox(height: 3),
          pw.Text('Terms: $termsText', style: pw.TextStyle(fontSize: tpl.baseFontSize - 1.5, color: PdfColors.grey700)),
        ],
        if (tpl.returnPolicy != null && tpl.returnPolicy!.isNotEmpty) ...[
          pw.SizedBox(height: 3),
          pw.Text('Return Policy: ${tpl.returnPolicy}', style: pw.TextStyle(fontSize: tpl.baseFontSize - 1.5, color: PdfColors.grey700)),
        ],
      ],
    );
  }

  static pw.Widget _buildSignatureRow(
    InvoiceTemplateConfig tpl,
    Map<String, dynamic> bizSnap,
    TemplateElementBlock el,
    Uint8List? sigBytes,
    Uint8List? stampBytes,
  ) {
    final mainAlign = el.align == 'LEFT'
        ? pw.MainAxisAlignment.start
        : (el.align == 'CENTER' ? pw.MainAxisAlignment.center : pw.MainAxisAlignment.end);
    return pw.Row(
      mainAxisAlignment: mainAlign,
      children: [
        if (tpl.showStamp && stampBytes != null)
          pw.Container(
            width: 52,
            height: 52,
            margin: const pw.EdgeInsets.only(right: 14),
            child: pw.Image(pw.MemoryImage(stampBytes)),
          ),
        if (tpl.showSignature)
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              if (sigBytes != null)
                pw.Container(
                  width: 90,
                  height: 32,
                  margin: const pw.EdgeInsets.only(bottom: 4),
                  child: pw.Image(pw.MemoryImage(sigBytes)),
                )
              else
                pw.SizedBox(height: 18),
              pw.Container(width: 130, height: 0.8, color: PdfColors.grey600),
              pw.SizedBox(height: 3),
              pw.Text('Authorized Signatory',
                  style: pw.TextStyle(fontSize: tpl.baseFontSize - 0.5, fontWeight: pw.FontWeight.bold)),
              pw.Text('For ${(bizSnap['name'] as String?) ?? 'Supplier'}',
                  style: pw.TextStyle(fontSize: tpl.baseFontSize - 1.5, color: PdfColors.grey700)),
            ],
          ),
      ],
    );
  }

  static pw.Widget _buildCustomTextBlock(TemplateElementBlock el) {
    final color = _hexColor(el.textColorHex, fallback: 0xFF0F172A);
    final bg = el.bgColorHex != null ? _hexColor(el.bgColorHex) : null;
    final bColor = _hexColor(el.borderColorHex, fallback: 0xFFCBD5E1);
    return pw.Container(
      width: double.infinity,
      padding: pw.EdgeInsets.all(el.paddingPx),
      decoration: pw.BoxDecoration(
        color: bg,
        border: el.borderWidth > 0 ? pw.Border.all(color: bColor, width: el.borderWidth) : null,
        borderRadius: pw.BorderRadius.circular(3),
      ),
      child: pw.Text(
        el.customText ?? el.label,
        textAlign: _textAlignFromStr(el.align),
        style: pw.TextStyle(
          fontSize: el.fontSize,
          fontWeight: el.fontWeight == 'BOLD' ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: color,
        ),
      ),
    );
  }

  static pw.Widget _buildHeader(
    InvoiceDraftModel invoice,
    InvoiceTemplateConfig tpl,
    Map<String, dynamic> bizSnap,
    PdfColor primaryColor,
    PdfColor accentColor,
    Uint8List? logoBytes,
    int pageNum,
    String sep,
  ) {
    final titleSize = tpl.baseFontSize * tpl.headingScale;
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 8),
      decoration: pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: primaryColor, width: 1.5)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            flex: 3,
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (tpl.showLogo && logoBytes != null)
                  pw.Container(
                    width: 44,
                    height: 44,
                    margin: const pw.EdgeInsets.only(right: 10),
                    child: pw.Image(pw.MemoryImage(logoBytes)),
                  ),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        (bizSnap['name'] as String?) ?? 'SmartBill Business',
                        style: pw.TextStyle(
                          fontSize: titleSize,
                          fontWeight: pw.FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      if (tpl.tagline != null && tpl.tagline!.isNotEmpty)
                        pw.Text(tpl.tagline!, style: pw.TextStyle(fontSize: tpl.baseFontSize - 1, color: accentColor)),
                      if (tpl.showGstin && bizSnap['gstin'] != null)
                        pw.Text('GSTIN: ${bizSnap['gstin']}', style: pw.TextStyle(fontSize: tpl.baseFontSize - 0.5)),
                      if (tpl.showBusinessAddress && (bizSnap['addressLine1'] != null || bizSnap['city'] != null))
                        pw.Text(
                          [
                            if (bizSnap['addressLine1'] != null) bizSnap['addressLine1'],
                            if (bizSnap['city'] != null) bizSnap['city'],
                            if (bizSnap['stateName'] != null) bizSnap['stateName'],
                          ].join(', '),
                          style: pw.TextStyle(fontSize: tpl.baseFontSize - 1, color: PdfColors.grey700),
                        ),
                      if ((tpl.showBusinessPhone && bizSnap['phone'] != null) ||
                          (tpl.showBusinessEmail && bizSnap['email'] != null))
                        pw.Text(
                          [
                            if (tpl.showBusinessPhone && bizSnap['phone'] != null) 'Ph: ${bizSnap['phone']}',
                            if (tpl.showBusinessEmail && bizSnap['email'] != null) '${bizSnap['email']}',
                            if (tpl.showBusinessWebsite && bizSnap['website'] != null) '${bizSnap['website']}',
                          ].join(sep),
                          style: pw.TextStyle(fontSize: tpl.baseFontSize - 1.5, color: PdfColors.grey700),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(width: 10),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                invoice.invoiceType.replaceAll('_', ' '),
                style: pw.TextStyle(fontSize: tpl.baseFontSize + 2.5, fontWeight: pw.FontWeight.bold, color: primaryColor),
              ),
              pw.Text(
                invoice.displayNumber,
                style: pw.TextStyle(fontSize: tpl.baseFontSize + 1, fontWeight: pw.FontWeight.bold),
              ),
              if (pageNum > 1)
                pw.Text('(Continued)', style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey600)),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildPartyAndMetaBox(
    InvoiceDraftModel invoice,
    InvoiceTemplateConfig tpl,
    Map<String, dynamic> custSnap,
    TemplateElementBlock el,
    String sep,
  ) {
    final fmtDate = DateFormat('dd MMM yyyy');
    final bg = el.bgColorHex != null ? _hexColor(el.bgColorHex) : PdfColors.grey100;
    return pw.Container(
      padding: pw.EdgeInsets.all(el.paddingPx > 0 ? el.paddingPx : 8),
      decoration: pw.BoxDecoration(
        color: bg,
        border: el.borderWidth > 0 ? pw.Border.all(color: _hexColor(el.borderColorHex), width: el.borderWidth) : null,
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('BILL TO', style: pw.TextStyle(fontSize: tpl.baseFontSize - 1.5, fontWeight: pw.FontWeight.bold)),
                pw.Text((custSnap['name'] as String?) ?? 'Walk-in Customer',
                    style: pw.TextStyle(fontSize: tpl.baseFontSize + 1, fontWeight: pw.FontWeight.bold)),
                if (tpl.showGstin && custSnap['gstin'] != null)
                  pw.Text('GSTIN: ${custSnap['gstin']}', style: pw.TextStyle(fontSize: tpl.baseFontSize - 1)),
                if (custSnap['phone'] != null || custSnap['city'] != null)
                  pw.Text(
                    [
                      if (custSnap['phone'] != null) 'Ph: ${custSnap['phone']}',
                      if (custSnap['city'] != null) '${custSnap['city']}',
                    ].join(sep),
                    style: pw.TextStyle(fontSize: tpl.baseFontSize - 1),
                  ),
                if (tpl.showShippingAddress && custSnap['shippingAddress'] != null)
                  pw.Text('Ship To: ${custSnap['shippingAddress']}',
                      style: pw.TextStyle(fontSize: tpl.baseFontSize - 1.5, color: PdfColors.grey700)),
              ],
            ),
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text('Date: ${fmtDate.format(invoice.issueDate)}', style: pw.TextStyle(fontSize: tpl.baseFontSize - 0.5)),
              if (invoice.dueDate != null)
                pw.Text('Due Date: ${fmtDate.format(invoice.dueDate!)}',
                    style: pw.TextStyle(fontSize: tpl.baseFontSize - 0.5)),
              if (invoice.placeOfSupplyState != null)
                pw.Text('Place of Supply: State ${invoice.placeOfSupplyState}',
                    style: pw.TextStyle(fontSize: tpl.baseFontSize - 0.5)),
              pw.Text('Status: ${invoice.status.replaceAll('_', ' ')}',
                  style: pw.TextStyle(fontSize: tpl.baseFontSize - 0.5, fontWeight: pw.FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildGstSummaryTable(
    InvoiceDraftModel invoice,
    InvoiceTemplateConfig tpl,
    PdfColor primaryColor,
    String Function(int) fmt,
  ) {
    final rows = <List<String>>[
      [
        invoice.isInterState ? 'IGST Total' : 'CGST + SGST Total',
        fmt(invoice.taxablePaise),
        if (!invoice.isInterState) fmt(invoice.cgstPaise),
        if (!invoice.isInterState) fmt(invoice.sgstPaise),
        if (invoice.isInterState) fmt(invoice.igstPaise),
        fmt(invoice.totalTaxPaise),
      ],
    ];
    final headers = <String>[
      'Tax Treatment',
      'Taxable',
      if (!invoice.isInterState) 'CGST',
      if (!invoice.isInterState) 'SGST',
      if (invoice.isInterState) 'IGST',
      'Total Tax',
    ];
    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: rows,
      headerStyle: pw.TextStyle(fontSize: tpl.baseFontSize - 1, fontWeight: pw.FontWeight.bold, color: primaryColor),
      cellStyle: pw.TextStyle(fontSize: tpl.baseFontSize - 1),
      border: _tableBorder(tpl),
    );
  }

  static pw.Widget _buildTotalsBox(
    InvoiceDraftModel invoice,
    InvoiceTemplateConfig tpl,
    PdfColor primaryColor,
    String Function(int) fmt,
  ) {
    pw.Widget row(String label, String val, {bool bold = false}) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 2),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(label,
                  style: pw.TextStyle(
                      fontSize: bold ? tpl.baseFontSize + 1 : tpl.baseFontSize - 0.5,
                      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
              pw.Text(val,
                  style: pw.TextStyle(
                      fontSize: bold ? tpl.baseFontSize + 1.5 : tpl.baseFontSize - 0.5,
                      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                      color: bold ? primaryColor : PdfColors.black)),
            ],
          ),
        );

    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)),
      child: pw.Column(
        children: [
          row('Subtotal', fmt(invoice.subtotalPaise)),
          if (invoice.itemDiscountPaise > 0) row('Item Discount', '-${fmt(invoice.itemDiscountPaise)}'),
          if (invoice.invoiceDiscountPaise > 0)
            row('Invoice Discount', '-${fmt(invoice.invoiceDiscountPaise)}'),
          row('Taxable Value', fmt(invoice.taxablePaise)),
          if (invoice.isInterState && invoice.igstPaise > 0)
            row('IGST', fmt(invoice.igstPaise))
          else ...[
            if (invoice.cgstPaise > 0) row('CGST', fmt(invoice.cgstPaise)),
            if (invoice.sgstPaise > 0) row('SGST', fmt(invoice.sgstPaise)),
          ],
          if (invoice.shippingPaise > 0) row('Shipping', fmt(invoice.shippingPaise)),
          if (invoice.otherChargesPaise > 0) row('Other Charges', fmt(invoice.otherChargesPaise)),
          if (invoice.roundOffPaise != 0) row('Round Off', fmt(invoice.roundOffPaise)),
          pw.Divider(height: 6),
          row('Grand Total', fmt(invoice.grandTotalPaise), bold: true),
          if (invoice.paidPaise > 0) row('Paid', fmt(invoice.paidPaise)),
          row('Balance Due', fmt(invoice.balancePaise), bold: true),
        ],
      ),
    );
  }

  static List<pw.Widget> _buildThermalBody(
    InvoiceDraftModel invoice,
    InvoiceTemplateConfig tpl,
    Map<String, dynamic> bizSnap,
    Map<String, dynamic> custSnap,
    String Function(int) fmt,
    Uint8List? logoBytes,
  ) {
    final fs = tpl.baseFontSize.clamp(6.5, 9.0);
    return [
      if (tpl.showLogo && logoBytes != null)
        pw.Center(
          child: pw.Container(
            width: 34,
            height: 34,
            margin: const pw.EdgeInsets.only(bottom: 4),
            child: pw.Image(pw.MemoryImage(logoBytes)),
          ),
        ),
      pw.Center(
        child: pw.Text((bizSnap['name'] as String?) ?? 'SmartBill Store',
            style: pw.TextStyle(fontSize: fs + 2.5, fontWeight: pw.FontWeight.bold)),
      ),
      if (tpl.showGstin && bizSnap['gstin'] != null)
        pw.Center(child: pw.Text('GSTIN: ${bizSnap['gstin']}', style: pw.TextStyle(fontSize: fs - 1))),
      pw.Divider(),
      pw.Text('${invoice.invoiceType.replaceAll('_', ' ')}: ${invoice.displayNumber}',
          style: pw.TextStyle(fontSize: fs, fontWeight: pw.FontWeight.bold)),
      pw.Text('Customer: ${(custSnap['name'] as String?) ?? 'Walk-in'}',
          style: pw.TextStyle(fontSize: fs - 0.5)),
      pw.Divider(),
      for (final it in invoice.items)
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 2),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Text('${it.itemName} (${it.quantity} x ${fmt(it.unitPricePaise)})',
                    style: pw.TextStyle(fontSize: fs - 1)),
              ),
              pw.Text(fmt(it.lineTotalPaise), style: pw.TextStyle(fontSize: fs - 1)),
            ],
          ),
        ),
      pw.Divider(),
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('TOTAL', style: pw.TextStyle(fontSize: fs + 1.5, fontWeight: pw.FontWeight.bold)),
          pw.Text(fmt(invoice.grandTotalPaise),
              style: pw.TextStyle(fontSize: fs + 1.5, fontWeight: pw.FontWeight.bold)),
        ],
      ),
      if (tpl.showAmountInWords)
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 4),
          child: pw.Text(AmountInWords.convertInr(invoice.grandTotalPaise),
              style: pw.TextStyle(fontSize: fs - 1.5)),
        ),
      pw.SizedBox(height: 6),
      pw.Center(child: pw.Text(tpl.footerText, style: pw.TextStyle(fontSize: fs - 1))),
    ];
  }

  static Future<File> savePdfLocally(
    InvoiceDraftModel invoice, {
    InvoiceTemplateConfig? template,
  }) async {
    final bytes = await buildPdf(invoice, overrideTemplate: template);
    final dir = await getApplicationDocumentsDirectory();
    final safeNum = invoice.displayNumber.replaceAll(RegExp(r'[^A-Za-z0-9\-_]'), '_');
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final file = File(p.join(dir.path, '${safeNum}_$stamp.pdf'));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  static Future<void> printInvoice(
    InvoiceDraftModel invoice, {
    InvoiceTemplateConfig? template,
  }) async {
    final tpl = template ?? InvoiceTemplateConfig.fromJson(invoice.templateSnapshot);
    await Printing.layoutPdf(
      name: invoice.displayNumber,
      format: resolvePageFormat(tpl),
      onLayout: (_) => buildPdf(invoice, overrideTemplate: tpl),
    );
  }

  static Future<void> shareInvoicePdf(
    InvoiceDraftModel invoice, {
    InvoiceTemplateConfig? template,
  }) async {
    final bytes = await buildPdf(invoice, overrideTemplate: template);
    final safeNum = invoice.displayNumber.replaceAll(RegExp(r'[^A-Za-z0-9\-_]'), '_');
    await Printing.sharePdf(bytes: bytes, filename: '$safeNum.pdf');
  }
}
