import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_utils.dart';
import '../../business/presentation/business_controller.dart';
import '../data/invoice_repository.dart';
import '../domain/invoice_models.dart';
import 'invoices_controller.dart';

class PaymentsListScreen extends ConsumerStatefulWidget {
  const PaymentsListScreen({super.key});

  @override
  ConsumerState<PaymentsListScreen> createState() => _PaymentsListScreenState();
}

class _PaymentsListScreenState extends ConsumerState<PaymentsListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(invoicesControllerProvider.notifier).load(syncRemote: false));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(invoicesControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(title: const Text('Local & Synced Payments')),
      body: state.payments.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No payments recorded yet. Open an invoice draft or tap + Record Payment.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.payments.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, idx) {
                final p = state.payments[idx];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.successGreen.withValues(alpha: 0.12),
                      child: const Icon(Icons.payments_outlined, color: AppColors.successGreen),
                    ),
                    title: Text(
                      '${MoneyUtils.formatPaise(p.amountPaise)} • ${p.mode.replaceAll('_', ' ')}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${DateFormat('dd MMM yyyy, hh:mm a').format(p.paidAt.toLocal())}${p.referenceNo != null ? " • Ref: ${p.referenceNo}" : ""}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: (p.syncStatus == 'SYNCED'
                                ? AppColors.successGreen
                                : AppColors.warningOrange)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        p.sourceLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: p.syncStatus == 'SYNCED'
                              ? AppColors.successGreen
                              : AppColors.warningOrange,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RecordPaymentScreen()),
          );
          ref.read(invoicesControllerProvider.notifier).load(syncRemote: false);
        },
        icon: const Icon(Icons.add_card_rounded),
        label: const Text('Record Payment'),
      ),
    );
  }
}

class RecordPaymentScreen extends ConsumerStatefulWidget {
  const RecordPaymentScreen({super.key, this.preselectedInvoice});

  final InvoiceDraftModel? preselectedInvoice;

  @override
  ConsumerState<RecordPaymentScreen> createState() => _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends ConsumerState<RecordPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _mode = 'CASH';
  InvoiceDraftModel? _selectedInvoice;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedInvoice = widget.preselectedInvoice;
    if (_selectedInvoice != null && _selectedInvoice!.balancePaise > 0) {
      _amountCtrl.text = (_selectedInvoice!.balancePaise / 100).toStringAsFixed(2);
    }
    Future.microtask(() => ref.read(invoicesControllerProvider.notifier).load(syncRemote: false));
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _refCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedInvoice == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select an invoice or draft first.')),
      );
      return;
    }
    final bizId = ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null) return;

    setState(() => _saving = true);
    try {
      final amountPaise = MoneyUtils.parseRupeesToPaise(_amountCtrl.text);
      await ref.read(invoiceRepositoryProvider).recordPayment(
            businessId: bizId,
            invoiceId: _selectedInvoice!.id,
            customerId: _selectedInvoice!.customerId,
            mode: _mode,
            amountPaise: amountPaise,
            referenceNo: _refCtrl.text.trim().isEmpty ? null : _refCtrl.text.trim(),
            notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment saved locally and queued for sync.')),
        );
        Navigator.pop(context, true);
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final invoices = ref.watch(invoicesControllerProvider).invoices;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(title: const Text('Record Local Payment')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warningOrange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Manual / Offline Entry: UPI, Card, or Bank entries saved here are marked "Locally Recorded" and are never falsely treated as gateway-verified without gateway confirmation.',
                style: TextStyle(fontSize: 12, color: AppColors.warningOrange, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _selectedInvoice?.id,
                      decoration: const InputDecoration(labelText: 'Invoice / Draft *'),
                      items: invoices
                          .map((inv) => DropdownMenuItem(
                                value: inv.id,
                                child: Text(
                                  '${inv.displayNumber} (${MoneyUtils.formatPaise(inv.balancePaise)} due)',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (id) {
                        final found = invoices.where((e) => e.id == id).firstOrNull;
                        setState(() {
                          _selectedInvoice = found;
                          if (found != null && found.balancePaise > 0) {
                            _amountCtrl.text = (found.balancePaise / 100).toStringAsFixed(2);
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _mode,
                      decoration: const InputDecoration(labelText: 'Payment Mode'),
                      items: const [
                        DropdownMenuItem(value: 'CASH', child: Text('Cash')),
                        DropdownMenuItem(value: 'UPI', child: Text('UPI (Manual Entry)')),
                        DropdownMenuItem(value: 'BANK_TRANSFER', child: Text('Bank Transfer')),
                        DropdownMenuItem(value: 'CARD', child: Text('Card (Manual Entry)')),
                        DropdownMenuItem(value: 'CHEQUE', child: Text('Cheque')),
                        DropdownMenuItem(value: 'OTHER', child: Text('Other')),
                      ],
                      onChanged: (v) => setState(() => _mode = v ?? 'CASH'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _amountCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Amount Paid *',
                        prefixText: '₹ ',
                      ),
                      validator: (v) {
                        final paise = MoneyUtils.parseRupeesToPaise(v ?? '');
                        return paise <= 0 ? 'Enter valid amount' : null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _refCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Reference / UTR / Cheque No.',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _notesCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Notes'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(_saving ? 'Saving...' : 'Save Payment Locally'),
            ),
          ],
        ),
      ),
    );
  }
}
