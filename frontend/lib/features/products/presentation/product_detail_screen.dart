import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_utils.dart';
import '../../barcode/presentation/barcode_generator_screen.dart';
import '../../business/presentation/business_controller.dart';
import '../data/product_repository.dart';
import '../domain/product_models.dart';
import 'product_form_screen.dart';
import 'products_controller.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  ProductModel? _product;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final bizId = ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null) return;
    setState(() => _loading = true);
    final p = await ref.read(productRepositoryProvider).getLocalProductById(bizId, widget.productId);
    if (mounted) {
      setState(() {
        _product = p;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _product;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: Text(p?.name ?? 'Product Details'),
        actions: [
          if (p != null) ...[
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProductFormScreen(existing: p)),
                );
                _load();
              },
            ),
            IconButton(
              tooltip: 'Duplicate',
              icon: const Icon(Icons.copy_all_outlined),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProductFormScreen(duplicateFrom: p)),
                );
                if (context.mounted) context.pop();
              },
            ),
          ],
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : p == null
              ? const Center(child: Text('Product not found'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(p.name,
                                          style: const TextStyle(
                                              fontSize: 18, fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${p.itemType}${p.categoryName != null ? ' • ${p.categoryName}' : ''}',
                                        style: const TextStyle(
                                            fontSize: 13, color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  MoneyUtils.formatPaise(p.sellingPricePaise),
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryNavy),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 12),
                            _Row('SKU', p.sku ?? '-'),
                            _Row('HSN / SAC', p.hsnSac ?? '-'),
                            _Row('Purchase Price', MoneyUtils.formatPaise(p.purchasePricePaise)),
                            if (p.mrpPaise != null) _Row('MRP', MoneyUtils.formatPaise(p.mrpPaise!)),
                            _Row(
                              'GST Rate',
                              '${(p.gstRateBps / 100).toStringAsFixed(p.gstRateBps % 100 == 0 ? 0 : 2)}% (${p.isTaxInclusive ? 'Inclusive' : 'Exclusive'})',
                            ),
                            _Row('Unit', p.unitCode ?? '-'),
                            if (p.trackInventory)
                              _Row('Stock Qty', '${p.stockQty} (Min Alert: ${p.minStockAlert})'),
                            _Row('Status', p.isActive ? 'Active' : 'Inactive'),
                            if (p.updatedAt != null)
                              _Row('Last Updated', p.updatedAt!.toLocal().toString().split('.').first),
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
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Barcodes & Label Printing',
                                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                                TextButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => BarcodeGeneratorScreen(product: p),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                                  label: const Text('Generate / Print'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (p.barcodes.isEmpty)
                              const Text('No barcodes assigned to this product.',
                                  style: TextStyle(color: AppColors.textSecondary))
                            else
                              ...p.barcodes.map(
                                (b) => ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(Icons.barcode_reader),
                                  title: Text(b.barcode,
                                      style: const TextStyle(fontWeight: FontWeight.w600)),
                                  subtitle: Text('${b.barcodeType}${b.isPrimary ? ' • Primary' : ''}'),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (p.isActive)
                      OutlinedButton.icon(
                        onPressed: () async {
                          final bizId =
                              ref.read(businessControllerProvider).activeBusiness!.id;
                          await ref.read(productRepositoryProvider).deactivateProduct(bizId, p.id);
                          await ref
                              .read(productsControllerProvider.notifier)
                              .load(syncRemote: false);
                          if (context.mounted) context.pop();
                        },
                        icon: const Icon(Icons.archive_outlined, color: AppColors.dangerRed),
                        label: const Text('Deactivate Product',
                            style: TextStyle(color: AppColors.dangerRed)),
                      )
                    else
                      ElevatedButton.icon(
                        onPressed: () async {
                          final bizId =
                              ref.read(businessControllerProvider).activeBusiness!.id;
                          await ref.read(productRepositoryProvider).restoreProduct(bizId, p.id);
                          await ref
                              .read(productsControllerProvider.notifier)
                              .load(syncRemote: false);
                          _load();
                        },
                        icon: const Icon(Icons.restore_rounded),
                        label: const Text('Restore Product'),
                      ),
                  ],
                ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(label,
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
