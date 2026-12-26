import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/amount_in_words.dart';
import '../../../core/utils/money_utils.dart';
import '../../barcode/presentation/barcode_scanner_screen.dart';
import '../../business/presentation/business_controller.dart';
import '../../customers/data/customer_repository.dart';
import '../../customers/domain/customer_models.dart';
import '../../customers/presentation/customers_screen.dart';
import '../../gst/domain/gst_engine.dart';
import '../../products/domain/product_models.dart';
import '../../products/presentation/product_form_screen.dart';
import '../../products/presentation/products_screen.dart';
import '../../templates/data/template_repository.dart';
import '../../templates/presentation/templates_gallery_screen.dart';
import '../data/invoice_repository.dart';
import '../domain/invoice_models.dart';
import '../domain/invoice_template_config.dart';
import 'invoice_detail_screen.dart';
import 'invoice_pdf_viewer_screen.dart';
import 'invoice_preview_screen.dart';
import 'invoices_controller.dart';
import 'payments_screen.dart';

class InvoicePrepScreen extends ConsumerStatefulWidget {
  const InvoicePrepScreen({
    super.key,
    this.existingInvoiceId,
    this.initialType = 'GST_TAX_INVOICE',
  });

  final String? existingInvoiceId;
  final String initialType;

  @override
  ConsumerState<InvoicePrepScreen> createState() => _InvoicePrepScreenState();
}

class _InvoicePrepScreenState extends ConsumerState<InvoicePrepScreen> {
  final _notesCtrl = TextEditingController();
  final _termsCtrl = TextEditingController();
  final _discountCtrl = TextEditingController(text: '0');
  final _shippingCtrl = TextEditingController(text: '0');
  final _otherChargesCtrl = TextEditingController(text: '0');

  String _invoiceType = 'GST_TAX_INVOICE';
  CustomerModel? _customer;
  String? _placeOfSupplyState;
  bool _isInterState = false;
  bool _isReverseCharge = false;
  bool _isTaxInclusive = false;
  String _invoiceDiscountType = 'AMOUNT';
  DateTime? _dueDate;
  DateTime? _validityDate;
  List<InvoiceItemDraft> _items = [];
  InvoiceDraftModel? _existingDraft;
  InvoiceTemplateConfig? _selectedTemplate;
  bool _loading = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _invoiceType = widget.initialType;
    final biz = ref.read(businessControllerProvider).activeBusiness;
    _placeOfSupplyState = biz?.stateCode;
    if (widget.existingInvoiceId != null) {
      Future.microtask(_loadExisting);
    } else if (biz != null) {
      Future.microtask(() async {
        final def = await ref.read(templateRepositoryProvider).getDefaultTemplate(biz.id);
        if (mounted) setState(() => _selectedTemplate = def);
      });
    }
  }

  Future<void> _loadExisting() async {
    final bizId = ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null || widget.existingInvoiceId == null) return;
    setState(() => _loading = true);
    final draft = await ref
        .read(invoiceRepositoryProvider)
        .getInvoiceById(bizId, widget.existingInvoiceId!);
    if (!mounted) return;
    if (draft != null) {
      CustomerModel? cust;
      if (draft.customerId != null) {
        try {
          cust = await ref
              .read(customerRepositoryProvider)
              .getCustomerDetail(bizId, draft.customerId!);
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() {
        _existingDraft = draft;
        _invoiceType = draft.invoiceType;
        _customer = cust;
        _selectedTemplate = draft.templateSnapshot != null
            ? InvoiceTemplateConfig.fromJson(draft.templateSnapshot)
            : null;
        _placeOfSupplyState = draft.placeOfSupplyState;
        _isInterState = draft.isInterState;
        _isReverseCharge = draft.isReverseCharge;
        _isTaxInclusive = draft.isTaxInclusive;
        _invoiceDiscountType = draft.discountType;
        _dueDate = draft.dueDate;
        _validityDate = draft.validityDate;
        _items = [...draft.items];
        _notesCtrl.text = draft.notes ?? '';
        _termsCtrl.text = draft.terms ?? '';
        _discountCtrl.text = draft.discountType == 'PERCENTAGE'
            ? (draft.discountValue / 100).toStringAsFixed(draft.discountValue % 100 == 0 ? 0 : 2)
            : (draft.invoiceDiscountPaise / 100).toStringAsFixed(0);
        _shippingCtrl.text = (draft.shippingPaise / 100).toStringAsFixed(0);
        _otherChargesCtrl.text = (draft.otherChargesPaise / 100).toStringAsFixed(0);
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    _termsCtrl.dispose();
    _discountCtrl.dispose();
    _shippingCtrl.dispose();
    _otherChargesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickCustomer() async {
    final selected = await Navigator.push<CustomerModel?>(
      context,
      MaterialPageRoute(builder: (_) => const CustomersScreen(selectionMode: true)),
    );
    if (selected == null || !mounted) return;
    final bizStateCode = ref.read(businessControllerProvider).activeBusiness?.stateCode;
    final custStateCode = selected.stateCode ??
        (selected.gstin != null && selected.gstin!.length >= 2
            ? selected.gstin!.substring(0, 2)
            : null);

    setState(() {
      _customer = selected;
      if (custStateCode != null) {
        _placeOfSupplyState = custStateCode;
      }
      if (bizStateCode != null && custStateCode != null && bizStateCode != custStateCode) {
        _isInterState = true;
      } else if (bizStateCode != null && custStateCode != null && bizStateCode == custStateCode) {
        _isInterState = false;
      }
    });
  }

  void _addOrIncrementProduct(ProductModel p) {
    final idx = _items.indexWhere((it) => it.productId == p.id && !it.isCustomItem);
    setState(() {
      if (idx >= 0) {
        final cur = _items[idx];
        _items[idx] = cur.copyWith(quantity: cur.quantity + 1);
      } else {
        _items.add(
          InvoiceItemDraft(
            id: const Uuid().v4(),
            productId: p.id,
            lineOrder: _items.length,
            itemName: p.name,
            sku: p.sku,
            hsnSac: p.hsnSac,
            unitCode: p.unitCode,
            quantity: 1,
            unitPricePaise: p.sellingPricePaise,
            isTaxInclusive: p.isTaxInclusive,
            gstRateBps: p.gstRateBps,
            isCustomItem: false,
          ),
        );
      }
    });
  }

  Future<void> _scanBarcode() async {
    final p = await Navigator.push<ProductModel?>(
      context,
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen(returnOnScan: true)),
    );
    if (p != null && mounted) {
      _addOrIncrementProduct(p);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added "${p.name}" via barcode scan')),
      );
    }
  }

  Future<void> _pickCatalogProduct() async {
    final p = await Navigator.push<ProductModel?>(
      context,
      MaterialPageRoute(builder: (_) => const ProductsScreen(selectionMode: true)),
    );
    if (p != null && mounted) {
      _addOrIncrementProduct(p);
    }
  }

  Future<void> _addManualItem() async {
    final result = await Navigator.push<ManualQuickItemResult?>(
      context,
      MaterialPageRoute(builder: (_) => const ProductFormScreen(quickAddMode: true)),
    );
    if (result == null || !mounted) return;
    setState(() {
      _items.add(
        InvoiceItemDraft(
          id: const Uuid().v4(),
          productId: result.savedProduct?.id,
          lineOrder: _items.length,
          itemName: result.itemName,
          sku: result.sku,
          hsnSac: result.hsnSac,
          unitCode: result.unitCode,
          quantity: result.quantity,
          unitPricePaise: result.unitPricePaise,
          discountPaise: result.discountPaise,
          gstRateBps: result.gstRateBps,
          isCustomItem: !result.savedToCatalogue,
        ),
      );
    });
  }

  Future<void> _editItemLine(int index) async {
    final item = _items[index];
    final qtyCtrl = TextEditingController(text: item.quantity.toString());
    final priceCtrl = TextEditingController(text: (item.unitPricePaise / 100).toStringAsFixed(2));
    var discType = item.discountType;
    final discCtrl = TextEditingController(
      text: discType == 'PERCENTAGE'
          ? (item.discountValue / 100).toStringAsFixed(item.discountValue % 100 == 0 ? 0 : 2)
          : (item.discountPaise / 100).toStringAsFixed(2),
    );
    var gstBps = item.gstRateBps;
    var isExempt = item.isExempt;
    var taxInc = item.isTaxInclusive;

    final updated = await showDialog<InvoiceItemDraft?>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(item.itemName),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: qtyCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Quantity'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Unit Price', prefixText: '₹ '),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('₹ Disc'),
                      selected: discType == 'AMOUNT',
                      onSelected: (_) => setLocal(() => discType = 'AMOUNT'),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('% Disc'),
                      selected: discType == 'PERCENTAGE',
                      onSelected: (_) => setLocal(() => discType = 'PERCENTAGE'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: discCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: discType == 'PERCENTAGE' ? 'Discount (%)' : 'Item Discount (₹)',
                    prefixText: discType == 'PERCENTAGE' ? null : '₹ ',
                    suffixText: discType == 'PERCENTAGE' ? '%' : null,
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  initialValue: const [0, 500, 1200, 1800, 2800].contains(gstBps) ? gstBps : 1800,
                  decoration: const InputDecoration(labelText: 'GST Rate'),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('0%')),
                    DropdownMenuItem(value: 500, child: Text('5%')),
                    DropdownMenuItem(value: 1200, child: Text('12%')),
                    DropdownMenuItem(value: 1800, child: Text('18%')),
                    DropdownMenuItem(value: 2800, child: Text('28%')),
                  ],
                  onChanged: isExempt ? null : (v) => setLocal(() => gstBps = v ?? 0),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: taxInc,
                  onChanged: (v) => setLocal(() => taxInc = v ?? false),
                  title: const Text('Tax-Inclusive Price', style: TextStyle(fontSize: 13)),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: isExempt,
                  onChanged: (v) => setLocal(() => isExempt = v ?? false),
                  title: const Text('GST Exempt Item', style: TextStyle(fontSize: 13)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final q = double.tryParse(qtyCtrl.text.trim()) ?? 1;
                final parsedDisc = MoneyUtils.parseRupeesToPaise(discCtrl.text);
                Navigator.pop(
                  ctx,
                  item.copyWith(
                    quantity: q > 0 ? q : 1,
                    unitPricePaise: MoneyUtils.parseRupeesToPaise(priceCtrl.text),
                    discountType: discType,
                    discountValue: parsedDisc,
                    discountPaise: discType == 'AMOUNT' ? parsedDisc : 0,
                    isTaxInclusive: taxInc,
                    isExempt: isExempt,
                    gstRateBps: isExempt ? 0 : gstBps,
                  ),
                );
              },
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
    if (updated != null && mounted) {
      setState(() => _items[index] = updated);
    }
  }

  int _parseInvoiceDiscountValue() {
    if (_invoiceDiscountType == 'PERCENTAGE') {
      final pct = double.tryParse(_discountCtrl.text.trim()) ?? 0;
      return (pct * 100).round().clamp(0, 10000);
    }
    return MoneyUtils.parseRupeesToPaise(_discountCtrl.text);
  }

  GstCalculationResult _currentTotals() {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    return GstEngine.calculate(
      items: _items,
      invoiceType: _invoiceType,
      isGstEnabled: biz?.isGstEnabled ?? true,
      supplierStateCode: biz?.stateCode,
      placeOfSupplyState: _placeOfSupplyState ?? _customer?.stateCode,
      customerStateCode: _customer?.stateCode,
      isInterState: _isInterState,
      isTaxInclusive: _isTaxInclusive,
      invoiceDiscountType: _invoiceDiscountType,
      invoiceDiscountValue: _parseInvoiceDiscountValue(),
      shippingPaise: MoneyUtils.parseRupeesToPaise(_shippingCtrl.text),
      otherChargesPaise: MoneyUtils.parseRupeesToPaise(_otherChargesCtrl.text),
    );
  }

  Future<InvoiceDraftModel?> _saveDraft({bool popAfter = false, bool silent = false}) async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return null;

    setState(() => _saving = true);
    try {
      final saved = await ref.read(invoiceRepositoryProvider).saveDraft(
            business: biz,
            existingId: _existingDraft?.id ?? widget.existingInvoiceId,
            baseVersion: _existingDraft?.version,
            invoiceType: _invoiceType,
            customer: _customer,
            items: _items,
            placeOfSupplyState: _placeOfSupplyState,
            isInterState: _isInterState,
            isReverseCharge: _isReverseCharge,
            isTaxInclusive: _isTaxInclusive,
            discountType: _invoiceDiscountType,
            discountValue: _parseInvoiceDiscountValue(),
            shippingPaise: MoneyUtils.parseRupeesToPaise(_shippingCtrl.text),
            otherChargesPaise: MoneyUtils.parseRupeesToPaise(_otherChargesCtrl.text),
            dueDate: _dueDate,
            validityDate: _validityDate,
            notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
            terms: _termsCtrl.text.trim().isEmpty ? null : _termsCtrl.text.trim(),
            templateConfig: _selectedTemplate,
          );
      await ref.read(invoicesControllerProvider.notifier).load(syncRemote: false);
      if (!mounted) return saved;
      setState(() {
        _existingDraft = saved;
        _items = [...saved.items];
      });
      if (!silent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved ${saved.displayNumber} locally')),
        );
      }
      if (popAfter) Navigator.pop(context, saved);
      return saved;
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
      return null;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _finalizeNow() async {
    final saved = await _saveDraft(silent: true);
    if (saved == null || !mounted) return;
    setState(() => _saving = true);
    try {
      final finalized =
          await ref.read(invoiceRepositoryProvider).finalizeInvoice(saved.businessId, saved.id);
      await ref.read(invoicesControllerProvider.notifier).load(syncRemote: false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Finalized as ${finalized.displayNumber}')),
      );
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => InvoiceDetailScreen(invoiceId: finalized.id)),
      );
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteDraft() async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    final id = _existingDraft?.id ?? widget.existingInvoiceId;
    if (biz == null || id == null) return;

    try {
      await ref.read(invoiceRepositoryProvider).deleteDraft(biz.id, id);
      await ref.read(invoicesControllerProvider.notifier).load(syncRemote: false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Draft deleted')),
        );
        Navigator.pop(context);
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final totals = _currentTotals();
    final isLocked = _existingDraft != null && _existingDraft!.status != 'DRAFT';

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: Text(_existingDraft?.displayNumber ?? 'Prepare Invoice Draft'),
        actions: [
          if (_existingDraft != null && _existingDraft!.status == 'DRAFT')
            IconButton(
              tooltip: 'Delete Draft',
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.dangerRed),
              onPressed: _deleteDraft,
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (isLocked)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.warningOrange.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'This invoice is finalized/immutable and cannot be edited.',
                      style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.warningOrange),
                    ),
                  ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: _invoiceType,
                          decoration: const InputDecoration(labelText: 'Document Type'),
                          items: const [
                            DropdownMenuItem(
                                value: 'GST_TAX_INVOICE', child: Text('GST Tax Invoice')),
                            DropdownMenuItem(
                                value: 'BILL_OF_SUPPLY', child: Text('Bill of Supply')),
                            DropdownMenuItem(
                                value: 'NON_GST_INVOICE', child: Text('Non-GST Invoice')),
                            DropdownMenuItem(value: 'QUOTATION', child: Text('Quotation')),
                            DropdownMenuItem(
                                value: 'PROFORMA_INVOICE', child: Text('Proforma Invoice')),
                            DropdownMenuItem(
                                value: 'DELIVERY_CHALLAN', child: Text('Delivery Challan')),
                            DropdownMenuItem(value: 'CREDIT_NOTE', child: Text('Credit Note')),
                            DropdownMenuItem(value: 'DEBIT_NOTE', child: Text('Debit Note')),
                            DropdownMenuItem(value: 'PAYMENT_RECEIPT', child: Text('Payment Receipt')),
                          ],
                          onChanged: isLocked
                              ? null
                              : (v) => setState(() => _invoiceType = v ?? 'GST_TAX_INVOICE'),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String?>(
                          isExpanded: true,
                          initialValue: GstStates.list.any((s) => s.$1 == _placeOfSupplyState)
                              ? _placeOfSupplyState
                              : null,
                          decoration: const InputDecoration(labelText: 'Place of Supply State'),
                          items: [
                            const DropdownMenuItem<String?>(
                                value: null, child: Text('Auto / Business State')),
                            for (final st in GstStates.list)
                              DropdownMenuItem<String?>(value: st.$1, child: Text(st.$2)),
                          ],
                          onChanged: isLocked
                              ? null
                              : (v) {
                                  final bizCode =
                                      ref.read(businessControllerProvider).activeBusiness?.stateCode;
                                  setState(() {
                                    _placeOfSupplyState = v;
                                    if (bizCode != null && v != null) {
                                      _isInterState = bizCode != v;
                                    }
                                  });
                                },
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: isLocked
                                    ? null
                                    : () async {
                                        final picked = await showDatePicker(
                                          context: context,
                                          initialDate:
                                              _dueDate ?? DateTime.now().add(const Duration(days: 15)),
                                          firstDate: DateTime(2020),
                                          lastDate: DateTime(2035),
                                        );
                                        if (picked != null) setState(() => _dueDate = picked);
                                      },
                                icon: const Icon(Icons.event_rounded, size: 17),
                                label: Text(
                                  _dueDate == null
                                      ? (_invoiceType == 'QUOTATION'
                                          ? 'Valid Till'
                                          : 'Due Date')
                                      : DateFormat('dd MMM yy').format(_dueDate!),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              label: const Text('Tax Inclusive'),
                              selected: _isTaxInclusive,
                              onSelected: isLocked
                                  ? null
                                  : (v) => setState(() => _isTaxInclusive = v),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: isLocked
                              ? null
                              : () async {
                                  final chosen = await Navigator.push<InvoiceTemplateConfig?>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const TemplatesGalleryScreen(selectionMode: true),
                                    ),
                                  );
                                  if (chosen != null && mounted) {
                                    setState(() => _selectedTemplate = chosen);
                                  }
                                },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.borderSlate),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.design_services_outlined,
                                    size: 18, color: AppColors.primaryNavy),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Template: ${_selectedTemplate?.name ?? 'Default Design'}',
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                  ),
                                ),
                                const Text('Change',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.secondaryBlue)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: isLocked ? null : _pickCustomer,
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.borderSlate),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.person_outline_rounded,
                                    color: AppColors.primaryNavy),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _customer?.name ??
                                            (_existingDraft?.customerName ??
                                                'Select Customer (Offline Ready)'),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700, fontSize: 14),
                                      ),
                                      Text(
                                        _customer != null
                                            ? [
                                                if (_customer!.phone != null) _customer!.phone!,
                                                if (_customer!.gstin != null) _customer!.gstin!,
                                              ].join(' • ')
                                            : 'Tap to choose or add a customer',
                                        style: const TextStyle(
                                            fontSize: 12, color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _isInterState,
                          onChanged: isLocked
                              ? null
                              : (v) => setState(() => _isInterState = v),
                          title: const Text('Inter-State Supply (IGST)',
                              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                          subtitle: const Text('Turn off for Intra-State CGST + SGST',
                              style: TextStyle(fontSize: 11.5)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Items',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        if (!isLocked)
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _pickCatalogProduct,
                                  icon: const Icon(Icons.inventory_2_outlined, size: 17),
                                  label: const Text('Catalog', overflow: TextOverflow.ellipsis),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _scanBarcode,
                                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 17),
                                  label: const Text('Scan', overflow: TextOverflow.ellipsis),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _addManualItem,
                                  icon: const Icon(Icons.edit_note_rounded, size: 17),
                                  label: const Text('Manual', overflow: TextOverflow.ellipsis),
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(height: 10),
                        if (_items.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: Text(
                                'No items added yet. Use Catalog, Scan Barcode, or Manual entry.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                              ),
                            ),
                          )
                        else
                          ...List.generate(totals.items.length, (i) {
                            final it = totals.items[i];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.borderSlate),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          it.itemName,
                                          style: const TextStyle(fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                      Text(
                                        MoneyUtils.formatPaise(it.lineTotalPaise),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.primaryNavy),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        '${MoneyUtils.formatPaise(it.unitPricePaise)} • GST ${(it.gstRateBps / 100).toStringAsFixed(0)}%',
                                        style: const TextStyle(
                                            fontSize: 12, color: AppColors.textSecondary),
                                      ),
                                      const Spacer(),
                                      if (!isLocked) ...[
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(Icons.remove_circle_outline, size: 19),
                                          onPressed: () {
                                            setState(() {
                                              if (it.quantity <= 1) {
                                                _items.removeAt(i);
                                              } else {
                                                _items[i] =
                                                    _items[i].copyWith(quantity: it.quantity - 1);
                                              }
                                            });
                                          },
                                        ),
                                        Text(
                                          '${it.quantity.toStringAsFixed(it.quantity % 1 == 0 ? 0 : 2)} ${it.unitCode ?? ''}',
                                          style: const TextStyle(fontWeight: FontWeight.w700),
                                        ),
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(Icons.add_circle_outline, size: 19),
                                          onPressed: () => setState(() {
                                            _items[i] =
                                                _items[i].copyWith(quantity: it.quantity + 1);
                                          }),
                                        ),
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(Icons.tune_rounded, size: 18),
                                          onPressed: () => _editItemLine(i),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Charges, Notes & Summary',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            ChoiceChip(
                              label: const Text('Invoice ₹ Disc'),
                              selected: _invoiceDiscountType == 'AMOUNT',
                              onSelected: isLocked
                                  ? null
                                  : (_) => setState(() => _invoiceDiscountType = 'AMOUNT'),
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: const Text('Invoice % Disc'),
                              selected: _invoiceDiscountType == 'PERCENTAGE',
                              onSelected: isLocked
                                  ? null
                                  : (_) => setState(() => _invoiceDiscountType = 'PERCENTAGE'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _discountCtrl,
                                enabled: !isLocked,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                  labelText: _invoiceDiscountType == 'PERCENTAGE'
                                      ? 'Discount %'
                                      : 'Extra Discount',
                                  prefixText:
                                      _invoiceDiscountType == 'PERCENTAGE' ? null : '₹ ',
                                  suffixText:
                                      _invoiceDiscountType == 'PERCENTAGE' ? '%' : null,
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _shippingCtrl,
                                enabled: !isLocked,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration:
                                    const InputDecoration(labelText: 'Shipping', prefixText: '₹ '),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _otherChargesCtrl,
                                enabled: !isLocked,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration:
                                    const InputDecoration(labelText: 'Other', prefixText: '₹ '),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _notesCtrl,
                          enabled: !isLocked,
                          decoration: const InputDecoration(labelText: 'Customer Notes'),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _termsCtrl,
                          enabled: !isLocked,
                          decoration: const InputDecoration(labelText: 'Terms & Conditions'),
                        ),
                        const SizedBox(height: 14),
                        const Divider(),
                        const SizedBox(height: 8),
                        _SummaryRow(label: 'Subtotal', paise: totals.subtotalPaise),
                        if (totals.itemDiscountPaise + totals.invoiceDiscountPaise > 0)
                          _SummaryRow(
                            label: 'Discounts',
                            paise: -(totals.itemDiscountPaise + totals.invoiceDiscountPaise),
                          ),
                        _SummaryRow(label: 'Taxable Value', paise: totals.taxablePaise),
                        if (totals.isInterState)
                          _SummaryRow(label: 'IGST', paise: totals.igstPaise)
                        else ...[
                          _SummaryRow(label: 'CGST', paise: totals.cgstPaise),
                          _SummaryRow(label: 'SGST', paise: totals.sgstPaise),
                        ],
                        if (totals.shippingPaise + totals.otherChargesPaise > 0)
                          _SummaryRow(
                            label: 'Shipping & Other',
                            paise: totals.shippingPaise + totals.otherChargesPaise,
                          ),
                        if (totals.roundOffPaise != 0)
                          _SummaryRow(label: 'Round Off', paise: totals.roundOffPaise),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Grand Total',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                            Text(
                              MoneyUtils.formatPaise(totals.grandTotalPaise),
                              style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryNavy),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AmountInWords.convertInr(totals.grandTotalPaise),
                          style: const TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        if (_existingDraft != null && _existingDraft!.paidPaise > 0) ...[
                          const SizedBox(height: 6),
                          _SummaryRow(label: 'Paid', paise: _existingDraft!.paidPaise),
                          _SummaryRow(label: 'Balance Due', paise: _existingDraft!.balancePaise),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (!isLocked)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                          onPressed: _saving ? null : () => _saveDraft(popAfter: false),
                          icon: const Icon(Icons.save_outlined),
                          label: Text(_saving ? 'Saving...' : 'Save Draft'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            backgroundColor: AppColors.successGreen,
                          ),
                          onPressed: _saving ? null : _finalizeNow,
                          icon: const Icon(Icons.verified_outlined),
                          label: const Text('Finalize'),
                        ),
                      ),
                    ],
                  ),
                if (_existingDraft != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => InvoicePreviewScreen(draft: _existingDraft!),
                              ),
                            );
                          },
                          icon: const Icon(Icons.visibility_outlined, size: 18),
                          label: const Text('Preview'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => InvoicePdfViewerScreen(invoice: _existingDraft!),
                              ),
                            );
                          },
                          icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                          label: const Text('PDF / Print'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
                          onPressed: () async {
                            final recorded = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    RecordPaymentScreen(preselectedInvoice: _existingDraft),
                              ),
                            );
                            if (recorded == true) await _loadExisting();
                          },
                          icon: const Icon(Icons.payments_outlined, size: 18),
                          label: const Text('Pay'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.paise});

  final String label;
  final int paise;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          Text(MoneyUtils.formatPaise(paise),
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
