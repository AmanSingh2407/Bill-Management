import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../authentication/presentation/auth_controller.dart';
import '../../business/presentation/business_controller.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final activeBiz = ref.watch(businessControllerProvider).activeBusiness;
    final s = ref.watch(stringsProvider);
    final activeLang = ref.watch(activeLanguageProvider);

    final sections = [
      (
        heading: s.t('bizCatalogHeading'),
        entries: [
          (Icons.store_rounded, s.t('bizWorkspaces'), s.t('bizWorkspacesSub'), '/businesses'),
          (Icons.inventory_2_outlined, s.t('productsServices'), s.t('productsServicesSub'), '/products'),
          (Icons.category_outlined, s.t('categories'), s.t('categoriesSub'), '/categories'),
          (Icons.straighten_rounded, s.t('units'), s.t('unitsSub'), '/units'),
          (Icons.qr_code_scanner_rounded, s.t('scanBarcode'), s.t('scanProductSub'), '/barcode-scan'),
          (Icons.qr_code_2_rounded, s.t('genBarcodeTitle'), s.t('genBarcodeSub'), '/barcode-generator'),
        ],
      ),
      (
        heading: s.t('financeHeading'),
        entries: [
          (Icons.payments_outlined, s.t('paymentsReceipts'), s.t('paymentsReceiptsSub'), '/payments'),
          (Icons.receipt_outlined, s.t('expensesVendors'), s.t('expensesVendorsSub'), '/expenses'),
          (Icons.bar_chart_rounded, s.t('reportsGst'), s.t('reportsGstSub'), '/reports'),
        ],
      ),
      (
        heading: s.t('adminHeading'),
        entries: [
          (Icons.translate_rounded, s.t('appLanguage'), '${activeLang.nativeName} (${activeLang.englishName})', '/language'),
          (Icons.design_services_outlined, s.t('invoiceTemplates'), s.t('invoiceTemplatesSub'), '/templates'),
          (Icons.admin_panel_settings_outlined, s.t('teamPerms'), s.t('teamPermsSub'), '/team'),
          (Icons.sync_rounded, s.t('offlineSync'), s.t('offlineSyncSub'), '/sync'),
          (Icons.person_outline_rounded, s.t('accountProfile'), user?.email ?? user?.phone ?? 'Session settings', '/profile'),
        ],
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (activeBiz != null)
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryNavy,
                child: Text(
                  activeBiz.name.substring(0, 1).toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ),
              title: Text(
                activeBiz.name,
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              subtitle: Text(
                '${activeBiz.role} • ${activeBiz.isGstEnabled ? 'GSTIN ${activeBiz.gstin ?? ''}' : 'Non-GST'}',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: () => context.push('/businesses'),
            ),
          ),
        const SizedBox(height: 16),
        ...sections.map(
          (section) => Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section.heading,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < section.entries.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        ListTile(
                          leading: Icon(section.entries[i].$1, color: AppColors.primaryNavy),
                          title: Text(
                            section.entries[i].$2,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            section.entries[i].$3,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios_rounded,
                              size: 15, color: AppColors.textSecondary),
                          onTap: () => context.push(section.entries[i].$4),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
