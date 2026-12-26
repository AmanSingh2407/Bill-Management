import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_utils.dart';
import '../../barcode/domain/barcode_utils.dart';
import '../../business/presentation/business_controller.dart';
import '../data/product_repository.dart';
import '../domain/product_models.dart';
import 'products_controller.dart';

class ProductFormScreen extends ConsumerStatefulWidget {
  const ProductFormScreen({
    super.key,
    this.existing,
    this.duplicateFrom,
    this.initialBarcode,
    this.quickAddMode = false,
  });

  final ProductModel? existing;
  final ProductModel? duplicateFrom;
  final String? initialBarcode;
  final bool quickAddMode;

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _skuCtrl;
  late final TextEditingController _hsnCtrl;
  late final TextEditingController _purchaseCtrl;
  late final TextEditingController _sellingCtrl;
  late final TextEditingController _mrpCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _minStockCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _newBarcodeCtrl;

  String _itemType = 'PRODUCT';
  String? _categoryId;
  String? _unitId;
  int _gstBps = 1800;
  bool _isTaxInclusive = false;
  bool _trackInventory = true;
  bool _saveToCatalogue = true;
  bool _saving = false;
  List<ProductBarcodeModel> _barcodes = [];

  @override
  void initState() {
    super.initState();
    final src = widget.existing ?? widget.duplicateFrom;
    _itemType = src?.itemType ?? 'PRODUCT';
    _categoryId = src?.categoryId;
    _unitId = src?.unitId;
    _gstBps = src?.gstRateBps ?? 1800;
    _isTaxInclusive = src?.isTaxInclusive ?? false;
    _trackInventory = src?.trackInventory ?? true;

    _nameCtrl = TextEditingController(
      text: widget.duplicateFrom != null ? '${src!.name} (Copy)' : (src?.name ?? ''),
    );
    _descCtrl = TextEditingController(text: src?.description ?? '');
    _skuCtrl = TextEditingController(
      text: widget.duplicateFrom != null ? '' : (src?.sku ?? ''),
    );
    _hsnCtrl = TextEditingController(text: src?.hsnSac ?? '');
    _purchaseCtrl = TextEditingController(
      text: src != null && src.purchasePricePaise > 0
          ? (src.purchasePricePaise / 100).toStringAsFixed(2)
          : '',
    );
    _sellingCtrl = TextEditingController(
      text: src != null && src.sellingPricePaise > 0
          ? (src.sellingPricePaise / 100).toStringAsFixed(2)
          : '',
    );
    _mrpCtrl = TextEditingController(
      text: src?.mrpPaise != null ? (src!.mrpPaise! / 100).toStringAsFixed(2) : '',
    );
    _stockCtrl = TextEditingController(
      text: src != null ? src.stockQty.toString() : '0',
    );
    _minStockCtrl = TextEditingController(
      text: src != null ? src.minStockAlert.toString() : '0',
    );
    _qtyCtrl = TextEditingController(text: '1');
    _newBarcodeCtrl = TextEditingController();

    if (widget.existing != null) {
      _barcodes = [...widget.existing!.barcodes];
    } else if (widget.initialBarcode != null && widget.initialBarcode!.isNotEmpty) {
      _barcodes = [
        ProductBarcodeModel(
          id: const Uuid().v4(),
          productId: '',
          barcode: widget.initialBarcode!,
          barcodeType: BarcodeUtils.detectFormat(widget.initialBarcode!),
          isPrimary: true,
        ),
      ];
    }

    Future.microtask(() => ref.read(productsControllerProvider.notifier).load(syncRemote: false));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _skuCtrl.dispose();
    _hsnCtrl.dispose();
    _purchaseCtrl.dispose();
    _sellingCtrl.dispose();
    _mrpCtrl.dispose();
    _stockCtrl.dispose();
    _minStockCtrl.dispose();
    _qtyCtrl.dispose();
    _newBarcodeCtrl.dispose();
    super.dispose();
  }

  void _addBarcode([String? explicit]) {
    final code = (explicit ?? _newBarcodeCtrl.text).trim();
    if (code.isEmpty) return;
    if (_barcodes.any((b) => b.barcode == code)) return;
    setState(() {
      _barcodes.add(ProductBarcodeModel(
        id: const Uuid().v4(),
        productId: widget.existing?.id ?? '',
        barcode: code,
        barcodeType: BarcodeUtils.detectFormat(code),
        isPrimary: _barcodes.isEmpty,
      ));
      _newBarcodeCtrl.clear();
    });
  }

  void _generateInternalBarcode() {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    final generated = BarcodeUtils.generateInternalCode128(
      prefix: biz?.invoicePrefix ?? 'SB',
    );
    _addBarcode(generated);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final bizId = ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null) return;

    if (_newBarcodeCtrl.text.trim().isNotEmpty) {
      _addBarcode();
    }

    final sellingPaise = MoneyUtils.parseRupeesToPaise(_sellingCtrl.text);
    final purchasePaise = MoneyUtils.parseRupeesToPaise(_purchaseCtrl.text);
    final mrpPaise = _mrpCtrl.text.trim().isNotEmpty
        ? MoneyUtils.parseRupeesToPaise(_mrpCtrl.text)
        : null;

    if (widget.quickAddMode && !_saveToCatalogue) {
      final unit = ref
          .read(productsControllerProvider)
          .units
          .where((u) => u.id == _unitId)
          .firstOrNull;
      Navigator.pop(
        context,
        ManualQuickItemResult(
          itemName: _nameCtrl.text.trim(),
          sku: _skuCtrl.text.trim().isEmpty ? null : _skuCtrl.text.trim(),
          barcode: _barcodes.firstOrNull?.barcode,
          hsnSac: _hsnCtrl.text.trim().isEmpty ? null : _hsnCtrl.text.trim(),
          unitCode: unit?.code,
          quantity: double.tryParse(_qtyCtrl.text.trim()) ?? 1,
          unitPricePaise: sellingPaise,
          gstRateBps: _gstBps,
          savedToCatalogue: false,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final saved = await ref.read(productRepositoryProvider).saveProduct(
            businessId: bizId,
            existingId: widget.existing?.id,
            baseVersion: widget.existing?.version,
            name: _nameCtrl.text.trim(),
            description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
            itemType: _itemType,
            categoryId: _categoryId,
            unitId: _unitId,
            sku: _skuCtrl.text.trim().isEmpty ? null : _skuCtrl.text.trim(),
            hsnSac: _hsnCtrl.text.trim().isEmpty ? null : _hsnCtrl.text.trim(),
            purchasePricePaise: purchasePaise,
            sellingPricePaise: sellingPaise,
            mrpPaise: mrpPaise,
            gstRateBps: _gstBps,
            isTaxInclusive: _isTaxInclusive,
            trackInventory: _trackInventory,
            stockQty: double.tryParse(_stockCtrl.text.trim()) ?? 0,
            minStockAlert: double.tryParse(_minStockCtrl.text.trim()) ?? 0,
            barcodes: _barcodes,
          );
      await ref.read(productsControllerProvider.notifier).load(syncRemote: false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved "${saved.name}"')),
      );
      if (widget.quickAddMode) {
        Navigator.pop(
          context,
          ManualQuickItemResult(
            savedProduct: saved,
            itemName: saved.name,
            sku: saved.sku,
            barcode: saved.primaryBarcode,
            hsnSac: saved.hsnSac,
            unitCode: saved.unitCode,
            quantity: double.tryParse(_qtyCtrl.text.trim()) ?? 1,
            unitPricePaise: saved.sellingPricePaise,
            gstRateBps: saved.gstRateBps,
            savedToCatalogue: true,
          ),
        );
      } else {
        Navigator.pop(context, saved);
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pState = ref.watch(productsControllerProvider);
    final isEdit = widget.existing != null;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: Text(
          widget.quickAddMode
              ? 'Manual Item Entry'
              : (isEdit ? 'Edit Product' : 'Add Product / Service'),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Basic Information',
                        style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'PRODUCT', label: Text('Goods')),
                        ButtonSegment(value: 'SERVICE', label: Text('Service')),
                      ],
                      selected: {_itemType},
                      onSelectionChanged: (s) => setState(() {
                        _itemType = s.first;
                        if (_itemType == 'SERVICE') _trackInventory = false;
                      }),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Product / Service Name *'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Enter product name' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String?>(
                            initialValue: _categoryId,
                            decoration: const InputDecoration(labelText: 'Category'),
                            items: [
                              const DropdownMenuItem<String?>(value: null, child: Text('None')),
                              ...pState.categories.map(
                                (c) => DropdownMenuItem<String?>(value: c.id, child: Text(c.name)),
                              ),
                            ],
                            onChanged: (v) => setState(() => _categoryId = v),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String?>(
                            initialValue: _unitId,
                            decoration: const InputDecoration(labelText: 'Unit'),
                            items: [
                              const DropdownMenuItem<String?>(value: null, child: Text('Select')),
                              ...pState.units.map(
                                (u) => DropdownMenuItem<String?>(
                                    value: u.id, child: Text('${u.code} (${u.name})')),
                              ),
                            ],
                            onChanged: (v) => setState(() => _unitId = v),
                          ),
                        ),
                      ],
                    ),
                    if (!widget.quickAddMode) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'Description'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Pricing & GST',
                        style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _sellingCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Selling Price (₹) *',
                              prefixText: '₹ ',
                            ),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Enter selling price' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: _gstBps,
                            decoration: const InputDecoration(labelText: 'GST Rate'),
                            items: const [
                              DropdownMenuItem(value: 0, child: Text('0% (Nil/Exempt)')),
                              DropdownMenuItem(value: 500, child: Text('5%')),
                              DropdownMenuItem(value: 1200, child: Text('12%')),
                              DropdownMenuItem(value: 1800, child: Text('18%')),
                              DropdownMenuItem(value: 2800, child: Text('28%')),
                            ],
                            onChanged: (v) => setState(() => _gstBps = v ?? 0),
                          ),
                        ),
                      ],
                    ),
                    if (widget.quickAddMode) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _qtyCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Quantity'),
                      ),
                    ] else ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _purchaseCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Purchase Price (₹)',
                                prefixText: '₹ ',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _mrpCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'MRP (Optional)',
                                prefixText: '₹ ',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _isTaxInclusive,
                        onChanged: (v) => setState(() => _isTaxInclusive = v),
                        title: const Text('Tax-Inclusive Selling Price'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Identification & Barcodes',
                        style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _skuCtrl,
                            decoration: const InputDecoration(labelText: 'SKU'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _hsnCtrl,
                            decoration: const InputDecoration(labelText: 'HSN / SAC'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _newBarcodeCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Add Barcode (Optional)',
                              hintText: 'Scan, type, or generate',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          tooltip: 'Add Barcode',
                          onPressed: _addBarcode,
                          icon: const Icon(Icons.add_rounded),
                        ),
                        IconButton.filledTonal(
                          tooltip: 'Generate Code 128',
                          onPressed: _generateInternalBarcode,
                          icon: const Icon(Icons.auto_awesome_rounded),
                        ),
                      ],
                    ),
                    if (_barcodes.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: _barcodes
                            .map((b) => InputChip(
                                  label: Text('${b.barcode} (${b.barcodeType})'),
                                  onDeleted: () => setState(() => _barcodes.remove(b)),
                                ))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (_itemType == 'PRODUCT' && !widget.quickAddMode) ...[
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _trackInventory,
                        onChanged: (v) => setState(() => _trackInventory = v),
                        title: const Text('Track Inventory Stock',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      if (_trackInventory) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _stockCtrl,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(labelText: 'Opening Stock'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _minStockCtrl,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(labelText: 'Minimum Stock Alert'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            if (widget.quickAddMode) ...[
              const SizedBox(height: 10),
              CheckboxListTile(
                value: _saveToCatalogue,
                onChanged: (v) => setState(() => _saveToCatalogue = v ?? true),
                title: const Text('Save this item to Product Catalogue'),
                subtitle: const Text('Uncheck for a one-time custom invoice item'),
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(
                      widget.quickAddMode
                          ? (_saveToCatalogue ? 'Save & Add to Invoice' : 'Add One-Time Item')
                          : (isEdit ? 'Update Product' : 'Save Product'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
