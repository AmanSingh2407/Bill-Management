import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../business/presentation/business_controller.dart';

class InventoryHubScreen extends ConsumerStatefulWidget {
  const InventoryHubScreen({super.key});

  @override
  ConsumerState<InventoryHubScreen> createState() => _InventoryHubScreenState();
}

class _InventoryHubScreenState extends ConsumerState<InventoryHubScreen> {
  static const _uuid = Uuid();
  bool _loading = false;
  List<LocalProduct> _products = const [];
  List<LocalStockMovement> _movements = const [];
  List<LocalStockBatche> _batches = const [];
  List<Map<String, dynamic>> _serials = const [];

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    setState(() => _loading = true);
    final db = ref.read(appDatabaseProvider);
    final dio = ref.read(dioProvider);

    try {
      final [movRes, batchRes, serRes] = await Future.wait([
        dio.get('/inventory/movements'),
        dio.get('/inventory/batches'),
        dio.get('/inventory/serials'),
      ]);
      for (final raw in (movRes.data['data'] as List? ?? [])) {
        final m = Map<String, dynamic>.from(raw as Map);
        await db.into(db.localStockMovements).insertOnConflictUpdate(
              LocalStockMovementsCompanion.insert(
                id: m['id'].toString(),
                businessId: biz.id,
                productId: m['productId'].toString(),
                productName: (m['productName'] ?? 'Product').toString(),
                movementType: m['movementType'].toString(),
                quantityDelta: (m['quantityDelta'] as num).toDouble(),
                previousQty: Value((m['previousQty'] as num?)?.toDouble() ?? 0),
                resultingQty: Value((m['resultingQty'] as num?)?.toDouble() ?? 0),
                notes: Value(m['notes']?.toString()),
                syncStatus: const Value('SYNCED'),
              ),
            );
      }
      for (final raw in (batchRes.data['data'] as List? ?? [])) {
        final m = Map<String, dynamic>.from(raw as Map);
        await db.into(db.localStockBatches).insertOnConflictUpdate(
              LocalStockBatchesCompanion.insert(
                id: m['id'].toString(),
                businessId: biz.id,
                productId: m['productId'].toString(),
                productName: (m['productName'] ?? 'Product').toString(),
                batchNumber: m['batchNumber'].toString(),
                expiryDate: Value(m['expiryDate']?.toString().substring(0, 10)),
                quantity: Value((m['quantity'] as num?)?.toDouble() ?? 0),
                purchasePricePaise: Value((m['purchasePricePaise'] as num?)?.toInt() ?? 0),
                sellingPricePaise: Value((m['sellingPricePaise'] as num?)?.toInt() ?? 0),
              ),
            );
      }
      if (mounted) {
        setState(() {
          _serials = List<Map<String, dynamic>>.from(
            (serRes.data['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)),
          );
        });
      }
    } catch (_) {}

    final prods = await (db.select(db.localProducts)
          ..where((t) => t.businessId.equals(biz.id) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.stockQty)]))
        .get();
    final movs = await (db.select(db.localStockMovements)
          ..where((t) => t.businessId.equals(biz.id))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    final bats = await (db.select(db.localStockBatches)
          ..where((t) => t.businessId.equals(biz.id))
          ..orderBy([(t) => OrderingTerm.asc(t.expiryDate)]))
        .get();

    if (mounted) {
      setState(() {
        _products = prods;
        _movements = movs;
        _batches = bats;
        _loading = false;
      });
    }
  }

  Future<void> _adjustStockSheet() async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null || _products.isEmpty) return;
    String productId = _products.first.id;
    String movementType = 'ADJUSTMENT_IN';
    final qtyCtrl = TextEditingController(text: '1');
    final notesCtrl = TextEditingController();

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Stock Adjustment / Audit', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: productId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Product'),
                items: _products.map((p) => DropdownMenuItem(value: p.id, child: Text('${p.name} (Stock: ${p.stockQty})'))).toList(),
                onChanged: (v) => setModal(() => productId = v ?? productId),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: movementType,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Adjustment Type'),
                items: const [
                  DropdownMenuItem(value: 'ADJUSTMENT_IN', child: Text('Add Stock (+)')),
                  DropdownMenuItem(value: 'ADJUSTMENT_OUT', child: Text('Deduct Stock (-)')),
                  DropdownMenuItem(value: 'DAMAGED', child: Text('Damaged (-)')),
                  DropdownMenuItem(value: 'EXPIRED', child: Text('Expired (-)')),
                  DropdownMenuItem(value: 'LOST', child: Text('Lost / Shrinkage (-)')),
                ],
                onChanged: (v) => setModal(() => movementType = v ?? 'ADJUSTMENT_IN'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: qtyCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Quantity *'),
              ),
              const SizedBox(height: 10),
              TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Reason / Audit Notes')),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Apply Stock Movement'),
              ),
            ],
          ),
        ),
      ),
    );

    if (ok == true) {
      final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0;
      if (qty <= 0) return;
      final prod = _products.firstWhere((p) => p.id == productId);
      final isOut = movementType != 'ADJUSTMENT_IN';
      final delta = isOut ? -qty : qty;
      final next = (prod.stockQty + delta).clamp(0.0, 9999999.0);
      final db = ref.read(appDatabaseProvider);
      final idemp = _uuid.v4();
      final movId = _uuid.v4();

      await (db.update(db.localProducts)..where((t) => t.id.equals(prod.id)))
          .write(LocalProductsCompanion(stockQty: Value(next)));
      await db.into(db.localStockMovements).insertOnConflictUpdate(
            LocalStockMovementsCompanion.insert(
              id: movId,
              businessId: biz.id,
              productId: prod.id,
              productName: prod.name,
              movementType: movementType,
              quantityDelta: delta,
              previousQty: Value(prod.stockQty),
              resultingQty: Value(next),
              notes: Value(notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim()),
              syncStatus: const Value('PENDING'),
            ),
          );
      try {
        await ref.read(dioProvider).post('/inventory/adjust', data: {
          'productId': prod.id,
          'movementType': movementType,
          'quantity': qty,
          'idempotencyKey': idemp,
          'notes': notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
        });
        await (db.update(db.localStockMovements)..where((t) => t.id.equals(movId)))
            .write(const LocalStockMovementsCompanion(syncStatus: Value('SYNCED')));
      } catch (_) {}
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lowStock = _products.where((p) => p.itemType == 'PRODUCT' && p.stockQty <= p.minStockAlert).toList();
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Inventory & Stock Control'),
          actions: [
            IconButton(tooltip: 'Products Catalog', icon: const Icon(Icons.inventory_2_outlined), onPressed: () => context.push('/products')),
            IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Stock & Alerts'),
              Tab(text: 'Movements Ledger'),
              Tab(text: 'Batches & Expiry'),
              Tab(text: 'Serial / IMEI'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _adjustStockSheet,
          icon: const Icon(Icons.tune_rounded),
          label: const Text('Adjust Stock'),
        ),
        body: _loading && _products.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                    children: [
                      if (lowStock.isNotEmpty) ...[
                        Text('Low / Out-of-Stock Alerts (${lowStock.length})', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.dangerRed)),
                        const SizedBox(height: 8),
                      ],
                      ..._products.map((p) {
                        final isLow = p.stockQty <= p.minStockAlert && p.itemType == 'PRODUCT';
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            onTap: () => context.push('/products/${p.id}'),
                            title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('SKU: ${p.sku ?? '-'} • Min Alert: ${p.minStockAlert} • Sell: ${fmt.format(p.sellingPricePaise / 100)}'),
                            trailing: Chip(
                              backgroundColor: isLow ? AppColors.dangerRed.withValues(alpha: 0.12) : AppColors.successGreen.withValues(alpha: 0.12),
                              label: Text(
                                '${p.stockQty.toStringAsFixed(p.stockQty % 1 == 0 ? 0 : 2)}',
                                style: TextStyle(fontWeight: FontWeight.w800, color: isLow ? AppColors.dangerRed : AppColors.successGreen),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                  _movements.isEmpty
                      ? const Center(child: Text('No stock movements recorded yet.'))
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                          itemCount: _movements.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, idx) {
                            final m = _movements[idx];
                            final pos = m.quantityDelta >= 0;
                            return Card(
                              child: ListTile(
                                title: Text(m.productName, style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text('${m.movementType} • ${m.previousQty} -> ${m.resultingQty} ${m.notes ?? ''}'),
                                trailing: Text(
                                  '${pos ? '+' : ''}${m.quantityDelta}',
                                  style: TextStyle(fontWeight: FontWeight.w800, color: pos ? AppColors.successGreen : AppColors.dangerRed),
                                ),
                              ),
                            );
                          },
                        ),
                  _batches.isEmpty
                      ? const Center(child: Text('No batch-tracked stock lots recorded yet.'))
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                          itemCount: _batches.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, idx) {
                            final b = _batches[idx];
                            return Card(
                              child: ListTile(
                                title: Text('${b.productName} • Batch ${b.batchNumber}', style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text('Expiry: ${b.expiryDate ?? 'N/A'} • Qty: ${b.quantity}'),
                                trailing: const Chip(label: Text('FEFO')),
                              ),
                            );
                          },
                        ),
                  _serials.isEmpty
                      ? const Center(child: Text('No serial / IMEI numbers tracked yet.'))
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                          itemCount: _serials.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, idx) {
                            final s = _serials[idx];
                            return Card(
                              child: ListTile(
                                title: Text('SN: ${s['serial_code']} (${s['product_name'] ?? ''})'),
                                subtitle: Text('IMEI: ${s['imei_code'] ?? '-'} • Warranty: ${s['warranty_months'] ?? 12}m'),
                                trailing: Chip(label: Text((s['status'] ?? 'IN_STOCK').toString())),
                              ),
                            );
                          },
                        ),
                ],
              ),
      ),
    );
  }
}
