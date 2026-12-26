import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_utils.dart';
import '../../business/presentation/business_controller.dart';
import '../../products/domain/product_models.dart';
import '../domain/barcode_utils.dart';
import 'barcode_preview_widget.dart';

class BarcodeGeneratorScreen extends ConsumerStatefulWidget {
  const BarcodeGeneratorScreen({super.key, this.product});

  final ProductModel? product;

  @override
  ConsumerState<BarcodeGeneratorScreen> createState() => _BarcodeGeneratorScreenState();
}

class _BarcodeGeneratorScreenState extends ConsumerState<BarcodeGeneratorScreen> {
  late final TextEditingController _codeCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _skuCtrl;

  String _format = 'CODE128';
  String _labelSize = 'THERMAL_50X25';
  int _copies = 1;
  bool _showName = true;
  bool _showPrice = true;
  bool _showSku = true;
  bool _showBusiness = true;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    final initialCode = p?.primaryBarcode ??
        BarcodeUtils.generateInternalCode128(
          prefix: ref.read(businessControllerProvider).activeBusiness?.invoicePrefix ?? 'SB',
        );
    _codeCtrl = TextEditingController(text: initialCode);
    _nameCtrl = TextEditingController(text: p?.name ?? 'Sample Product');
    _priceCtrl = TextEditingController(
      text: p != null ? MoneyUtils.formatPaise(p.sellingPricePaise) : '₹199.00',
    );
    _skuCtrl = TextEditingController(text: p?.sku ?? '');
    _format = BarcodeUtils.detectFormat(initialCode);
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _skuCtrl.dispose();
    super.dispose();
  }

  Future<Uint8List> _buildLabelPdf() async {
    final doc = pw.Document();
    final bizName = ref.read(businessControllerProvider).activeBusiness?.name ?? '';
    final code = _codeCtrl.text.trim();
    final bc = BarcodeUtils.resolveBarcodeEncoder(_format, code);

    pw.Widget buildSingleLabel(double w, double h) {
      return pw.Container(
        width: w,
        height: h,
        padding: const pw.EdgeInsets.all(4),
        decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.4, color: PdfColors.grey400)),
        child: pw.Column(
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: [
            if (_showBusiness && bizName.isNotEmpty)
              pw.Text(bizName,
                  maxLines: 1,
                  style: const pw.TextStyle(fontSize: 6.5, fontWeight: pw.FontWeight.bold)),
            if (_showName)
              pw.Text(_nameCtrl.text.trim(),
                  maxLines: 1, style: const pw.TextStyle(fontSize: 7.5)),
            pw.SizedBox(height: 2),
            pw.BarcodeWidget(
              barcode: bc,
              data: code,
              width: w - 12,
              height: h * 0.46,
              drawText: _format != 'QR',
            ),
            pw.SizedBox(height: 2),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                if (_showSku && _skuCtrl.text.trim().isNotEmpty)
                  pw.Text('SKU: ${_skuCtrl.text.trim()}', style: const pw.TextStyle(fontSize: 6)),
                if (_showPrice)
                  pw.Text(_priceCtrl.text.trim(),
                      style: const pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold)),
              ],
            ),
          ],
        ),
      );
    }

    if (_labelSize == 'A4_GRID') {
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(16),
          build: (_) => [
            pw.Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                _copies,
                (_) => buildSingleLabel(50 * PdfPageFormat.mm, 28 * PdfPageFormat.mm),
              ),
            ),
          ],
        ),
      );
    } else {
      final fmt = _labelSize == 'THERMAL_38X25'
          ? const PdfPageFormat(38 * PdfPageFormat.mm, 25 * PdfPageFormat.mm)
          : const PdfPageFormat(50 * PdfPageFormat.mm, 25 * PdfPageFormat.mm);
      for (var i = 0; i < _copies; i++) {
        doc.addPage(
          pw.Page(
            pageFormat: fmt,
            margin: pw.EdgeInsets.zero,
            build: (_) => buildSingleLabel(fmt.width, fmt.height),
          ),
        );
      }
    }

    return doc.save();
  }

  @override
  Widget build(BuildContext context) {
    final bizName = ref.watch(businessControllerProvider).activeBusiness?.name ?? '';

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(title: const Text('Barcode & Label Generator')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  if (_showBusiness && bizName.isNotEmpty)
                    Text(bizName,
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                  if (_showName)
                    Text(_nameCtrl.text, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  BarcodePreviewWidget(
                    data: _codeCtrl.text,
                    format: _format,
                    width: _format == 'QR' ? 120 : 240,
                    height: _format == 'QR' ? 120 : 84,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_showSku && _skuCtrl.text.isNotEmpty)
                        Text('SKU: ${_skuCtrl.text}   ', style: const TextStyle(fontSize: 11.5)),
                      if (_showPrice)
                        Text(_priceCtrl.text,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _codeCtrl,
                          decoration: const InputDecoration(labelText: 'Barcode Value *'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: 'Generate Code 128',
                        icon: const Icon(Icons.auto_awesome_rounded),
                        onPressed: () {
                          final gen = BarcodeUtils.generateInternalCode128(
                            prefix: ref
                                    .read(businessControllerProvider)
                                    .activeBusiness
                                    ?.invoicePrefix ??
                                'SB',
                          );
                          setState(() {
                            _codeCtrl.text = gen;
                            _format = 'CODE128';
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: _format,
                          decoration: const InputDecoration(labelText: 'Format'),
                          items: const [
                            DropdownMenuItem(
                              value: 'CODE128',
                              child: Text('Code 128', overflow: TextOverflow.ellipsis),
                            ),
                            DropdownMenuItem(
                              value: 'EAN13',
                              child: Text('EAN-13 (13 digits)', overflow: TextOverflow.ellipsis),
                            ),
                            DropdownMenuItem(
                              value: 'QR',
                              child: Text('QR Code', overflow: TextOverflow.ellipsis),
                            ),
                          ],
                          onChanged: (v) => setState(() => _format = v ?? 'CODE128'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: _labelSize,
                          decoration: const InputDecoration(labelText: 'Label Size'),
                          items: const [
                            DropdownMenuItem(
                              value: 'THERMAL_50X25',
                              child: Text('50×25 mm Thermal', overflow: TextOverflow.ellipsis),
                            ),
                            DropdownMenuItem(
                              value: 'THERMAL_38X25',
                              child: Text('38×25 mm Thermal', overflow: TextOverflow.ellipsis),
                            ),
                            DropdownMenuItem(
                              value: 'A4_GRID',
                              child: Text('A4 Sheet Grid', overflow: TextOverflow.ellipsis),
                            ),
                          ],
                          onChanged: (v) => setState(() => _labelSize = v ?? 'THERMAL_50X25'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Label Product Name'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _priceCtrl,
                          decoration: const InputDecoration(labelText: 'Price Text'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          isExpanded: true,
                          initialValue: _copies,
                          decoration: const InputDecoration(labelText: 'Copies'),
                          items: [1, 2, 5, 10, 20, 30]
                              .map((n) => DropdownMenuItem(
                                    value: n,
                                    child: Text('$n Labels', overflow: TextOverflow.ellipsis),
                                  ))
                              .toList(),
                          onChanged: (v) => setState(() => _copies = v ?? 1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('Business'),
                        selected: _showBusiness,
                        onSelected: (v) => setState(() => _showBusiness = v),
                      ),
                      FilterChip(
                        label: const Text('Name'),
                        selected: _showName,
                        onSelected: (v) => setState(() => _showName = v),
                      ),
                      FilterChip(
                        label: const Text('Price'),
                        selected: _showPrice,
                        onSelected: (v) => setState(() => _showPrice = v),
                      ),
                      FilterChip(
                        label: const Text('SKU'),
                        selected: _showSku,
                        onSelected: (v) => setState(() => _showSku = v),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final bytes = await _buildLabelPdf();
                    await Printing.sharePdf(bytes: bytes, filename: 'barcode-labels.pdf');
                  },
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Download / Share PDF'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await Printing.layoutPdf(onLayout: (_) => _buildLabelPdf());
                  },
                  icon: const Icon(Icons.print_rounded),
                  label: const Text('Print Labels'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
