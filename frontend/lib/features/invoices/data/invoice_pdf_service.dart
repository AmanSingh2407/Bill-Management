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

  static Future<({pw.Font base, pw.Font bold, String currency, String sep})> _loadFonts() async {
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

  static PdfPageFormat resolvePageFormat(InvoiceTemplateConfig tpl) {
    PdfPageFormat base;
    switch (tpl.pageSize) {
      case 'A5':
        base = PdfPageFormat.a5;
        break;
      case 'THERMAL_80MM':
        return const PdfPageFormat(80 * PdfPageFormat.mm, 220 * PdfPageFormat.mm,
            marginAll: 4 * PdfPageFormat.mm);
      case 'THERMAL_58MM':
        return const PdfPageFormat(58 * PdfPageFormat.mm, 200 * PdfPageFormat.mm,
            marginAll: 3 * PdfPageFormat.mm);
      case 'CUSTOM':
        base = PdfPageFormat(
          tpl.customWidthMm * PdfPageFormat.mm,
          tpl.customHeightMm * PdfPageFormat.mm,
          marginAll: 10 * PdfPageFormat.mm,
        );
        break;
      default:
        base = PdfPageFormat.a4;
    }
    return tpl.orientation == 'LANDSCAPE' ? base.landscape : base;
  }

  static PdfColor _hexColor(String hex) {
    try {
      return PdfColor.fromHex(hex);
    } catch (_) {
      return const PdfColor.fromInt(0xFF0B2545);
    }
  }

  static Future<Uint8List> buildPdf(
    InvoiceDraftModel invoice, {
    InvoiceTemplateConfig? overrideTemplate,
    Uint8List? logoBytes,
  }) async {
    final tpl = overrideTemplate ?? InvoiceTemplateConfig.fromJson(invoice.templateSnapshot);
    final fonts = await _loadFonts();
    final pageFormat = resolvePageFormat(tpl);
    final isThermal = tpl.pageSize.startsWith('THERMAL');
    final primaryColor = _hexColor(tpl.primaryColorHex);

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
          build: (_) => _buildThermalBody(invoice, tpl, bizSnap, custSnap, fmt),
        ),
      );
      return doc.save();
    }

    final tableHeaders = <String>[
      '#',
      'Item Description',
      if (tpl.showHsnSac) 'HSN/SAC',
      'Qty',
      'Rate',
      if (tpl.showDiscountColumn) 'Disc',
      'GST%',
      'Total',
    ];

    final tableRows = <List<String>>[
      for (var i = 0; i < invoice.items.length; i++)
        [
          '${i + 1}',
          '${invoice.items[i].itemName}${invoice.items[i].sku != null ? '\nSKU: ${invoice.items[i].sku}' : ''}',
          if (tpl.showHsnSac) invoice.items[i].hsnSac ?? '-',
          '${invoice.items[i].quantity.toStringAsFixed(invoice.items[i].quantity % 1 == 0 ? 0 : 2)} ${invoice.items[i].unitCode ?? ''}'.trim(),
          fmt(invoice.items[i].unitPricePaise),
          if (tpl.showDiscountColumn) fmt(invoice.items[i].discountPaise),
          '${(invoice.items[i].gstRateBps / 100).toStringAsFixed(invoice.items[i].gstRateBps % 100 == 0 ? 0 : 1)}%',
          fmt(invoice.items[i].lineTotalPaise),
        ],
    ];

    final upiId = bizSnap['upiId'] as String?;
    final upiAmount = (invoice.grandTotalPaise / 100).toStringAsFixed(2);
    final upiPayload = (upiId != null && upiId.isNotEmpty)
        ? 'upi://pay?pa=$upiId&pn=${Uri.encodeComponent((bizSnap['name'] as String?) ?? 'Merchant')}&am=$upiAmount&cu=INR&tn=${Uri.encodeComponent(invoice.displayNumber)}'
        : null;

    doc.addPage(
      pw.MultiPage(
        pageFormat: pageFormat,
        margin: const pw.EdgeInsets.all(24),
        header: (ctx) => _buildHeader(invoice, tpl, bizSnap, primaryColor, logoBytes, ctx.pageNumber),
        footer: (ctx) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 8),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(tpl.footerText, style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700)),
              pw.Text('Page ${ctx.pageNumber} of ${ctx.pagesCount}',
                  style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700)),
            ],
          ),
        ),
        build: (_) => [
          pw.SizedBox(height: 10),
          _buildPartyAndMetaBox(invoice, custSnap),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: tableHeaders,
            data: tableRows,
            headerStyle: pw.TextStyle(color: PdfColors.white, fontSize: 8.5, fontWeight: pw.FontWeight.bold),
            headerDecoration: pw.BoxDecoration(color: primaryColor),
            cellStyle: const pw.TextStyle(fontSize: 8.5),
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
            headerAlignment: pw.Alignment.centerLeft,
          ),
          pw.SizedBox(height: 12),
          if (tpl.showTaxBreakdown && invoice.taxablePaise > 0) ...[
            _buildGstSummaryTable(invoice, fmt),
            pw.SizedBox(height: 10),
          ],
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                flex: 3,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    if (tpl.showAmountInWords) ...[
                      pw.Text('Amount in Words:',
                          style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold)),
                      pw.Text(AmountInWords.convertInr(invoice.grandTotalPaise),
                          style: const pw.TextStyle(fontSize: 9)),
                      pw.SizedBox(height: 8),
                    ],
                    if (tpl.showBankDetails &&
                        ((bizSnap['bankName'] as String?)?.isNotEmpty == true ||
                            (upiId != null && upiId.isNotEmpty))) ...[
                      pw.Text('Bank & Payment Details:',
                          style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold)),
                      if (bizSnap['bankName'] != null)
                        pw.Text(
                          '${bizSnap['bankName']}${fonts.sep}A/C: ${bizSnap['bankAccountNumber'] ?? '-'}${fonts.sep}IFSC: ${bizSnap['bankIfsc'] ?? '-'}',
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                      if (upiId != null && upiId.isNotEmpty)
                        pw.Text('UPI ID: $upiId', style: const pw.TextStyle(fontSize: 8)),
                    ],
                    if (invoice.notes != null && invoice.notes!.isNotEmpty) ...[
                      pw.SizedBox(height: 6),
                      pw.Text('Notes: ${invoice.notes}', style: const pw.TextStyle(fontSize: 8)),
                    ],
                    if (invoice.terms != null && invoice.terms!.isNotEmpty) ...[
                      pw.SizedBox(height: 4),
                      pw.Text('Terms: ${invoice.terms}',
                          style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey700)),
                    ],
                  ],
                ),
              ),
              pw.SizedBox(width: 14),
              if (tpl.showUpiQr && upiPayload != null)
                pw.Container(
                  margin: const pw.EdgeInsets.only(right: 12),
                  padding: const pw.EdgeInsets.all(4),
                  decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)),
                  child: pw.Column(
                    children: [
                      pw.BarcodeWidget(
                        barcode: pw.Barcode.qrCode(),
                        data: upiPayload,
                        width: 56,
                        height: 56,
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text('Scan UPI QR', style: const pw.TextStyle(fontSize: 7)),
                    ],
                  ),
                ),
              pw.Expanded(
                flex: 2,
                child: _buildTotalsBox(invoice, primaryColor, fmt),
              ),
            ],
          ),
          if (tpl.showSignature) ...[
            pw.SizedBox(height: 24),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.end,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Container(width: 130, height: 0.8, color: PdfColors.grey600),
                    pw.SizedBox(height: 4),
                    pw.Text('Authorized Signatory',
                        style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold)),
                    pw.Text('For ${(bizSnap['name'] as String?) ?? 'Supplier'}',
                        style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey700)),
                  ],
                ),
              ],
            ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildHeader(
    InvoiceDraftModel invoice,
    InvoiceTemplateConfig tpl,
    Map<String, dynamic> bizSnap,
    PdfColor primaryColor,
    Uint8List? logoBytes,
    int pageNum,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 8),
      decoration: pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: primaryColor, width: 1.4)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (tpl.showLogo && logoBytes != null)
                pw.Container(
                  width: 40,
                  height: 40,
                  margin: const pw.EdgeInsets.only(right: 10),
                  child: pw.Image(pw.MemoryImage(logoBytes)),
                ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    (bizSnap['name'] as String?) ?? 'SmartBill Business',
                    style: pw.TextStyle(
                        fontSize: 15, fontWeight: pw.FontWeight.bold, color: primaryColor),
                  ),
                  if (tpl.showGstin && bizSnap['gstin'] != null)
                    pw.Text('GSTIN: ${bizSnap['gstin']}', style: const pw.TextStyle(fontSize: 8.5)),
                  if (tpl.showBusinessAddress && bizSnap['city'] != null)
                    pw.Text(
                      [
                        if (bizSnap['addressLine1'] != null) bizSnap['addressLine1'],
                        bizSnap['city'],
                        if (bizSnap['stateName'] != null) bizSnap['stateName'],
                      ].join(', '),
                      style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
                    ),
                ],
              ),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                invoice.invoiceType.replaceAll('_', ' '),
                style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: primaryColor),
              ),
              pw.Text(
                invoice.displayNumber,
                style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
              ),
              if (pageNum > 1)
                pw.Text('(Continued)', style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey600)),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildPartyAndMetaBox(InvoiceDraftModel invoice, Map<String, dynamic> custSnap) {
    final fmtDate = DateFormat('dd MMM yyyy');
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('BILL TO', style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold)),
                pw.Text((custSnap['name'] as String?) ?? 'Walk-in Customer',
                    style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                if (custSnap['gstin'] != null)
                  pw.Text('GSTIN: ${custSnap['gstin']}', style: const pw.TextStyle(fontSize: 8)),
                if (custSnap['phone'] != null)
                  pw.Text('Phone: ${custSnap['phone']}', style: const pw.TextStyle(fontSize: 8)),
                if (custSnap['city'] != null)
                  pw.Text('City: ${custSnap['city']}', style: const pw.TextStyle(fontSize: 8)),
              ],
            ),
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text('Date: ${fmtDate.format(invoice.issueDate)}', style: const pw.TextStyle(fontSize: 8.5)),
              if (invoice.dueDate != null)
                pw.Text('Due Date: ${fmtDate.format(invoice.dueDate!)}',
                    style: const pw.TextStyle(fontSize: 8.5)),
              if (invoice.placeOfSupplyState != null)
                pw.Text('Place of Supply: State ${invoice.placeOfSupplyState}',
                    style: const pw.TextStyle(fontSize: 8.5)),
              pw.Text('Status: ${invoice.status.replaceAll('_', ' ')}',
                  style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildGstSummaryTable(
    InvoiceDraftModel invoice,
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
      headerStyle: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
      cellStyle: const pw.TextStyle(fontSize: 8),
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
    );
  }

  static pw.Widget _buildTotalsBox(
    InvoiceDraftModel invoice,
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
                      fontSize: bold ? 10 : 8.5,
                      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
              pw.Text(val,
                  style: pw.TextStyle(
                      fontSize: bold ? 10.5 : 8.5,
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
  ) {
    return [
      pw.Center(
        child: pw.Text((bizSnap['name'] as String?) ?? 'SmartBill Store',
            style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
      ),
      if (bizSnap['gstin'] != null)
        pw.Center(child: pw.Text('GSTIN: ${bizSnap['gstin']}', style: const pw.TextStyle(fontSize: 7.5))),
      pw.Divider(),
      pw.Text('${invoice.invoiceType.replaceAll('_', ' ')}: ${invoice.displayNumber}',
          style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold)),
      pw.Text('Customer: ${(custSnap['name'] as String?) ?? 'Walk-in'}',
          style: const pw.TextStyle(fontSize: 8)),
      pw.Divider(),
      for (final it in invoice.items)
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 2),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Text('${it.itemName} (${it.quantity} x ${fmt(it.unitPricePaise)})',
                    style: const pw.TextStyle(fontSize: 7.5)),
              ),
              pw.Text(fmt(it.lineTotalPaise), style: const pw.TextStyle(fontSize: 7.5)),
            ],
          ),
        ),
      pw.Divider(),
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('TOTAL', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
          pw.Text(fmt(invoice.grandTotalPaise),
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
        ],
      ),
      if (tpl.showAmountInWords)
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 4),
          child: pw.Text(AmountInWords.convertInr(invoice.grandTotalPaise),
              style: const pw.TextStyle(fontSize: 7)),
        ),
      pw.SizedBox(height: 6),
      pw.Center(child: pw.Text(tpl.footerText, style: const pw.TextStyle(fontSize: 7.5))),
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
