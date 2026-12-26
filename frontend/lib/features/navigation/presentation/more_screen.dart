import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../authentication/presentation/auth_controller.dart';
import '../../business/presentation/business_controller.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final activeBiz = ref.watch(businessControllerProvider).activeBusiness;

    final sections = [
      (
        heading: 'Business & Catalog',
        entries: [
          (Icons.store_rounded, 'Business Workspaces', 'Switch or add businesses', '/businesses'),
          (Icons.inventory_2_outlined, 'Products & Services', 'Catalog, HSN/SAC, stock & barcodes', '/products'),
          (Icons.category_outlined, 'Product Categories', 'Organize items by category', '/categories'),
          (Icons.straighten_rounded, 'Measurement Units', 'PCS, KG, LTR & custom units', '/units'),
          (Icons.qr_code_scanner_rounded, 'Barcode Scanner', 'Camera scan & quick product lookup', '/barcode-scan'),
          (Icons.qr_code_2_rounded, 'Barcode Label Generator', 'Generate & print thermal/A4 labels', '/barcode-generator'),
        ],
      ),
      (
        heading: 'Finance & Compliance',
        entries: [
          (Icons.payments_outlined, 'Payments & Receipts', 'Track cash, UPI, bank & refunds', '/payments'),
          (Icons.receipt_outlined, 'Expenses & Vendors', 'Operating costs & receipt uploads', '/expenses'),
          (Icons.bar_chart_rounded, 'Reports & GST Analytics', 'Sales, GSTR summaries & exports', '/reports'),
        ],
      ),
      (
        heading: 'Customization & Administration',
        entries: [
          (Icons.design_services_outlined, 'Invoice Templates', 'A4, A5, thermal & brand layout', '/templates'),
          (Icons.admin_panel_settings_outlined, 'Team & Permissions', 'Roles, staff access & audit logs', '/team'),
          (Icons.sync_rounded, 'Offline Sync & Queue', 'Local SQLite status & conflicts', '/sync'),
          (Icons.person_outline_rounded, 'Account & Profile', user?.email ?? user?.phone ?? 'Session settings', '/profile'),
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
