import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/entitlements/entitlement_service.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../business/presentation/business_controller.dart';

class IndustryModulesScreen extends ConsumerStatefulWidget {
  const IndustryModulesScreen({super.key});

  @override
  ConsumerState<IndustryModulesScreen> createState() => _IndustryModulesScreenState();
}

class _IndustryModulesScreenState extends ConsumerState<IndustryModulesScreen> {
  static const _uuid = Uuid();
  String _catSearch = '';
  List<LocalCustomField> _customFields = const [];
  String _entityFilter = 'PRODUCT';

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(entitlementControllerProvider.notifier).loadAll(syncRemote: true);
      await _loadCustomFields();
    });
  }

  Future<void> _loadCustomFields() async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    final db = ref.read(appDatabaseProvider);
    final dio = ref.read(dioProvider);
    try {
      final res = await dio.get('/custom-fields');
      final rows = res.data['data'] as List? ?? [];
      for (final raw in rows) {
        final m = Map<String, dynamic>.from(raw as Map);
        await db.into(db.localCustomFields).insertOnConflictUpdate(
              LocalCustomFieldsCompanion.insert(
                id: m['id'].toString(),
                businessId: biz.id,
                entityType: m['entityType'].toString(),
                fieldKey: m['fieldKey'].toString(),
                label: m['label'].toString(),
                fieldType: Value(m['fieldType'].toString()),
                optionsJson: Value(jsonEncode(m['options'] ?? const [])),
                isRequired: Value(m['isRequired'] == true),
                showOnInvoice: Value(m['showOnInvoice'] == true),
                sortOrder: Value((m['sortOrder'] as num?)?.toInt() ?? 0),
              ),
            );
      }
    } catch (_) {}
    final list = await (db.select(db.localCustomFields)
          ..where((t) => t.businessId.equals(biz.id))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
    if (mounted) setState(() => _customFields = list);
  }

  Future<void> _addCustomField() async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    final labelCtrl = TextEditingController();
    final keyCtrl = TextEditingController();
    final optionsCtrl = TextEditingController();
    String fieldType = 'TEXT';
    String entityType = _entityFilter;
    bool isRequired = false;
    bool showOnInvoice = false;

    const entityTypes = ['PRODUCT', 'CUSTOMER', 'SUPPLIER', 'INVOICE', 'PURCHASE', 'SERVICE', 'JOB_CARD'];
    const fieldTypes = [
      'TEXT', 'LONG_TEXT', 'INTEGER', 'DECIMAL', 'DATE', 'DATETIME',
      'DROPDOWN', 'MULTI_SELECT', 'CHECKBOX', 'BOOLEAN', 'EMAIL', 'PHONE', 'URL', 'IMAGE', 'FILE'
    ];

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
                const Text('Create Dynamic Custom Field', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: entityType,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Target Entity'),
                  items: entityTypes.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setModal(() => entityType = v ?? 'PRODUCT'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: labelCtrl,
                  decoration: const InputDecoration(labelText: 'Field Label * (e.g. IMEI / Drug Schedule)'),
                  onChanged: (val) {
                    if (keyCtrl.text.isEmpty || keyCtrl.text == val.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')) {
                      keyCtrl.text = val.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: keyCtrl,
                  decoration: const InputDecoration(labelText: 'Field Key * (lowercase_snake)'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: fieldType,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Field Type'),
                  items: fieldTypes.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
                  onChanged: (v) => setModal(() => fieldType = v ?? 'TEXT'),
                ),
                if (fieldType == 'DROPDOWN' || fieldType == 'MULTI_SELECT') ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: optionsCtrl,
                    decoration: const InputDecoration(labelText: 'Options (comma separated)'),
                  ),
                ],
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Required Field'),
                  value: isRequired,
                  onChanged: (v) => setModal(() => isRequired = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show on Printed Invoice'),
                  value: showOnInvoice,
                  onChanged: (v) => setModal(() => showOnInvoice = v),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    if (labelCtrl.text.trim().isEmpty) return;
                    Navigator.pop(ctx, true);
                  },
                  child: const Text('Save Custom Field'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true) {
      final fKey = keyCtrl.text.trim().isEmpty
          ? labelCtrl.text.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')
          : keyCtrl.text.trim();
      final opts = optionsCtrl.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final id = _uuid.v4();
      final db = ref.read(appDatabaseProvider);
      await db.into(db.localCustomFields).insertOnConflictUpdate(
            LocalCustomFieldsCompanion.insert(
              id: id,
              businessId: biz.id,
              entityType: entityType,
              fieldKey: fKey,
              label: labelCtrl.text.trim(),
              fieldType: Value(fieldType),
              optionsJson: Value(jsonEncode(opts)),
              isRequired: Value(isRequired),
              showOnInvoice: Value(showOnInvoice),
            ),
          );
      try {
        await ref.read(dioProvider).post('/custom-fields', data: {
          'entityType': entityType,
          'fieldKey': fKey,
          'label': labelCtrl.text.trim(),
          'fieldType': fieldType,
          'options': opts,
          'isRequired': isRequired,
          'showOnInvoice': showOnInvoice,
        });
      } catch (_) {}
      await _loadCustomFields();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ent = ref.watch(entitlementControllerProvider);
    final activeBiz = ref.watch(businessControllerProvider).activeBusiness;
    final filteredCats = ent.categories.where((c) {
      if (_catSearch.isEmpty) return true;
      final q = _catSearch.toLowerCase();
      return c.name.toLowerCase().contains(q) ||
          c.industryGroup.toLowerCase().contains(q) ||
          c.code.toLowerCase().contains(q);
    }).toList();
    final filteredFields = _customFields.where((f) => f.entityType == _entityFilter).toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Industry Modules & Custom Fields'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Enabled Modules'),
              Tab(text: '35 Business Categories'),
              Tab(text: 'Custom Fields Engine'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: MODULE TOGGLES
            ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: ent.modules.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, idx) {
                final m = ent.modules[idx];
                return Card(
                  child: SwitchListTile(
                    title: Text(m.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      m.allowedByPlan
                          ? 'Entitlement: ${m.entitlement}'
                          : 'Upgrade plan required (${m.entitlement})',
                      style: TextStyle(
                        fontSize: 12,
                        color: m.allowedByPlan ? AppColors.textSecondary : AppColors.warningOrange,
                      ),
                    ),
                    value: m.enabled && m.allowedByPlan,
                    onChanged: m.allowedByPlan
                        ? (v) => ref.read(entitlementControllerProvider.notifier).toggleModule(m.key, v)
                        : null,
                  ),
                );
              },
            ),

            // TAB 2: 35 UNIVERSAL CATEGORIES
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search 35 industry categories (e.g. Pharmacy, Restaurant, Salon)...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                    onChanged: (v) => setState(() => _catSearch = v),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: filteredCats.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final cat = filteredCats[idx];
                      final isSelected = activeBiz?.category == cat.code;
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: isSelected ? AppColors.secondaryBlue : AppColors.borderSlate,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: ListTile(
                          title: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(
                            '${cat.industryGroup} • Default modules: ${cat.defaultModules.join(', ')}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: isSelected
                              ? const Chip(label: Text('Active'))
                              : OutlinedButton(
                                  onPressed: () async {
                                    await ref
                                        .read(entitlementControllerProvider.notifier)
                                        .applyCategory(cat.code);
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Applied ${cat.name} configuration')),
                                      );
                                    }
                                  },
                                  child: const Text('Apply'),
                                ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            // TAB 3: DYNAMIC CUSTOM FIELDS
            Scaffold(
              floatingActionButton: FloatingActionButton.extended(
                onPressed: _addCustomField,
                icon: const Icon(Icons.add_rounded),
                label: const Text('New Field'),
              ),
              body: Column(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                    child: Row(
                      children: ['PRODUCT', 'CUSTOMER', 'SUPPLIER', 'INVOICE', 'PURCHASE', 'SERVICE', 'JOB_CARD']
                          .map((et) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(et),
                                  selected: _entityFilter == et,
                                  onSelected: (_) => setState(() => _entityFilter = et),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                  Expanded(
                    child: filteredFields.isEmpty
                        ? Center(child: Text('No custom fields configured for $_entityFilter yet.'))
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                            itemCount: filteredFields.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 8),
                            itemBuilder: (_, idx) {
                              final f = filteredFields[idx];
                              return Card(
                                child: ListTile(
                                  title: Text(f.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  subtitle: Text('Key: ${f.fieldKey} • Type: ${f.fieldType}'),
                                  trailing: Wrap(
                                    spacing: 4,
                                    children: [
                                      if (f.isRequired) const Chip(label: Text('Req', style: TextStyle(fontSize: 10))),
                                      if (f.showOnInvoice) const Chip(label: Text('PDF', style: TextStyle(fontSize: 10))),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
