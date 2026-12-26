import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../business/presentation/business_controller.dart';
import '../data/product_repository.dart';
import '../domain/product_models.dart';
import 'products_controller.dart';
import 'products_screen.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  final _searchCtrl = TextEditingController();
  List<CategoryModel> _items = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final bizId = ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null) return;
    setState(() => _loading = true);
    final list = await ref
        .read(productRepositoryProvider)
        .listCategories(bizId, search: _searchCtrl.text);
    if (mounted) {
      setState(() {
        _items = list;
        _loading = false;
      });
    }
  }

  Future<void> _openEditor([CategoryModel? existing]) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final bizId = ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add Category' : 'Edit Category'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Category Name *'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              await ref.read(productRepositoryProvider).saveCategory(
                    businessId: bizId,
                    existingId: existing?.id,
                    baseVersion: existing?.version,
                    name: nameCtrl.text.trim(),
                    description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
                  );
              await ref.read(productsControllerProvider.notifier).load(syncRemote: false);
              if (ctx.mounted) Navigator.pop(ctx);
              _load();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(title: const Text('Product Categories')),
      body: Column(
        children: [
          Container(
            color: AppColors.surfaceWhite,
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                hintText: 'Search categories (e.g., Electronics, Grocery)...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (_) => _load(),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? const Center(child: Text('No categories yet. Tap Add Category.'))
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final c = _items[i];
                          return Card(
                            child: ListTile(
                              title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                              subtitle: Text('${c.productCount} products'),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ProductsScreen(initialCategoryId: c.id),
                                  ),
                                );
                              },
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined),
                                    onPressed: () => _openEditor(c),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: AppColors.dangerRed),
                                    onPressed: () async {
                                      final bizId =
                                          ref.read(businessControllerProvider).activeBusiness!.id;
                                      await ref
                                          .read(productRepositoryProvider)
                                          .deactivateCategory(bizId, c.id);
                                      _load();
                                    },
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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Category'),
      ),
    );
  }
}

class UnitsScreen extends ConsumerStatefulWidget {
  const UnitsScreen({super.key});

  @override
  ConsumerState<UnitsScreen> createState() => _UnitsScreenState();
}

class _UnitsScreenState extends ConsumerState<UnitsScreen> {
  List<UnitModel> _units = const [];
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
    final list = await ref.read(productRepositoryProvider).listUnits(bizId);
    if (mounted) {
      setState(() {
        _units = list;
        _loading = false;
      });
    }
  }

  Future<void> _addCustomUnit() async {
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final bizId = ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Custom Unit'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: codeCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Code (e.g., BUNDLE) *'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Unit Name (e.g., Bundle) *'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (codeCtrl.text.trim().isEmpty || nameCtrl.text.trim().isEmpty) return;
              await ref
                  .read(productRepositoryProvider)
                  .createCustomUnit(bizId, codeCtrl.text, nameCtrl.text);
              await ref.read(productsControllerProvider.notifier).load(syncRemote: false);
              if (ctx.mounted) Navigator.pop(ctx);
              _load();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(title: const Text('Measurement Units')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _units.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final u = _units[i];
                return Card(
                  child: ListTile(
                    title: Text('${u.code} — ${u.name}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(u.isSystem ? 'System Default' : 'Business Custom Unit'),
                    trailing: u.isSystem
                        ? const Icon(Icons.lock_outline, size: 18, color: AppColors.textSecondary)
                        : IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.dangerRed),
                            onPressed: () async {
                              final bizId =
                                  ref.read(businessControllerProvider).activeBusiness!.id;
                              await ref.read(productRepositoryProvider).deactivateUnit(bizId, u.id);
                              _load();
                            },
                          ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        onPressed: _addCustomUnit,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Custom Unit'),
      ),
    );
  }
}
