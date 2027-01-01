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

class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key, this.openAddInitially = false});

  final bool openAddInitially;

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  static const _uuid = Uuid();
  bool _loading = false;
  List<LocalExpense> _items = const [];
  List<LocalVendor> _vendors = const [];
  String _modeFilter = 'ALL';

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await _load();
      if (widget.openAddInitially && mounted) {
        await _openAddExpenseSheet();
      }
    });
  }

  Future<void> _load() async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    setState(() => _loading = true);
    final db = ref.read(appDatabaseProvider);
    final dio = ref.read(dioProvider);

    try {
      final res = await dio.get('/expenses');
      final remoteItems = res.data['data']['items'] as List? ?? [];
      for (final raw in remoteItems) {
        final m = Map<String, dynamic>.from(raw as Map);
        await db.into(db.localExpenses).insertOnConflictUpdate(
              LocalExpensesCompanion.insert(
                id: m['id'].toString(),
                businessId: biz.id,
                categoryId: Value(m['categoryId']?.toString()),
                categoryName: Value((m['categoryName'] ?? 'General').toString()),
                vendorId: Value(m['vendorId']?.toString()),
                vendorName: Value(m['vendorName']?.toString()),
                title: (m['title'] ?? 'Expense').toString(),
                amountPaise: (m['amountPaise'] as num?)?.toInt() ?? 0,
                paymentMode: Value((m['paymentMode'] ?? 'CASH').toString()),
                expenseDate: (m['expenseDate'] ?? DateTime.now().toIso8601String().substring(0, 10))
                    .toString()
                    .substring(0, 10),
                notes: Value(m['notes']?.toString()),
                syncStatus: const Value('SYNCED'),
                version: Value((m['version'] as num?)?.toInt() ?? 1),
              ),
            );
      }
      final vRes = await dio.get('/expenses/vendors');
      for (final raw in (vRes.data['data'] as List? ?? [])) {
        final m = Map<String, dynamic>.from(raw as Map);
        await db.into(db.localVendors).insertOnConflictUpdate(
              LocalVendorsCompanion.insert(
                id: m['id'].toString(),
                businessId: biz.id,
                name: m['name'].toString(),
                phone: Value(m['phone']?.toString()),
                email: Value(m['email']?.toString()),
                gstin: Value(m['gstin']?.toString()),
                address: Value(m['address']?.toString()),
              ),
            );
      }
    } catch (_) {
      // Offline mode continues using local Drift cache cleanly.
    }

    final localRows = await (db.select(db.localExpenses)
          ..where((t) => t.businessId.equals(biz.id) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.expenseDate)]))
        .get();
    final vendorRows = await (db.select(db.localVendors)
          ..where((t) => t.businessId.equals(biz.id))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();

    if (mounted) {
      setState(() {
        _items = localRows;
        _vendors = vendorRows;
        _loading = false;
      });
    }
  }

  Future<void> _openAddExpenseSheet() async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String categoryName = 'Rent';
    String mode = 'CASH';
    String? vendorId;
    String dateStr = DateTime.now().toIso8601String().substring(0, 10);

    const categories = ['Rent', 'Utilities', 'Salaries', 'Inventory Purchase', 'Travel', 'Maintenance', 'Marketing', 'Other'];
    const modes = ['CASH', 'UPI', 'BANK_TRANSFER', 'CARD', 'CHEQUE', 'OTHER'];

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Record Business Expense', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Expense Title *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Amount (₹) *', prefixText: '₹ '),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: categoryName,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setModalState(() => categoryName = v ?? 'Rent'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: mode,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Payment Mode'),
                  items: modes.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                  onChanged: (v) => setModalState(() => mode = v ?? 'CASH'),
                ),
                if (_vendors.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    value: vendorId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Vendor (Optional)'),
                    items: [
                      const DropdownMenuItem<String?>(value: null, child: Text('No specific vendor')),
                      ..._vendors.map((v) => DropdownMenuItem<String?>(value: v.id, child: Text(v.name))),
                    ],
                    onChanged: (v) => setModalState(() => vendorId = v),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(labelText: 'Notes / Bill Ref'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    final amt = double.tryParse(amountCtrl.text.trim()) ?? 0;
                    if (titleCtrl.text.trim().isEmpty || amt <= 0) return;
                    Navigator.pop(ctx, true);
                  },
                  child: const Text('Save Expense'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (saved == true) {
      final paise = ((double.tryParse(amountCtrl.text.trim()) ?? 0) * 100).round();
      final id = _uuid.v4();
      final vendorName = _vendors.where((v) => v.id == vendorId).firstOrNull?.name;
      final db = ref.read(appDatabaseProvider);
      await db.into(db.localExpenses).insertOnConflictUpdate(
            LocalExpensesCompanion.insert(
              id: id,
              businessId: biz.id,
              categoryName: Value(categoryName),
              vendorId: Value(vendorId),
              vendorName: Value(vendorName),
              title: titleCtrl.text.trim(),
              amountPaise: paise,
              paymentMode: Value(mode),
              expenseDate: dateStr,
              notes: Value(notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim()),
              syncStatus: const Value('PENDING'),
            ),
          );
      await db.into(db.syncOutbox).insert(
            SyncOutboxCompanion.insert(
              operationId: _uuid.v4(),
              businessId: biz.id,
              entityType: 'expense',
              entityId: id,
              action: 'CREATE',
              payloadJson: jsonEncode({
                'id': id,
                'vendorId': vendorId,
                'title': titleCtrl.text.trim(),
                'amountPaise': paise,
                'paymentMode': mode,
                'expenseDate': dateStr,
                'notes': notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
              }),
            ),
          );
      try {
        await ref.read(dioProvider).post('/expenses', data: {
          'id': id,
          'vendorId': vendorId,
          'title': titleCtrl.text.trim(),
          'amountPaise': paise,
          'paymentMode': mode,
          'expenseDate': dateStr,
          'notes': notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
        });
        await (db.update(db.localExpenses)..where((t) => t.id.equals(id)))
            .write(const LocalExpensesCompanion(syncStatus: Value('SYNCED')));
      } catch (_) {}
      await ref.read(syncControllerProvider.notifier).refreshQueue();
      await _load();
    }
  }

  Future<void> _addVendor() async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Expense Vendor'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Vendor Name *')),
            const SizedBox(height: 10),
            TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add')),
        ],
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      final id = _uuid.v4();
      final db = ref.read(appDatabaseProvider);
      await db.into(db.localVendors).insertOnConflictUpdate(
            LocalVendorsCompanion.insert(
              id: id,
              businessId: biz.id,
              name: nameCtrl.text.trim(),
              phone: Value(phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim()),
            ),
          );
      try {
        await ref.read(dioProvider).post('/expenses/vendors', data: {
          'name': nameCtrl.text.trim(),
          'phone': phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
        });
      } catch (_) {}
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _modeFilter == 'ALL'
        ? _items
        : _items.where((e) => e.paymentMode == _modeFilter).toList();
    final totalPaise = filtered.fold<int>(0, (s, e) => s + e.amountPaise);
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses & Vendors'),
        actions: [
          IconButton(
            tooltip: 'Add Vendor',
            icon: const Icon(Icons.store_mall_directory_outlined),
            onPressed: _addVendor,
          ),
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddExpenseSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Expense'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Filtered Expenses', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        Text(
                          fmt.format(totalPaise / 100),
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.dangerRed),
                        ),
                      ],
                    ),
                    Text('${filtered.length} entries', style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: ['ALL', 'CASH', 'UPI', 'BANK_TRANSFER', 'CARD'].map((m) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(m),
                    selected: _modeFilter == m,
                    onSelected: (_) => setState(() => _modeFilter = m),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: _loading && filtered.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const Center(child: Text('No expenses logged yet. Tap + Add Expense.'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, idx) {
                          final e = filtered[idx];
                          return Card(
                            child: ListTile(
                              title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                              subtitle: Text(
                                '${e.categoryName} • ${e.expenseDate} • ${e.paymentMode}${e.vendorName != null ? ' • ${e.vendorName}' : ''}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    fmt.format(e.amountPaise / 100),
                                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.dangerRed),
                                  ),
                                  Text(
                                    e.syncStatus,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: e.syncStatus == 'SYNCED' ? AppColors.successGreen : AppColors.warningOrange,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
