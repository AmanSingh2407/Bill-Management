import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/amount_in_words.dart';
import '../../../core/utils/money_utils.dart';
import '../../business/presentation/business_controller.dart';
import '../data/invoice_pdf_service.dart';
import '../data/invoice_repository.dart';
import '../domain/invoice_models.dart';
import 'invoice_pdf_viewer_screen.dart';
import 'invoice_prep_screen.dart';
import 'invoices_controller.dart';
import 'payments_screen.dart';

class InvoiceDetailScreen extends ConsumerStatefulWidget {
  const InvoiceDetailScreen({super.key, required this.invoiceId});

  final String invoiceId;

  @override
  ConsumerState<InvoiceDetailScreen> createState() => _InvoiceDetailScreenState();
}

class _InvoiceDetailScreenState extends ConsumerState<InvoiceDetailScreen> {
  InvoiceDraftModel? _invoice;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final bizId = ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null) return;
    setState(() => _loading = true);
    final inv = await ref.read(invoiceRepositoryProvider).getInvoiceById(bizId, widget.invoiceId);
    if (mounted) {
      setState(() {
        _invoice = inv;
        _loading = false;
      });
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'PAID':
        return AppColors.successGreen;
      case 'PARTIALLY_PAID':
      case 'OVERDUE':
        return AppColors.warningOrange;
      case 'CANCELLED':
        return AppColors.dangerRed;
      case 'UNPAID':
        return AppColors.secondaryBlue;
      default:
        return AppColors.textSecondary;
    }
  }

  Future<void> _finalize() async {
    final inv = _invoice;
    if (inv == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Finalize Document?'),
        content: Text(
          'Finalizing assigns an official sequential number to "${inv.displayNumber}". Once finalized, invoice amounts become immutable (use Credit/Debit notes for adjustments).',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Finalize')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final updated =
          await ref.read(invoiceRepositoryProvider).finalizeInvoice(inv.businessId, inv.id);
      await ref.read(invoicesControllerProvider.notifier).load(syncRemote: false);
      if (mounted) {
        setState(() => _invoice = updated);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Finalized as ${updated.displayNumber}')),
        );
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancelInvoice() async {
    final inv = _invoice;
    if (inv == null) return;
    final reasonCtrl = TextEditingController();
    final reason = await showDialog<String?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Invoice'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Cancellation Reason *',
            hintText: 'e.g. Duplicate entry or customer cancelled order',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Back')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerRed),
            onPressed: () => Navigator.pop(ctx, reasonCtrl.text.trim()),
            child: const Text('Confirm Cancel'),
          ),
        ],
      ),
    );
    if (reason == null || reason.isEmpty || !mounted) return;

    setState(() => _busy = true);
    try {
      final updated = await ref
          .read(invoiceRepositoryProvider)
          .cancelInvoice(inv.businessId, inv.id, reason: reason);
      await ref.read(invoicesControllerProvider.notifier).load(syncRemote: false);
      if (mounted) {
        setState(() => _invoice = updated);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invoice cancelled and audit logged')),
        );
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _convertQuotation() async {
    final inv = _invoice;
    if (inv == null) return;
    setState(() => _busy = true);
    try {
      final converted = await ref
          .read(invoiceRepositoryProvider)
          .convertQuotation(inv.businessId, inv.id, finalize: false);
      await ref.read(invoicesControllerProvider.notifier).load(syncRemote: false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Converted to invoice draft ${converted.displayNumber}')),
      );
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => InvoiceDetailScreen(invoiceId: converted.id)),
      );
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _createAdjustmentNote(String noteType) async {
    final inv = _invoice;
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (inv == null || biz == null) return;

    final reasonCtrl = TextEditingController(
      text: noteType == 'CREDIT_NOTE' ? 'Sales return / allowance' : 'Additional charge / rate correction',
    );
    final amtCtrl = TextEditingController(
      text: (inv.grandTotalPaise / 100).toStringAsFixed(2),
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(noteType == 'CREDIT_NOTE' ? 'Issue Credit Note' : 'Issue Debit Note'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Linked to ${inv.displayNumber}',
                style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
            const SizedBox(height: 10),
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(labelText: 'Adjustment Reason *'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amtCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Adjustment Taxable Amount',
                prefixText: '₹ ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Create Note')),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final paise = MoneyUtils.parseRupeesToPaise(amtCtrl.text);
    if (paise <= 0) return;

    setState(() => _busy = true);
    try {
      final created = await ref.read(invoiceRepositoryProvider).createLinkedNote(
            business: biz,
            originalInvoice: inv,
            noteType: noteType,
            reason: reasonCtrl.text.trim().isEmpty ? 'Adjustment' : reasonCtrl.text.trim(),
            items: [
              InvoiceItemDraft(
                id: const Uuid().v4(),
                itemName: '${noteType == 'CREDIT_NOTE' ? 'Credit' : 'Debit'} Adjustment (${inv.displayNumber})',
                quantity: 1,
                unitPricePaise: paise,
                gstRateBps: inv.items.isNotEmpty ? inv.items.first.gstRateBps : 0,
                isCustomItem: true,
              ),
            ],
          );
      await ref.read(invoicesControllerProvider.notifier).load(syncRemote: false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${noteType.replaceAll('_', ' ')} ${created.displayNumber} created')),
      );
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => InvoiceDetailScreen(invoiceId: created.id)),
      );
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final inv = _invoice;
    if (inv == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Invoice Details')),
        body: const Center(child: Text('Invoice not found.')),
      );
    }

    final custSnap = inv.customerSnapshot ?? {};
    final sc = _statusColor(inv.status);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: Text(inv.displayNumber),
        actions: [
          IconButton(
            tooltip: 'View / Print / Share PDF',
            icon: const Icon(Icons.picture_as_pdf_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => InvoicePdfViewerScreen(invoice: inv)),
              );
            },
          ),
          IconButton(
            tooltip: 'Share PDF',
            icon: const Icon(Icons.share_rounded),
            onPressed: () => InvoicePdfService.shareInvoicePdf(inv),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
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
                              inv.invoiceType.replaceAll('_', ' '),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.secondaryBlue,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              inv.displayNumber,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: sc.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          inv.status.replaceAll('_', ' '),
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: sc),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      Text('Issue: ${DateFormat('dd MMM yyyy').format(inv.issueDate)}',
                          style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                      if (inv.dueDate != null)
                        Text('Due: ${DateFormat('dd MMM yyyy').format(inv.dueDate!)}',
                            style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                      if (inv.validityDate != null)
                        Text('Valid Till: ${DateFormat('dd MMM yyyy').format(inv.validityDate!)}',
                            style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                      Text(inv.isInterState ? 'IGST (Inter-State)' : 'CGST+SGST (Intra-State)',
                          style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                    ],
                  ),
                  if (inv.placeOfSupplyState != null) ...[
                    const SizedBox(height: 4),
                    Text('Place of Supply State: ${inv.placeOfSupplyState}',
                        style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                  ],
                  if (inv.cancelReason != null) ...[
                    const SizedBox(height: 8),
                    Text('Cancelled Reason: ${inv.cancelReason}',
                        style: const TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.dangerRed)),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Bill To',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  Text((custSnap['name'] as String?) ?? inv.customerName ?? 'Walk-in Customer',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  if (custSnap['gstin'] != null)
                    Text('GSTIN: ${custSnap['gstin']}', style: const TextStyle(fontSize: 13)),
                  if (custSnap['phone'] != null || custSnap['city'] != null)
                    Text(
                      [
                        if (custSnap['phone'] != null) '${custSnap['phone']}',
                        if (custSnap['city'] != null) '${custSnap['city']}',
                      ].join(' • '),
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Line Items (${inv.items.length})',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  ...inv.items.map((it) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(it.itemName, style: const TextStyle(fontWeight: FontWeight.w700)),
                                  Text(
                                    'Qty ${it.quantity} ${it.unitCode ?? ''} × ${MoneyUtils.formatPaise(it.unitPricePaise)} • GST ${(it.gstRateBps / 100).toStringAsFixed(0)}%${it.hsnSac != null ? ' • HSN ${it.hsnSac}' : ''}',
                                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(MoneyUtils.formatPaise(it.lineTotalPaise),
                                    style: const TextStyle(fontWeight: FontWeight.w700)),
                                Text('Taxable ${MoneyUtils.formatPaise(it.taxablePaise)}',
                                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                              ],
                            ),
                          ],
                        ),
                      )),
                  const Divider(),
                  _RowLine('Subtotal', MoneyUtils.formatPaise(inv.subtotalPaise)),
                  if (inv.itemDiscountPaise + inv.invoiceDiscountPaise > 0)
                    _RowLine(
                      'Discounts',
                      '- ${MoneyUtils.formatPaise(inv.itemDiscountPaise + inv.invoiceDiscountPaise)}',
                    ),
                  _RowLine('Taxable Value', MoneyUtils.formatPaise(inv.taxablePaise)),
                  if (inv.cgstPaise > 0) _RowLine('CGST', MoneyUtils.formatPaise(inv.cgstPaise)),
                  if (inv.sgstPaise > 0) _RowLine('SGST', MoneyUtils.formatPaise(inv.sgstPaise)),
                  if (inv.igstPaise > 0) _RowLine('IGST', MoneyUtils.formatPaise(inv.igstPaise)),
                  if (inv.shippingPaise + inv.otherChargesPaise > 0)
                    _RowLine('Extra Charges',
                        MoneyUtils.formatPaise(inv.shippingPaise + inv.otherChargesPaise)),
                  if (inv.roundOffPaise != 0)
                    _RowLine('Round Off', MoneyUtils.formatPaise(inv.roundOffPaise)),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Grand Total',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      Text(MoneyUtils.formatPaise(inv.grandTotalPaise),
                          style: const TextStyle(
                              fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.primaryNavy)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AmountInWords.convertInr(inv.grandTotalPaise),
                    style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: AppColors.textSecondary),
                  ),
                  if (inv.paidPaise > 0 || inv.balancePaise > 0) ...[
                    const SizedBox(height: 8),
                    _RowLine('Paid', MoneyUtils.formatPaise(inv.paidPaise)),
                    _RowLine('Balance Due', MoneyUtils.formatPaise(inv.balancePaise)),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => InvoicePdfViewerScreen(invoice: inv)),
                      );
                    },
                    icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                    label: const Text('PDF / Print / Share'),
                  ),
                  if (inv.status == 'DRAFT') ...[
                    OutlinedButton.icon(
                      onPressed: _busy
                          ? null
                          : () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => InvoicePrepScreen(existingInvoiceId: inv.id),
                                ),
                              );
                              await _load();
                            },
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit Draft'),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.successGreen),
                      onPressed: _busy ? null : _finalize,
                      icon: const Icon(Icons.verified_outlined, size: 18),
                      label: Text(inv.invoiceType == 'QUOTATION' ? 'Finalize Quote' : 'Finalize Invoice'),
                    ),
                  ],
                  if (inv.invoiceType == 'QUOTATION' && inv.status != 'CANCELLED')
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _convertQuotation,
                      icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                      label: const Text('Convert to Invoice'),
                    ),
                  if (inv.status != 'DRAFT' && inv.status != 'CANCELLED') ...[
                    OutlinedButton.icon(
                      onPressed: _busy
                          ? null
                          : () async {
                              final ok = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RecordPaymentScreen(preselectedInvoice: inv),
                                ),
                              );
                              if (ok == true) await _load();
                            },
                      icon: const Icon(Icons.payments_outlined, size: 18),
                      label: const Text('Record Payment'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : () => _createAdjustmentNote('CREDIT_NOTE'),
                      icon: const Icon(Icons.remove_circle_outline, size: 18),
                      label: const Text('Credit Note'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : () => _createAdjustmentNote('DEBIT_NOTE'),
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      label: const Text('Debit Note'),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(foregroundColor: AppColors.dangerRed),
                      onPressed: _busy ? null : _cancelInvoice,
                      icon: const Icon(Icons.cancel_outlined, size: 18),
                      label: const Text('Cancel Invoice'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (inv.payments.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Payment History',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    ...inv.payments.map((p) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text('${p.mode} • ${MoneyUtils.formatPaise(p.amountPaise)}',
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(
                              '${p.sourceLabel} • ${DateFormat('dd MMM yyyy').format(p.paidAt)}'),
                        )),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RowLine extends StatelessWidget {
  const _RowLine(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
