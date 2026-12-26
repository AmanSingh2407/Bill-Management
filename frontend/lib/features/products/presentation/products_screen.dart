import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_utils.dart';
import '../../business/presentation/business_controller.dart';
import '../data/product_repository.dart';
import '../domain/product_models.dart';
import 'product_form_screen.dart';
import 'products_controller.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key, this.selectionMode = false, this.initialCategoryId});

  final bool selectionMode;
  final String? initialCategoryId;

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final ctrl = ref.read(productsControllerProvider.notifier);
      if (widget.initialCategoryId != null) {
        await ctrl.setFilters(categoryId: widget.initialCategoryId);
      }
      await ctrl.load();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openImportDialog() async {
    final csvCtrl = TextEditingController();
    final bizId = ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import Products (CSV)'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Columns: name,item_type,sku,barcode,selling_price,purchase_price,gst_rate,stock',
                style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: csvCtrl,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: 'name,sku,barcode,selling_price,gst_rate,stock\nUSB-C Cable,CAB-01,8901234567893,299,18,50',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              try {
                final res = await ref
                    .read(productRepositoryProvider)
                    .bulkImportCsv(bizId, csvCtrl.text);
                if (ctx.mounted) Navigator.pop(ctx);
                await ref.read(productsControllerProvider.notifier).load();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Imported ${res['importedCount']} products (${res['errorCount']} errors).'),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Import failed: $e')),
                  );
                }
              }
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportCsv() async {
    final bizId = ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null) return;
    final csv = await ref.read(productRepositoryProvider).exportCsv(bizId);
    await Share.share(csv, subject: 'Products Catalog CSV');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(productsControllerProvider);
    final ctrl = ref.read(productsControllerProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: Text(widget.selectionMode ? 'Select Product' : 'Products & Services'),
        actions: [
          IconButton(
            tooltip: 'Voice Product Listing',
            icon: const Icon(Icons.mic_rounded),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProductFormScreen(startVoiceImmediately: true),
                ),
              );
              ctrl.load(syncRemote: false);
            },
          ),
          IconButton(
            tooltip: 'Scan Barcode',
            icon: const Icon(Icons.qr_code_scanner_rounded),
            onPressed: () async {
              final result = await context.push<ProductModel?>('/barcode-scan');
              if (widget.selectionMode && result != null && context.mounted) {
                Navigator.pop(context, result);
              } else {
                ctrl.load(syncRemote: false);
              }
            },
          ),
          IconButton(
            tooltip: state.isGridView ? 'List View' : 'Grid View',
            icon: Icon(state.isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded),
            onPressed: () => ctrl.setFilters(isGridView: !state.isGridView),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'categories') context.push('/categories');
              if (v == 'units') context.push('/units');
              if (v == 'import') _openImportDialog();
              if (v == 'export') _exportCsv();
              if (v == 'inactive') ctrl.setFilters(showInactive: !state.showInactive);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'categories', child: Text('Manage Categories')),
              const PopupMenuItem(value: 'units', child: Text('Manage Units')),
              const PopupMenuItem(value: 'import', child: Text('Bulk Import CSV')),
              const PopupMenuItem(value: 'export', child: Text('Export CSV')),
              PopupMenuItem(
                value: 'inactive',
                child: Text(state.showInactive ? 'Hide Inactive' : 'Show Inactive'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.surfaceWhite,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search name, SKU, HSN/SAC, or barcode...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchCtrl.clear();
                              ctrl.setFilters(search: '');
                            },
                          )
                        : null,
                  ),
                  onChanged: (v) => ctrl.setFilters(search: v),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      DropdownButton<String?>(
                        value: state.selectedCategoryId,
                        hint: const Text('All Categories'),
                        underline: const SizedBox.shrink(),
                        items: [
                          const DropdownMenuItem<String?>(value: null, child: Text('All Categories')),
                          ...state.categories.map(
                            (c) => DropdownMenuItem<String?>(value: c.id, child: Text(c.name)),
                          ),
                        ],
                        onChanged: (v) => ctrl.setFilters(categoryId: v, clearCategory: v == null),
                      ),
                      const SizedBox(width: 12),
                      DropdownButton<int?>(
                        value: state.selectedGstBps,
                        hint: const Text('All GST'),
                        underline: const SizedBox.shrink(),
                        items: const [
                          DropdownMenuItem<int?>(value: null, child: Text('All GST')),
                          DropdownMenuItem<int?>(value: 0, child: Text('GST 0%')),
                          DropdownMenuItem<int?>(value: 500, child: Text('GST 5%')),
                          DropdownMenuItem<int?>(value: 1200, child: Text('GST 12%')),
                          DropdownMenuItem<int?>(value: 1800, child: Text('GST 18%')),
                          DropdownMenuItem<int?>(value: 2800, child: Text('GST 28%')),
                        ],
                        onChanged: (v) => ctrl.setFilters(gstBps: v, clearGst: v == null),
                      ),
                      const SizedBox(width: 12),
                      DropdownButton<String>(
                        value: state.sortBy,
                        underline: const SizedBox.shrink(),
                        items: const [
                          DropdownMenuItem(value: 'name', child: Text('Sort: Name')),
                          DropdownMenuItem(value: 'price_asc', child: Text('Price: Low-High')),
                          DropdownMenuItem(value: 'price_desc', child: Text('Price: High-Low')),
                          DropdownMenuItem(value: 'stock_asc', child: Text('Stock: Low-High')),
                        ],
                        onChanged: (v) {
                          if (v != null) ctrl.setFilters(sortBy: v);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ctrl.load(),
              child: state.isLoading && state.products.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : state.products.isEmpty
                      ? ListView(
                          padding: const EdgeInsets.all(24),
                          children: [
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  children: [
                                    const Icon(Icons.inventory_2_outlined,
                                        size: 46, color: AppColors.primaryNavy),
                                    const SizedBox(height: 12),
                                    const Text('No products or services yet',
                                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Add products manually, import CSV, or scan barcodes to build your catalog.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: AppColors.textSecondary),
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton.icon(
                                      onPressed: () async {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (_) => const ProductFormScreen()),
                                        );
                                        ctrl.load(syncRemote: false);
                                      },
                                      icon: const Icon(Icons.add_rounded),
                                      label: const Text('Add Product / Service'),
                                    ),
                                    const SizedBox(height: 10),
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(double.infinity, 44),
                                      ),
                                      onPressed: () async {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => const ProductFormScreen(
                                              startVoiceImmediately: true,
                                            ),
                                          ),
                                        );
                                        ctrl.load(syncRemote: false);
                                      },
                                      icon: const Icon(Icons.mic_rounded, size: 18),
                                      label: const Text('Voice Product Listing'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : state.isGridView
                          ? GridView.builder(
                              padding: const EdgeInsets.all(16),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 10,
                                crossAxisSpacing: 10,
                                childAspectRatio: 0.92,
                              ),
                              itemCount: state.products.length,
                              itemBuilder: (ctx, i) => _ProductGridCard(
                                product: state.products[i],
                                onTap: () => _onTapProduct(state.products[i]),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: state.products.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 10),
                              itemBuilder: (ctx, i) => _ProductListCard(
                                product: state.products[i],
                                onTap: () => _onTapProduct(state.products[i]),
                              ),
                            ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProductFormScreen()),
          );
          ctrl.load(syncRemote: false);
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Product'),
      ),
    );
  }

  Future<void> _onTapProduct(ProductModel p) async {
    if (widget.selectionMode) {
      Navigator.pop(context, p);
      return;
    }
    await context.push('/products/${p.id}');
    ref.read(productsControllerProvider.notifier).load(syncRemote: false);
  }
}

class _ProductListCard extends StatelessWidget {
  const _ProductListCard({required this.product, required this.onTap});

  final ProductModel product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lowStock = product.trackInventory && product.stockQty <= product.minStockAlert;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primaryNavy.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  product.itemType == 'SERVICE'
                      ? Icons.miscellaneous_services_rounded
                      : Icons.inventory_2_outlined,
                  color: AppColors.primaryNavy,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            product.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (product.syncStatus == 'PENDING')
                          const Icon(Icons.cloud_upload_outlined,
                              size: 16, color: AppColors.warningOrange),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        if (product.sku != null && product.sku!.isNotEmpty) 'SKU: ${product.sku}',
                        if (product.primaryBarcode != null) product.primaryBarcode!,
                        if (product.categoryName != null) product.categoryName!,
                      ].join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          'GST ${(product.gstRateBps / 100).toStringAsFixed(product.gstRateBps % 100 == 0 ? 0 : 2)}%',
                          style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secondaryBlue),
                        ),
                        if (product.trackInventory) ...[
                          const SizedBox(width: 10),
                          Text(
                            'Stock: ${product.stockQty.toStringAsFixed(product.stockQty % 1 == 0 ? 0 : 2)} ${product.unitCode ?? ''}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: lowStock ? AppColors.dangerRed : AppColors.successGreen,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    MoneyUtils.formatPaise(product.sellingPricePaise),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                  ),
                  if (!product.isActive)
                    const Text('Inactive',
                        style: TextStyle(fontSize: 11, color: AppColors.dangerRed)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductGridCard extends StatelessWidget {
  const _ProductGridCard({required this.product, required this.onTap});

  final ProductModel product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryNavy.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      product.itemType == 'SERVICE'
                          ? Icons.miscellaneous_services_rounded
                          : Icons.inventory_2_outlined,
                      size: 20,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  Text(
                    '${(product.gstRateBps / 100).toStringAsFixed(0)}% GST',
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondaryBlue),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    product.sku ?? product.primaryBarcode ?? product.itemType,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    MoneyUtils.formatPaise(product.sellingPricePaise),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                  ),
                  if (product.trackInventory)
                    Text(
                      '${product.stockQty.toStringAsFixed(0)} ${product.unitCode ?? ''}',
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
