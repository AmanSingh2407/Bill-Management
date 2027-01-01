import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/database/app_database.dart';
import '../../../core/entitlements/entitlement_service.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../business/presentation/business_controller.dart';

class BranchesWarehousesScreen extends ConsumerStatefulWidget {
  const BranchesWarehousesScreen({super.key});

  @override
  ConsumerState<BranchesWarehousesScreen> createState() =>
      _BranchesWarehousesScreenState();
}

class _BranchesWarehousesScreenState
    extends ConsumerState<BranchesWarehousesScreen> {
  List<LocalBranche> _branches = const [];
  List<LocalWarehouse> _warehouses = const [];

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    final db = ref.read(appDatabaseProvider);
    final dio = ref.read(dioProvider);
    try {
      final [bRes, wRes] = await Future.wait([dio.get('/branches'), dio.get('/warehouses')]);
      for (final raw in (bRes.data['data'] as List? ?? [])) {
        final m = Map<String, dynamic>.from(raw as Map);
        await db.into(db.localBranches).insertOnConflictUpdate(
              LocalBranchesCompanion.insert(
                id: m['id'].toString(),
                businessId: biz.id,
                code: m['code'].toString(),
                name: m['name'].toString(),
                city: Value(m['city']?.toString()),
                isHeadOffice: Value(m['is_head_office'] == 1),
              ),
            );
      }
      for (final raw in (wRes.data['data'] as List? ?? [])) {
        final m = Map<String, dynamic>.from(raw as Map);
        await db.into(db.localWarehouses).insertOnConflictUpdate(
              LocalWarehousesCompanion.insert(
                id: m['id'].toString(),
                businessId: biz.id,
                branchId: Value(m['branch_id']?.toString()),
                code: m['code'].toString(),
                name: m['name'].toString(),
                address: Value(m['address']?.toString()),
                isPrimary: Value(m['is_primary'] == 1),
              ),
            );
      }
    } catch (_) {}

    final bs = await (db.select(db.localBranches)..where((t) => t.businessId.equals(biz.id))).get();
    final ws = await (db.select(db.localWarehouses)..where((t) => t.businessId.equals(biz.id))).get();
    if (mounted) setState(() { _branches = bs; _warehouses = ws; });
  }

  Future<void> _addBranchOrWarehouse(bool isBranch) async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isBranch ? 'Add Branch' : 'Add Warehouse'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Code * (e.g. BR-02 / WH-01)')),
            const SizedBox(height: 10),
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name *')),
            const SizedBox(height: 10),
            TextField(controller: locCtrl, decoration: InputDecoration(labelText: isBranch ? 'City' : 'Address')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Create')),
        ],
      ),
    );
    if (ok == true && codeCtrl.text.trim().isNotEmpty && nameCtrl.text.trim().isNotEmpty) {
      final db = ref.read(appDatabaseProvider);
      try {
        if (isBranch) {
          final res = await ref.read(dioProvider).post('/branches', data: {
            'code': codeCtrl.text.trim(),
            'name': nameCtrl.text.trim(),
            'city': locCtrl.text.trim().isEmpty ? null : locCtrl.text.trim(),
          });
          await db.into(db.localBranches).insertOnConflictUpdate(
                LocalBranchesCompanion.insert(
                  id: res.data['data']['id'].toString(),
                  businessId: biz.id,
                  code: codeCtrl.text.trim().toUpperCase(),
                  name: nameCtrl.text.trim(),
                  city: Value(locCtrl.text.trim()),
                ),
              );
        } else {
          final res = await ref.read(dioProvider).post('/warehouses', data: {
            'code': codeCtrl.text.trim(),
            'name': nameCtrl.text.trim(),
            'address': locCtrl.text.trim().isEmpty ? null : locCtrl.text.trim(),
          });
          await db.into(db.localWarehouses).insertOnConflictUpdate(
                LocalWarehousesCompanion.insert(
                  id: res.data['data']['id'].toString(),
                  businessId: biz.id,
                  code: codeCtrl.text.trim().toUpperCase(),
                  name: nameCtrl.text.trim(),
                  address: Value(locCtrl.text.trim()),
                ),
              );
        }
        await _load();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Plan upgrade or server needed: $e'), backgroundColor: AppColors.warningOrange),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ent = ref.watch(entitlementControllerProvider);
    if (!ent.hasFeature('branches.management') && !ent.hasFeature('warehouses.management')) {
      return Scaffold(
        appBar: AppBar(title: const Text('Branches & Warehouses')),
        body: const UpgradePromptCard(featureName: 'Multi-Branch & Multi-Warehouse'),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Branches & Warehouses'),
          actions: [IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load)],
          bottom: const TabBar(tabs: [Tab(text: 'Branches'), Tab(text: 'Warehouses')]),
        ),
        body: TabBarView(
          children: [
            Scaffold(
              floatingActionButton: FloatingActionButton.extended(
                onPressed: () => _addBranchOrWarehouse(true),
                icon: const Icon(Icons.add_business_outlined),
                label: const Text('Add Branch'),
              ),
              body: _branches.isEmpty
                  ? const Center(child: Text('No branches configured yet.'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _branches.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final b = _branches[idx];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.storefront_outlined),
                            title: Text('${b.name} (${b.code})'),
                            subtitle: Text(b.city ?? 'Main Location'),
                            trailing: b.isHeadOffice ? const Chip(label: Text('HQ')) : null,
                          ),
                        );
                      },
                    ),
            ),
            Scaffold(
              floatingActionButton: FloatingActionButton.extended(
                onPressed: () => _addBranchOrWarehouse(false),
                icon: const Icon(Icons.warehouse_outlined),
                label: const Text('Add Warehouse'),
              ),
              body: _warehouses.isEmpty
                  ? const Center(child: Text('No warehouses configured yet.'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _warehouses.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final w = _warehouses[idx];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.warehouse_outlined),
                            title: Text('${w.name} (${w.code})'),
                            subtitle: Text(w.address ?? 'Inventory Store'),
                            trailing: w.isPrimary ? const Chip(label: Text('Primary')) : null,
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

class AccountingScreen extends ConsumerStatefulWidget {
  const AccountingScreen({super.key});

  @override
  ConsumerState<AccountingScreen> createState() => _AccountingScreenState();
}

class _AccountingScreenState extends ConsumerState<AccountingScreen> {
  List<LocalAccount> _accounts = const [];
  List<Map<String, dynamic>> _entries = const [];
  bool _loading = false;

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
      final [accRes, jeRes] = await Future.wait([
        dio.get('/accounting/accounts'),
        dio.get('/accounting/journal-entries'),
      ]);
      for (final raw in (accRes.data['data'] as List? ?? [])) {
        final m = Map<String, dynamic>.from(raw as Map);
        await db.into(db.localAccounts).insertOnConflictUpdate(
              LocalAccountsCompanion.insert(
                id: m['id'].toString(),
                businessId: biz.id,
                code: m['code'].toString(),
                name: m['name'].toString(),
                accountType: m['accountType'].toString(),
                balancePaise: Value((m['balancePaise'] as num?)?.toInt() ?? 0),
                isSystem: Value(m['isSystem'] == true),
              ),
            );
      }
      if (mounted) {
        setState(() {
          _entries = List<Map<String, dynamic>>.from(
            (jeRes.data['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)),
          );
        });
      }
    } catch (_) {}

    final list = await (db.select(db.localAccounts)
          ..where((t) => t.businessId.equals(biz.id))
          ..orderBy([(t) => OrderingTerm.asc(t.code)]))
        .get();
    if (mounted) setState(() { _accounts = list; _loading = false; });
  }

  Future<void> _postVoucher() async {
    if (_accounts.length < 2) return;
    String debitAccId = _accounts.first.id;
    String creditAccId = _accounts.last.id;
    final amtCtrl = TextEditingController();
    final narCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          title: const Text('Post Balanced Journal Voucher'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: debitAccId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Debit Account'),
                  items: _accounts.map((a) => DropdownMenuItem(value: a.id, child: Text('${a.code} ${a.name}'))).toList(),
                  onChanged: (v) => setModal(() => debitAccId = v ?? debitAccId),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: creditAccId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Credit Account'),
                  items: _accounts.map((a) => DropdownMenuItem(value: a.id, child: Text('${a.code} ${a.name}'))).toList(),
                  onChanged: (v) => setModal(() => creditAccId = v ?? creditAccId),
                ),
                const SizedBox(height: 10),
                TextField(controller: amtCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Amount (₹) *')),
                const SizedBox(height: 10),
                TextField(controller: narCtrl, decoration: const InputDecoration(labelText: 'Narration *')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Post Voucher')),
          ],
        ),
      ),
    );

    if (ok == true) {
      final paise = ((double.tryParse(amtCtrl.text.trim()) ?? 0) * 100).round();
      if (paise <= 0 || narCtrl.text.trim().isEmpty || debitAccId == creditAccId) return;
      try {
        await ref.read(dioProvider).post('/accounting/journal-entries', data: {
          'entryDate': DateTime.now().toIso8601String().substring(0, 10),
          'narration': narCtrl.text.trim(),
          'lines': [
            {'accountId': debitAccId, 'debitPaise': paise, 'creditPaise': 0},
            {'accountId': creditAccId, 'debitPaise': 0, 'creditPaise': paise},
          ],
        });
        await _load();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error posting voucher: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ent = ref.watch(entitlementControllerProvider);
    if (!ent.hasFeature('accounting.basic')) {
      return Scaffold(
        appBar: AppBar(title: const Text('Accounting & Ledger')),
        body: const UpgradePromptCard(featureName: 'Double-Entry Accounting & Trial Balance'),
      );
    }

    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Accounting & General Ledger'),
          actions: [IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load)],
          bottom: const TabBar(tabs: [Tab(text: 'Chart of Accounts'), Tab(text: 'Journal Entries')]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _postVoucher,
          icon: const Icon(Icons.post_add_rounded),
          label: const Text('Journal Entry'),
        ),
        body: _loading && _accounts.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                    itemCount: _accounts.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final a = _accounts[idx];
                      return Card(
                        child: ListTile(
                          title: Text('${a.code} • ${a.name}', style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(a.accountType),
                          trailing: Text(fmt.format(a.balancePaise / 100), style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      );
                    },
                  ),
                  _entries.isEmpty
                      ? const Center(child: Text('No journal vouchers posted yet.'))
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                          itemCount: _entries.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, idx) {
                            final je = _entries[idx];
                            return Card(
                              child: ListTile(
                                title: Text(je['narration'].toString()),
                                subtitle: Text('${je['entry_date']} • ${je['reference_type'] ?? 'VOUCHER'}'),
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
