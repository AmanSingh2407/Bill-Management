import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_utils.dart';
import '../../business/presentation/business_controller.dart';
import '../data/customer_repository.dart';
import '../domain/customer_models.dart';
import 'customers_controller.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key, this.selectionMode = false});

  /// When true (e.g., called from Invoice Creation), tapping a customer returns it via Navigator.pop.
  final bool selectionMode;

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(customersControllerProvider.notifier).load());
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
        title: const Text('Import Customers (CSV)'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Columns: name,customer_type,mobile,email,gstin,address,city,state,pincode',
                style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: csvCtrl,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: 'name,customer_type,mobile,city\nAsha Traders,BUSINESS,+919876543210,Pune',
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
                    .read(customerRepositoryProvider)
                    .bulkImportCsv(bizId, csvCtrl.text);
                if (ctx.mounted) Navigator.pop(ctx);
                await ref.read(customersControllerProvider.notifier).load();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Imported ${res['importedCount']} customers (${res['errorCount']} errors).'),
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
    final csv = await ref.read(customerRepositoryProvider).exportCsv(bizId);
    await Share.share(csv, subject: 'Customers Export CSV');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(customersControllerProvider);
    final ctrl = ref.read(customersControllerProvider.notifier);

    final body = Column(
      children: [
        Container(
          color: AppColors.surfaceWhite,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: 'Search name, mobile, GSTIN, city...',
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
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (v) {
                      if (v == 'import') _openImportDialog();
                      if (v == 'export') _exportCsv();
                      if (v == 'toggle_inactive') {
                        ctrl.setFilters(showInactive: !state.showInactive);
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'import', child: Text('Import CSV')),
                      const PopupMenuItem(value: 'export', child: Text('Export CSV')),
                      PopupMenuItem(
                        value: 'toggle_inactive',
                        child: Text(state.showInactive ? 'Hide Inactive' : 'Show Inactive'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final entry in const [
                      ('ALL', 'All'),
                      ('INDIVIDUAL', 'Individual'),
                      ('BUSINESS', 'Business'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(entry.$2),
                          selected: state.customerType == entry.$1,
                          onSelected: (_) => ctrl.setFilters(customerType: entry.$1),
                        ),
                      ),
                    const SizedBox(width: 8),
                    DropdownButton<String>(
                      value: state.sortBy,
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(value: 'name', child: Text('Sort: Name')),
                        DropdownMenuItem(value: 'balance_desc', child: Text('Sort: Balance')),
                        DropdownMenuItem(value: 'recent', child: Text('Sort: Recent')),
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
            child: state.isLoading && state.customers.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : state.customers.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(24),
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                children: [
                                  const Icon(Icons.people_outline_rounded,
                                      size: 46, color: AppColors.primaryNavy),
                                  const SizedBox(height: 12),
                                  const Text('No customers found',
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Add customers offline or online to manage GSTINs, ledgers, and fast billing.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: () async {
                                      await context.push('/customers/new');
                                      ctrl.load(syncRemote: false);
                                    },
                                    icon: const Icon(Icons.person_add_alt_1_rounded),
                                    label: const Text('Add Customer'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: state.customers.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (ctx, idx) {
                          final c = state.customers[idx];
                          return _CustomerCard(
                            customer: c,
                            onTap: () async {
                              if (widget.selectionMode) {
                                Navigator.pop(context, c);
                                return;
                              }
                              await context.push('/customers/${c.id}');
                              ctrl.load(syncRemote: false);
                            },
                          );
                        },
                      ),
          ),
        ),
      ],
    );

    if (widget.selectionMode) {
      return Scaffold(
        backgroundColor: AppColors.lightBackground,
        appBar: AppBar(title: const Text('Select Customer')),
        body: body,
      );
    }

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        onPressed: () async {
          await context.push('/customers/new');
          ctrl.load(syncRemote: false);
        },
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add Customer'),
      ),
    );
  }
}

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({required this.customer, required this.onTap});

  final CustomerModel customer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: customer.isActive
                    ? AppColors.primaryNavy.withValues(alpha: 0.1)
                    : AppColors.borderSlate,
                child: Text(
                  customer.name.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryNavy,
                  ),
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
                            customer.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (customer.syncStatus == 'PENDING')
                          const Padding(
                            padding: EdgeInsets.only(left: 6),
                            child: Icon(Icons.cloud_upload_outlined,
                                size: 16, color: AppColors.warningOrange),
                          ),
                        if (!customer.isActive)
                          Container(
                            margin: const EdgeInsets.only(left: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.dangerRed.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Text(
                              'INACTIVE',
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.dangerRed),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        if (customer.phone != null && customer.phone!.isNotEmpty) customer.phone!,
                        if (customer.city != null && customer.city!.isNotEmpty) customer.city!,
                        customer.customerType == 'BUSINESS' ? 'Business' : 'Individual',
                      ].join(' • '),
                      style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                    ),
                    if (customer.gstin != null && customer.gstin!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          'GSTIN: ${customer.gstin}',
                          style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.successGreen),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    MoneyUtils.formatPaise(customer.currentBalancePaise),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                      color: customer.currentBalancePaise > 0
                          ? AppColors.warningOrange
                          : AppColors.textPrimary,
                    ),
                  ),
                  const Text('Balance',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
