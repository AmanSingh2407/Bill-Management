import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../../../core/theme/app_theme.dart';
import '../data/invoice_pdf_service.dart';
import '../domain/invoice_models.dart';
import '../domain/invoice_template_config.dart';

class InvoicePdfViewerScreen extends StatefulWidget {
  const InvoicePdfViewerScreen({super.key, required this.invoice});

  final InvoiceDraftModel invoice;

  @override
  State<InvoicePdfViewerScreen> createState() => _InvoicePdfViewerScreenState();
}

class _InvoicePdfViewerScreenState extends State<InvoicePdfViewerScreen> {
  late InvoiceTemplateConfig _template;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _template = InvoiceTemplateConfig.fromJson(widget.invoice.templateSnapshot);
  }

  Future<void> _saveLocally() async {
    setState(() => _busy = true);
    try {
      final file = await InvoicePdfService.savePdfLocally(widget.invoice, template: _template);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF saved: ${file.path}')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _print() async {
    setState(() => _busy = true);
    try {
      await InvoicePdfService.printInvoice(widget.invoice, template: _template);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Print error: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      await InvoicePdfService.shareInvoicePdf(widget.invoice, template: _template);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Share error: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pageFormat = InvoicePdfService.resolvePageFormat(_template);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: Text('PDF • ${widget.invoice.displayNumber}'),
        actions: [
          IconButton(
            tooltip: 'Save PDF Locally',
            icon: const Icon(Icons.download_rounded),
            onPressed: _busy ? null : _saveLocally,
          ),
          IconButton(
            tooltip: 'Print',
            icon: const Icon(Icons.print_rounded),
            onPressed: _busy ? null : _print,
          ),
          IconButton(
            tooltip: 'Share (WhatsApp / Email)',
            icon: const Icon(Icons.share_rounded),
            onPressed: _busy ? null : _share,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.surfaceWhite,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final size in const [
                    ('A4', 'A4'),
                    ('A5', 'A5'),
                    ('THERMAL_80MM', '80mm'),
                    ('THERMAL_58MM', '58mm'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(size.$2),
                        selected: _template.pageSize == size.$1,
                        onSelected: (_) => setState(
                          () => _template = _template.copyWith(pageSize: size.$1),
                        ),
                      ),
                    ),
                  if (!_template.pageSize.startsWith('THERMAL'))
                    FilterChip(
                      label: Text(
                        _template.orientation == 'LANDSCAPE' ? 'Landscape' : 'Portrait',
                      ),
                      selected: _template.orientation == 'LANDSCAPE',
                      onSelected: (v) => setState(
                        () => _template =
                            _template.copyWith(orientation: v ? 'LANDSCAPE' : 'PORTRAIT'),
                      ),
                    ),
                  const SizedBox(width: 6),
                  FilterChip(
                    label: const Text('UPI QR'),
                    selected: _template.showUpiQr,
                    onSelected: (v) =>
                        setState(() => _template = _template.copyWith(showUpiQr: v)),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: PdfPreview(
              key: ValueKey('${_template.pageSize}-${_template.orientation}-${_template.showUpiQr}'),
              initialPageFormat: pageFormat,
              canChangePageFormat: false,
              canChangeOrientation: false,
              allowPrinting: true,
              allowSharing: true,
              build: (_) => InvoicePdfService.buildPdf(
                widget.invoice,
                overrideTemplate: _template,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
