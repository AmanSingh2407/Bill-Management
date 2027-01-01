import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../business/presentation/business_controller.dart';

class CreateHubScreen extends ConsumerWidget {
  const CreateHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeBiz = ref.watch(businessControllerProvider).activeBusiness;
    final s = ref.watch(stringsProvider);

    final items = [
      (
        icon: Icons.point_of_sale_rounded,
        color: AppColors.secondaryBlue,
        title: 'POS Billing Counter',
        subtitle: 'Rapid scan-to-cart, hold carts & split payments',
        route: '/pos',
      ),
      (
        icon: Icons.receipt_long_rounded,
        color: AppColors.primaryNavy,
        title: s.t('newInvoiceTitle'),
        subtitle: s.t('newInvoiceSub'),
        route: '/invoices/new',
      ),
      (
        icon: Icons.qr_code_scanner_rounded,
        color: AppColors.secondaryBlue,
        title: s.t('scanProductTitle'),
        subtitle: s.t('scanProductSub'),
        route: '/barcode-scan',
      ),
      (
        icon: Icons.edit_note_rounded,
        color: AppColors.successGreen,
        title: s.t('manualProductTitle'),
        subtitle: s.t('manualProductSub'),
        route: '/products/new',
      ),
      (
        icon: Icons.qr_code_2_rounded,
        color: const Color(0xFF0369A1),
        title: s.t('genBarcodeTitle'),
        subtitle: s.t('genBarcodeSub'),
        route: '/barcode-generator',
      ),
      (
        icon: Icons.request_quote_rounded,
        color: AppColors.warningOrange,
        title: s.t('quotationTitle'),
        subtitle: s.t('quotationSub'),
        route: '/quotations/new',
      ),
      (
        icon: Icons.person_add_alt_1_rounded,
        color: const Color(0xFF0F766E),
        title: s.t('addCustomer'),
        subtitle: s.t('addCustomerSub'),
        route: '/customers/new',
      ),
      (
        icon: Icons.payments_outlined,
        color: const Color(0xFF4338CA),
        title: s.t('recordPayment'),
        subtitle: s.t('recordPaymentSub'),
        route: '/payments/new',
      ),
      (
        icon: Icons.account_balance_wallet_outlined,
        color: const Color(0xFFB45309),
        title: s.t('recordExpenseTitle'),
        subtitle: s.t('recordExpenseSub'),
        route: '/expenses/new',
      ),
      (
        icon: Icons.add_shopping_cart_rounded,
        color: const Color(0xFF0369A1),
        title: 'Record Purchase / PO',
        subtitle: 'Restock inventory & update supplier AP ledger',
        route: '/purchases',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(s.t('createNewDoc'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (activeBiz != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                'Active Workspace: ${activeBiz.name} (${activeBiz.isGstEnabled ? 'GST' : 'Non-GST'})',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: item.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(item.icon, color: item.color, size: 22),
                  ),
                  title: Text(
                    item.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      item.subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded,
                      size: 16, color: AppColors.textSecondary),
                  onTap: () => context.push(item.route),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
