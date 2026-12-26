import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_utils.dart';
import '../domain/invoice_models.dart';
import 'invoice_prep_screen.dart';
import 'invoices_controller.dart';

class InvoicesListScreen extends ConsumerStatefulWidget {
  const InvoicesListScreen({super.key});

  @override
  ConsumerState<InvoicesListScreen> createState() => _InvoicesListScreenState();
}

class _InvoicesListScreenState extends ConsumerState<InvoicesListScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(invoicesControllerProvider.notifier).load());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(invoicesControllerProvider);
    final ctrl = ref.read(invoicesControllerProvider.notifier);
    final s = ref.watch(stringsProvider);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: Column(
        children: [
          Container(
            color: AppColors.surfaceWhite,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search invoice #, temp draft ID, customer, or item...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchCtrl.clear();
                              ctrl.setFilter(search: '');
                            },
                          )
                        : null,
                  ),
                  onChanged: (v) => ctrl.setFilter(search: v),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final s in const ['ALL', 'DRAFT', 'UNPAID', 'PARTIALLY_PAID', 'PAID'])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(s == 'ALL' ? 'All' : s.replaceAll('_', ' ')),
                            selected: state.statusFilter == s,
                            onSelected: (_) => ctrl.setFilter(status: s),
                          ),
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
              child: state.isLoading && state.invoices.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : state.invoices.isEmpty
                      ? ListView(
                          padding: const EdgeInsets.all(24),
                          children: [
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  children: [
                                    const Icon(Icons.receipt_long_outlined,
                                        size: 46, color: AppColors.primaryNavy),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'No Invoices or Drafts Yet',
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Prepare local GST / Non-GST invoice drafts offline with barcode scan, catalog items, or manual entry.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: AppColors.textSecondary),
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton.icon(
                                      onPressed: () async {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => const InvoicePrepScreen(),
                                          ),
                                        );
                                        ctrl.load(syncRemote: false);
                                      },
                                      icon: const Icon(Icons.add_rounded),
                                      label: const Text('Prepare New Invoice'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: state.invoices.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (_, idx) {
                            final inv = state.invoices[idx];
                            return _InvoiceCard(
                              invoice: inv,
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => InvoicePrepScreen(existingInvoiceId: inv.id),
                                  ),
                                );
                                ctrl.load(syncRemote: false);
                              },
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        onPressed: () => context.push('/invoices/new'),
        icon: const Icon(Icons.add_rounded),
        label: Text(s.t('prepareInvoice')),
      ),
    );
  }
}

class _InvoiceCard extends StatelessWidget {
  const _InvoiceCard({required this.invoice, required this.onTap});

  final InvoiceDraftModel invoice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isPendingSync = invoice.syncStatus != 'SYNCED';
    final syncColor = invoice.syncStatus == 'CONFLICT'
        ? AppColors.dangerRed
        : (isPendingSync ? AppColors.warningOrange : AppColors.successGreen);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      invoice.displayNumber,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primaryNavy.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      invoice.status.replaceAll('_', ' '),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      invoice.customerName ?? 'Walk-in / Unassigned Customer',
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    MoneyUtils.formatPaise(invoice.grandTotalPaise),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    '${DateFormat('dd MMM yyyy').format(invoice.issueDate)} • ${invoice.items.length} item(s)',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const Spacer(),
                  Icon(
                    invoice.syncStatus == 'SYNCED'
                        ? Icons.cloud_done_rounded
                        : Icons.cloud_upload_outlined,
                    size: 14,
                    color: syncColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    invoice.syncStatus == 'SYNCED'
                        ? 'Synced'
                        : (invoice.syncStatus == 'CONFLICT' ? 'Conflict' : 'Pending Sync'),
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: syncColor),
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
