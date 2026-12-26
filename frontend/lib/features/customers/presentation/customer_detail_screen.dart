import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_utils.dart';
import '../../business/presentation/business_controller.dart';
import '../data/customer_repository.dart';
import '../domain/customer_models.dart';
import 'customer_form_screen.dart';
import 'customers_controller.dart';

class CustomerDetailScreen extends ConsumerStatefulWidget {
  const CustomerDetailScreen({super.key, required this.customerId});

  final String customerId;

  @override
  ConsumerState<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends ConsumerState<CustomerDetailScreen> {
  CustomerModel? _customer;
  List<CustomerLedgerEntry> _ledger = const [];
  List<Map<String, dynamic>> _invoices = const [];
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
    try {
      final repo = ref.read(customerRepositoryProvider);
      final c = await repo.getCustomerDetail(bizId, widget.customerId);
      final l = await repo.getLedger(bizId, widget.customerId);
      final inv = await repo.getInvoices(bizId, widget.customerId);
      if (mounted) {
        setState(() {
          _customer = c;
          _ledger = l;
          _invoices = inv;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _customer;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: Text(c?.name ?? 'Customer Details'),
        actions: [
          if (c != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CustomerFormScreen(existing: c)),
                );
                _load();
              },
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : c == null
              ? const Center(child: Text('Customer not found'))
              : DefaultTabController(
                  length: 3,
                  child: Column(
                    children: [
                      Container(
                        color: AppColors.surfaceWhite,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: AppColors.primaryNavy,
                                  child: Text(
                                    c.name.substring(0, 1).toUpperCase(),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(c.name,
                                          style: const TextStyle(
                                              fontSize: 17, fontWeight: FontWeight.w700)),
                                      Text(
                                        '${c.customerType}${c.phone != null ? ' • ${c.phone}' : ''}',
                                        style: const TextStyle(
                                            fontSize: 12.5, color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                if (c.isActive)
                                  OutlinedButton(
                                    onPressed: () async {
                                      final bizId = ref
                                          .read(businessControllerProvider)
                                          .activeBusiness!
                                          .id;
                                      await ref
                                          .read(customerRepositoryProvider)
                                          .deactivateCustomer(bizId, c.id);
                                      await ref
                                          .read(customersControllerProvider.notifier)
                                          .load(syncRemote: false);
                                      if (context.mounted) context.pop();
                                    },
                                    child: const Text('Deactivate'),
                                  )
                                else
                                  ElevatedButton(
                                    onPressed: () async {
                                      final bizId = ref
                                          .read(businessControllerProvider)
                                          .activeBusiness!
                                          .id;
                                      await ref
                                          .read(customerRepositoryProvider)
                                          .restoreCustomer(bizId, c.id);
                                      await ref
                                          .read(customersControllerProvider.notifier)
                                          .load(syncRemote: false);
                                      _load();
                                    },
                                    child: const Text('Restore'),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                _MiniStat(label: 'Invoices', value: '${c.totalInvoices}'),
                                _MiniStat(
                                    label: 'Billed',
                                    value: MoneyUtils.formatPaise(c.totalBilledPaise)),
                                _MiniStat(
                                    label: 'Outstanding',
                                    value: MoneyUtils.formatPaise(c.outstandingPaise)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const TabBar(
                        tabs: [
                          Tab(text: 'Profile'),
                          Tab(text: 'Invoices'),
                          Tab(text: 'Ledger'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            ListView(
                              padding: const EdgeInsets.all(16),
                              children: [
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _DetailLine('Email', c.email ?? '-'),
                                        _DetailLine('GSTIN', c.gstin ?? '-'),
                                        _DetailLine('City', c.city ?? '-'),
                                        _DetailLine(
                                            'Billing Address', c.billingAddress?.line1 ?? '-'),
                                        _DetailLine('Notes', c.notes ?? '-'),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            _invoices.isEmpty
                                ? const Center(child: Text('No invoices for this customer yet.'))
                                : ListView.builder(
                                    padding: const EdgeInsets.all(16),
                                    itemCount: _invoices.length,
                                    itemBuilder: (_, i) {
                                      final inv = _invoices[i];
                                      return Card(
                                        child: ListTile(
                                          title: Text(
                                              (inv['invoice_number'] ?? inv['temp_local_number'] ?? 'Draft').toString()),
                                          subtitle: Text('${inv['status']} • ${inv['issue_date']}'),
                                          trailing: Text(MoneyUtils.formatPaise(
                                              ((inv['grand_total_paise'] ?? 0) as num).toInt())),
                                        ),
                                      );
                                    },
                                  ),
                            _ledger.isEmpty
                                ? const Center(child: Text('No ledger entries yet.'))
                                : ListView.builder(
                                    padding: const EdgeInsets.all(16),
                                    itemCount: _ledger.length,
                                    itemBuilder: (_, i) {
                                      final l = _ledger[i];
                                      return Card(
                                        child: ListTile(
                                          title: Text(l.description ?? l.entryType),
                                          subtitle: Text(l.entryDate),
                                          trailing: Text(
                                            MoneyUtils.formatPaise(l.runningBalancePaise),
                                            style: const TextStyle(fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                      );
                                    },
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

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderSlate),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            const SizedBox(height: 2),
            Text(value,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
