import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/amount_in_words.dart';
import '../../../core/utils/money_utils.dart';
import '../domain/invoice_models.dart';
import 'invoice_pdf_viewer_screen.dart';

class InvoicePreviewScreen extends StatelessWidget {
  const InvoicePreviewScreen({super.key, required this.draft});

  final InvoiceDraftModel draft;

  @override
  Widget build(BuildContext context) {
    final bizSnap = draft.businessSnapshot ?? {};
    final custSnap = draft.customerSnapshot ?? {};

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: Text('Preview ${draft.displayNumber}'),
        actions: [
          IconButton(
            tooltip: 'Open PDF / Print / Share',
            icon: const Icon(Icons.picture_as_pdf_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => InvoicePdfViewerScreen(invoice: draft)),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.secondaryBlue.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.secondaryBlue.withValues(alpha: 0.25)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 18, color: AppColors.secondaryBlue),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Snapshot Preview — Uses frozen customer, business, GST & line item values. Tap PDF to print or share.',
                    style: TextStyle(fontSize: 12, color: AppColors.primaryNavy),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (bizSnap['name'] as String?) ?? 'Business',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                            ),
                            if (bizSnap['gstin'] != null)
                              Text('GSTIN: ${bizSnap['gstin']}',
                                  style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                            if (bizSnap['city'] != null)
                              Text('${bizSnap['city']}',
                                  style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            draft.invoiceType.replaceAll('_', ' '),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.secondaryBlue,
                            ),
                          ),
                          Text(
                            draft.displayNumber,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            DateFormat('dd MMM yyyy').format(draft.issueDate),
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  const Text('Bill To',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  Text(
                    (custSnap['name'] as String?) ?? 'Walk-in Customer',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  if (custSnap['gstin'] != null)
                    Text('GSTIN: ${custSnap['gstin']}', style: const TextStyle(fontSize: 12.5)),
                  if (custSnap['phone'] != null)
                    Text('Mobile: ${custSnap['phone']}', style: const TextStyle(fontSize: 12.5)),
                  const Divider(height: 24),
                  const Text('Line Items (Snapshot)',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  for (final it in draft.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(it.itemName,
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                                Text(
                                  '${it.quantity} ${it.unitCode ?? ''} × ${MoneyUtils.formatPaise(it.unitPricePaise)} • GST ${(it.gstRateBps / 100).toStringAsFixed(0)}%',
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            MoneyUtils.formatPaise(it.lineTotalPaise),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  const Divider(height: 24),
                  _TotalRow(label: 'Subtotal', value: draft.subtotalPaise),
                  if (draft.itemDiscountPaise + draft.invoiceDiscountPaise > 0)
                    _TotalRow(
                      label: 'Discounts',
                      value: -(draft.itemDiscountPaise + draft.invoiceDiscountPaise),
                    ),
                  _TotalRow(label: 'Taxable Value', value: draft.taxablePaise),
                  if (draft.isInterState && draft.igstPaise > 0)
                    _TotalRow(label: 'IGST', value: draft.igstPaise)
                  else ...[
                    if (draft.cgstPaise > 0) _TotalRow(label: 'CGST', value: draft.cgstPaise),
                    if (draft.sgstPaise > 0) _TotalRow(label: 'SGST', value: draft.sgstPaise),
                  ],
                  if (draft.shippingPaise > 0)
                    _TotalRow(label: 'Shipping', value: draft.shippingPaise),
                  if (draft.roundOffPaise != 0)
                    _TotalRow(label: 'Round Off', value: draft.roundOffPaise),
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Grand Total',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      Text(
                        MoneyUtils.formatPaise(draft.grandTotalPaise),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.primaryNavy),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AmountInWords.convertInr(draft.grandTotalPaise),
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _TotalRow(label: 'Paid Locally / Verified', value: draft.paidPaise),
                  _TotalRow(label: 'Balance Due', value: draft.balancePaise, highlight: true),
                  if (draft.notes != null && draft.notes!.isNotEmpty) ...[
                    const Divider(height: 20),
                    const Text('Notes', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(draft.notes!, style: const TextStyle(fontSize: 12.5)),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => InvoicePdfViewerScreen(invoice: draft)),
              );
            },
            icon: const Icon(Icons.picture_as_pdf_rounded),
            label: const Text('Export PDF / Print / Share'),
          ),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.label, required this.value, this.highlight = false});

  final String label;
  final int value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
              color: highlight ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
          Text(
            MoneyUtils.formatPaise(value),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
              color: highlight ? AppColors.dangerRed : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
