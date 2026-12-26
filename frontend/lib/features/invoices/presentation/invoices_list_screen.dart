import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_utils.dart';
import '../domain/invoice_models.dart';
import 'invoice_detail_screen.dart';
import 'invoice_pdf_viewer_screen.dart';
import 'invoice_prep_screen.dart';
import 'invoices_controller.dart';

class InvoicesListScreen extends ConsumerStatefulWidget {
  const InvoicesListScreen({super.key, this.initialTypeFilter});

  final String? initialTypeFilter;

  @override
  ConsumerState<InvoicesListScreen> createState() => _InvoicesListScreenState();
}

class _InvoicesListScreenState extends ConsumerState<InvoicesListScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final ctrl = ref.read(invoicesControllerProvider.notifier);
      if (widget.initialTypeFilter != null) {
        await ctrl.setFilter(typeFilter: widget.initialTypeFilter);
      } else {
        await ctrl.load();
      }
    });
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
      appBar: widget.initialTypeFilter != null
          ? AppBar(title: Text(widget.initialTypeFilter!.replaceAll('_', ' ')))
          : null,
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
                      for (final st in const [
                        'ALL',
                        'DRAFT',
                        'UNPAID',
                        'PARTIALLY_PAID',
                        'PAID',
                        'OVERDUE',
                        'CANCELLED'
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(st == 'ALL' ? 'All' : st.replaceAll('_', ' ')),
                            selected: state.statusFilter == st,
                            onSelected: (_) => ctrl.setFilter(status: st),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      DropdownButton<String>(
                        value: state.typeFilter,
                        underline: const SizedBox.shrink(),
                        isDense: true,
                        items: const [
                          DropdownMenuItem(value: 'ALL', child: Text('All Doc Types')),
                          DropdownMenuItem(value: 'GST_TAX_INVOICE', child: Text('GST Tax Invoice')),
                          DropdownMenuItem(value: 'BILL_OF_SUPPLY', child: Text('Bill of Supply')),
                          DropdownMenuItem(value: 'NON_GST_INVOICE', child: Text('Non-GST Invoice')),
                          DropdownMenuItem(value: 'QUOTATION', child: Text('Quotation')),
                          DropdownMenuItem(value: 'PROFORMA_INVOICE', child: Text('Proforma Invoice')),
                          DropdownMenuItem(value: 'CREDIT_NOTE', child: Text('Credit Note')),
                          DropdownMenuItem(value: 'DEBIT_NOTE', child: Text('Debit Note')),
                          DropdownMenuItem(value: 'DELIVERY_CHALLAN', child: Text('Delivery Challan')),
                          DropdownMenuItem(value: 'PAYMENT_RECEIPT', child: Text('Payment Receipt')),
                        ],
                        onChanged: (v) => ctrl.setFilter(typeFilter: v ?? 'ALL'),
                      ),
                      const SizedBox(width: 12),
                      DropdownButton<String>(
                        value: state.sortBy,
                        underline: const SizedBox.shrink(),
                        isDense: true,
                        items: const [
                          DropdownMenuItem(value: 'UPDATED_DESC', child: Text('Recently Updated')),
                          DropdownMenuItem(value: 'DATE_DESC', child: Text('Newest Date')),
                          DropdownMenuItem(value: 'AMOUNT_DESC', child: Text('Highest Amount')),
                          DropdownMenuItem(value: 'AMOUNT_ASC', child: Text('Lowest Amount')),
                        ],
                        onChanged: (v) => ctrl.setFilter(sortBy: v ?? 'UPDATED_DESC'),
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
                              onTapPdf: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => InvoicePdfViewerScreen(invoice: inv),
                                  ),
                                );
                              },
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => InvoiceDetailScreen(invoiceId: inv.id),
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
  const _InvoiceCard({required this.invoice, required this.onTap, required this.onTapPdf});

  final InvoiceDraftModel invoice;
  final VoidCallback onTap;
  final VoidCallback onTapPdf;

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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          invoice.displayNumber,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          invoice.invoiceType.replaceAll('_', ' '),
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'PDF / Print / Share',
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
                    onPressed: onTapPdf,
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
