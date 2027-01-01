import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../business/presentation/business_controller.dart';
import '../../synchronization/presentation/sync_controller.dart';

class SuppliersAndPurchasesScreen extends ConsumerStatefulWidget {
  const SuppliersAndPurchasesScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  ConsumerState<SuppliersAndPurchasesScreen> createState() =>
      _SuppliersAndPurchasesScreenState();
}

class _SuppliersAndPurchasesScreenState
    extends ConsumerState<SuppliersAndPurchasesScreen> {
  static const _uuid = Uuid();
  bool _loading = false;
  List<LocalSupplier> _suppliers = const [];
  List<LocalPurchase> _purchases = const [];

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
      final [supRes, purRes] = await Future.wait([
        dio.get('/suppliers'),
        dio.get('/purchases'),
      ]);
      for (final raw in (supRes.data['data']['items'] as List? ?? [])) {
        final m = Map<String, dynamic>.from(raw as Map);
        await db.into(db.localSuppliers).insertOnConflictUpdate(
              LocalSuppliersCompanion.insert(
                id: m['id'].toString(),
                businessId: biz.id,
                name: m['name'].toString(),
                companyName: Value(m['companyName']?.toString()),
                phone: Value(m['phone']?.toString()),
                email: Value(m['email']?.toString()),
                gstin: Value(m['gstin']?.toString()),
                city: Value(m['city']?.toString()),
                creditDays: Value((m['creditDays'] as num?)?.toInt() ?? 30),
                openingBalancePaise: Value((m['openingBalancePaise'] as num?)?.toInt() ?? 0),
                currentBalancePaise: Value((m['currentBalancePaise'] as num?)?.toInt() ?? 0),
                syncStatus: const Value('SYNCED'),
              ),
            );
      }
      for (final raw in (purRes.data['data'] as List? ?? [])) {
        final m = Map<String, dynamic>.from(raw as Map);
        await db.into(db.localPurchases).insertOnConflictUpdate(
              LocalPurchasesCompanion.insert(
                id: m['id'].toString(),
                businessId: biz.id,
                supplierId: Value(m['supplierId']?.toString()),
                supplierName: Value((m['supplierName'] ?? 'Direct Vendor').toString()),
                docType: Value((m['docType'] ?? 'PURCHASE_INVOICE').toString()),
                billNumber: m['billNumber'].toString(),
                billDate: m['billDate'].toString().substring(0, 10),
                status: Value((m['status'] ?? 'RECEIVED').toString()),
                grandTotalPaise: Value((m['grandTotalPaise'] as num?)?.toInt() ?? 0),
                paidPaise: Value((m['paidPaise'] as num?)?.toInt() ?? 0),
                balancePaise: Value((m['balancePaise'] as num?)?.toInt() ?? 0),
                syncStatus: const Value('SYNCED'),
              ),
            );
      }
    } catch (_) {}

    final sups = await (db.select(db.localSuppliers)
          ..where((t) => t.businessId.equals(biz.id) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
    final purs = await (db.select(db.localPurchases)
          ..where((t) => t.businessId.equals(biz.id))
          ..orderBy([(t) => OrderingTerm.desc(t.billDate)]))
        .get();

    if (mounted) {
      setState(() {
        _suppliers = sups;
        _purchases = purs;
        _loading = false;
      });
    }
  }

  Future<void> _addSupplier() async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    final nameCtrl = TextEditingController();
    final companyCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final gstinCtrl = TextEditingController();
    final creditCtrl = TextEditingController(text: '30');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Supplier'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Supplier Name *')),
              const SizedBox(height: 10),
              TextField(controller: companyCtrl, decoration: const InputDecoration(labelText: 'Company Name')),
              const SizedBox(height: 10),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Mobile / Phone')),
              const SizedBox(height: 10),
              TextField(controller: gstinCtrl, decoration: const InputDecoration(labelText: 'GSTIN (Optional)')),
              const SizedBox(height: 10),
              TextField(controller: creditCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Credit Terms (Days)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      final id = _uuid.v4();
      final db = ref.read(appDatabaseProvider);
      await db.into(db.localSuppliers).insertOnConflictUpdate(
            LocalSuppliersCompanion.insert(
              id: id,
              businessId: biz.id,
              name: nameCtrl.text.trim(),
              companyName: Value(companyCtrl.text.trim().isEmpty ? null : companyCtrl.text.trim()),
              phone: Value(phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim()),
              gstin: Value(gstinCtrl.text.trim().isEmpty ? null : gstinCtrl.text.trim().toUpperCase()),
              creditDays: Value(int.tryParse(creditCtrl.text.trim()) ?? 30),
              syncStatus: const Value('PENDING'),
            ),
          );
      await db.into(db.syncOutbox).insert(
            SyncOutboxCompanion.insert(
              operationId: _uuid.v4(),
              businessId: biz.id,
              entityType: 'supplier',
              entityId: id,
              action: 'CREATE',
              payloadJson: jsonEncode({
                'name': nameCtrl.text.trim(),
                'companyName': companyCtrl.text.trim().isEmpty ? null : companyCtrl.text.trim(),
                'phone': phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
                'gstin': gstinCtrl.text.trim().isEmpty ? null : gstinCtrl.text.trim().toUpperCase(),
              }),
            ),
          );
      try {
        await ref.read(dioProvider).post('/suppliers', data: {
          'id': id,
          'name': nameCtrl.text.trim(),
          'companyName': companyCtrl.text.trim().isEmpty ? null : companyCtrl.text.trim(),
          'phone': phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
          'gstin': gstinCtrl.text.trim().isEmpty ? null : gstinCtrl.text.trim().toUpperCase(),
          'creditDays': int.tryParse(creditCtrl.text.trim()) ?? 30,
        });
        await (db.update(db.localSuppliers)..where((t) => t.id.equals(id)))
            .write(const LocalSuppliersCompanion(syncStatus: Value('SYNCED')));
      } catch (_) {}
      await ref.read(syncControllerProvider.notifier).refreshQueue();
      await _load();
    }
  }

  Future<void> _recordPurchase() async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    final db = ref.read(appDatabaseProvider);
    final products = await (db.select(db.localProducts)
          ..where((t) => t.businessId.equals(biz.id) & t.deletedAt.isNull()))
        .get();

    final billCtrl = TextEditingController(text: 'PUR-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}');
    final qtyCtrl = TextEditingController(text: '10');
    final costCtrl = TextEditingController(text: '100');
    final paidCtrl = TextEditingController(text: '0');
    final batchCtrl = TextEditingController();
    String? supplierId = _suppliers.firstOrNull?.id;
    String? productId = products.firstOrNull?.id;
    String docType = 'PURCHASE_INVOICE';

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Record Purchase / PO / Return', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: docType,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Document Type'),
                  items: const ['PURCHASE_INVOICE', 'PURCHASE_ORDER', 'PURCHASE_RETURN']
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (v) => setModal(() => docType = v ?? 'PURCHASE_INVOICE'),
                ),
                const SizedBox(height: 10),
                if (_suppliers.isNotEmpty)
                  DropdownButtonFormField<String?>(
                    value: supplierId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Supplier'),
                    items: _suppliers.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList(),
                    onChanged: (v) => setModal(() => supplierId = v),
                  ),
                const SizedBox(height: 10),
                TextField(controller: billCtrl, decoration: const InputDecoration(labelText: 'Bill / Ref Number *')),
                const SizedBox(height: 10),
                if (products.isNotEmpty)
                  DropdownButtonFormField<String?>(
                    value: productId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Catalog Product'),
                    items: products.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
                    onChanged: (v) => setModal(() => productId = v),
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: qtyCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Qty *'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: costCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Unit Cost (₹) *'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: TextField(controller: batchCtrl, decoration: const InputDecoration(labelText: 'Batch # (Optional)'))),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: paidCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Paid Now (₹)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () {
                    if (billCtrl.text.trim().isEmpty) return;
                    Navigator.pop(ctx, true);
                  },
                  child: const Text('Save & Update Stock'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true) {
      final prod = products.where((p) => p.id == productId).firstOrNull;
      final qty = double.tryParse(qtyCtrl.text.trim()) ?? 1;
      final unitPaise = ((double.tryParse(costCtrl.text.trim()) ?? 0) * 100).round();
      final totalPaise = (qty * unitPaise).round();
      final paidPaise = ((double.tryParse(paidCtrl.text.trim()) ?? 0) * 100).round();
      final balancePaise = (totalPaise - paidPaise).clamp(0, totalPaise);
      final purId = _uuid.v4();
      final supName = _suppliers.where((s) => s.id == supplierId).firstOrNull?.name ?? 'Direct Vendor';

      await db.into(db.localPurchases).insertOnConflictUpdate(
            LocalPurchasesCompanion.insert(
              id: purId,
              businessId: biz.id,
              supplierId: Value(supplierId),
              supplierName: Value(supName),
              docType: Value(docType),
              billNumber: billCtrl.text.trim(),
              billDate: DateTime.now().toIso8601String().substring(0, 10),
              status: Value(balancePaise == 0 ? 'PAID' : 'RECEIVED'),
              subtotalPaise: Value(totalPaise),
              grandTotalPaise: Value(totalPaise),
              paidPaise: Value(paidPaise),
              balancePaise: Value(balancePaise),
              syncStatus: const Value('PENDING'),
            ),
          );
      if (prod != null && docType != 'PURCHASE_ORDER') {
        final delta = docType == 'PURCHASE_RETURN' ? -qty : qty;
        final nextStock = (prod.stockQty + delta).clamp(0.0, 999999.0);
        await (db.update(db.localProducts)..where((t) => t.id.equals(prod.id))).write(
              LocalProductsCompanion(stockQty: Value(nextStock), purchasePricePaise: Value(unitPaise)),
            );
      }
      try {
        await ref.read(dioProvider).post('/purchases', data: {
          'id': purId,
          'supplierId': supplierId,
          'docType': docType,
          'billNumber': billCtrl.text.trim(),
          'billDate': DateTime.now().toIso8601String().substring(0, 10),
          'paidPaise': paidPaise,
          'items': [
            {
              'productId': productId,
              'itemName': prod?.name ?? 'Purchased Item',
              'batchNumber': batchCtrl.text.trim().isEmpty ? null : batchCtrl.text.trim(),
              'quantity': qty,
              'unitCostPaise': unitPaise,
              'gstRateBps': 0,
            }
          ],
        });
        await (db.update(db.localPurchases)..where((t) => t.id.equals(purId)))
            .write(const LocalPurchasesCompanion(syncStatus: Value('SYNCED')));
      } catch (_) {}
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);
    return DefaultTabController(
      initialIndex: widget.initialTab,
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Suppliers & Purchases'),
          actions: [IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load)],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Purchases & PO'),
              Tab(text: 'Suppliers Directory'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Scaffold(
              floatingActionButton: FloatingActionButton.extended(
                onPressed: _recordPurchase,
                icon: const Icon(Icons.add_shopping_cart_rounded),
                label: const Text('New Purchase'),
              ),
              body: _loading && _purchases.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : _purchases.isEmpty
                      ? const Center(child: Text('No purchase bills recorded yet.'))
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                          itemCount: _purchases.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, idx) {
                            final p = _purchases[idx];
                            return Card(
                              child: ListTile(
                                title: Text('${p.billNumber} • ${p.supplierName}', style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text('${p.docType} • ${p.billDate} • ${p.status}'),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(fmt.format(p.grandTotalPaise / 100), style: const TextStyle(fontWeight: FontWeight.w700)),
                                    if (p.balancePaise > 0)
                                      Text('Due ${fmt.format(p.balancePaise / 100)}', style: const TextStyle(fontSize: 11, color: AppColors.warningOrange)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
            Scaffold(
              floatingActionButton: FloatingActionButton.extended(
                onPressed: _addSupplier,
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: const Text('Add Supplier'),
              ),
              body: _suppliers.isEmpty
                  ? const Center(child: Text('No suppliers added yet.'))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                      itemCount: _suppliers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final s = _suppliers[idx];
                        return Card(
                          child: ListTile(
                            title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('${s.companyName ?? ''} ${s.phone ?? ''} • Terms: ${s.creditDays}d'),
                            trailing: Text(
                              'AP: ${fmt.format(s.currentBalancePaise / 100)}',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: s.currentBalancePaise > 0 ? AppColors.warningOrange : AppColors.successGreen,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
