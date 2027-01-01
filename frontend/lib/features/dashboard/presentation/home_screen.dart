import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_utils.dart';
import '../../business/presentation/business_controller.dart';
import '../../invoices/presentation/invoices_controller.dart';
import '../../synchronization/presentation/sync_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bizState = ref.watch(businessControllerProvider);
    final active = bizState.activeBusiness;
    final invState = ref.watch(invoicesControllerProvider);
    final syncState = ref.watch(syncControllerProvider);
    final s = ref.watch(stringsProvider);

    if (active == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.primaryNavy.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.store_mall_directory_outlined,
                          size: 40, color: AppColors.primaryNavy),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Configure Your First Business',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Set up GST details, invoice prefix, and bank/UPI info to begin billing.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () => context.push('/business-setup'),
                      icon: const Icon(Icons.add_business_rounded),
                      label: const Text('Setup Business'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final totalSalesPaise =
        invState.invoices.fold<int>(0, (sum, inv) => sum + inv.grandTotalPaise);
    final totalPaidPaise =
        invState.payments.fold<int>(0, (sum, p) => sum + (p.isRefund ? -p.amountPaise : p.amountPaise));
    final totalOutstandingPaise =
        invState.invoices.fold<int>(0, (sum, inv) => sum + inv.balancePaise);

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(businessControllerProvider.notifier).loadBusinesses();
        await ref.read(invoicesControllerProvider.notifier).load(syncRemote: false);
      },
      child: ListView(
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
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.primaryNavy.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(Icons.business_rounded,
                            color: AppColors.primaryNavy, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              active.name,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${AppConstants.categoryLabels[active.category] ?? active.category} • Prefix ${active.invoicePrefix}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => context.push('/businesses'),
                        icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                        label: Text(s.t('switchBiz')),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          minimumSize: Size.zero,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _StatusChip(
                        label: 'Role: ${active.role}',
                        color: AppColors.primaryNavy,
                      ),
                      _StatusChip(
                        label: active.isGstEnabled && active.gstin != null
                            ? 'GSTIN: ${active.gstin}'
                            : 'Non-GST Mode',
                        color: active.isGstEnabled
                            ? AppColors.successGreen
                            : AppColors.textSecondary,
                      ),
                      _StatusChip(
                        label: '${active.permissions.length} Permissions',
                        color: AppColors.secondaryBlue,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            s.t('financialSnapshot'),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          if (syncState.pendingCount > 0) ...[
            const SizedBox(height: 6),
            Text(
              'Includes ${syncState.pendingCount} unsynchronized local record(s) queued in SQLite.',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.warningOrange,
              ),
            ),
          ],
          const SizedBox(height: 10),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.75,
            children: [
              _KpiCard(
                label: '${s.t('preparedSales')} (${invState.invoices.length})',
                value: MoneyUtils.formatPaise(totalSalesPaise),
                icon: Icons.trending_up_rounded,
                accent: AppColors.secondaryBlue,
                onTap: () => context.go('/invoices'),
              ),
              _KpiCard(
                label: s.t('receivedPayments'),
                value: MoneyUtils.formatPaise(totalPaidPaise < 0 ? 0 : totalPaidPaise),
                icon: Icons.account_balance_wallet_outlined,
                accent: AppColors.successGreen,
                onTap: () => context.push('/payments'),
              ),
              _KpiCard(
                label: s.t('outstandingBalance'),
                value: MoneyUtils.formatPaise(totalOutstandingPaise),
                icon: Icons.pending_actions_rounded,
                accent: AppColors.warningOrange,
                onTap: () => context.go('/invoices'),
              ),
              _KpiCard(
                label: s.t('syncQueue'),
                value: '${syncState.pendingCount} ${s.t('pending')}',
                icon: Icons.sync_rounded,
                accent: AppColors.primaryNavy,
                onTap: () => context.push('/sync'),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Text(
            s.t('quickOperations'),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.05,
            children: [
              _QuickActionCard(
                icon: Icons.receipt_long_rounded,
                label: s.t('createInvoice'),
                color: AppColors.primaryNavy,
                onTap: () => context.push('/invoices/new'),
              ),
              _QuickActionCard(
                icon: Icons.qr_code_scanner_rounded,
                label: s.t('scanBarcode'),
                color: AppColors.secondaryBlue,
                onTap: () => context.push('/barcode-scan'),
              ),
              _QuickActionCard(
                icon: Icons.person_add_alt_1_rounded,
                label: s.t('addCustomer'),
                color: AppColors.successGreen,
                onTap: () => context.push('/customers/new'),
              ),
              _QuickActionCard(
                icon: Icons.point_of_sale_rounded,
                label: 'POS Billing',
                color: AppColors.secondaryBlue,
                onTap: () => context.push('/pos'),
              ),
              _QuickActionCard(
                icon: Icons.inventory_outlined,
                label: 'Inventory',
                color: AppColors.warningOrange,
                onTap: () => context.push('/inventory'),
              ),
              _QuickActionCard(
                icon: Icons.payments_outlined,
                label: s.t('recordPayment'),
                color: const Color(0xFF0F766E),
                onTap: () => context.push('/payments/new'),
              ),
              _QuickActionCard(
                icon: Icons.bar_chart_rounded,
                label: s.t('viewReports'),
                color: const Color(0xFF4338CA),
                onTap: () => context.push('/reports'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => context.push('/team'),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.shield_outlined, color: AppColors.secondaryBlue, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Strict tenant isolation enabled for ${active.name}. Tap to view roles, permissions & governance.',
                        style: const TextStyle(
                            fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded,
                        size: 14, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Icon(icon, size: 17, color: accent),
                ],
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
