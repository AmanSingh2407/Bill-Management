import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/database/app_database.dart';
import '../../../core/entitlements/entitlement_service.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../authentication/presentation/auth_controller.dart';
import '../../business/presentation/business_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _exportLocalData(BuildContext context, WidgetRef ref) async {
    final biz = ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    final db = ref.read(appDatabaseProvider);
    final custs = await (db.select(db.localCustomers)..where((t) => t.businessId.equals(biz.id))).get();
    final prods = await (db.select(db.localProducts)..where((t) => t.businessId.equals(biz.id))).get();
    final invs = await (db.select(db.localInvoices)..where((t) => t.businessId.equals(biz.id))).get();
    final exps = await (db.select(db.localExpenses)..where((t) => t.businessId.equals(biz.id))).get();
    final exportMap = {
      'exportedAt': DateTime.now().toIso8601String(),
      'business': {'id': biz.id, 'name': biz.name, 'category': biz.category, 'gstin': biz.gstin},
      'counts': {
        'customers': custs.length,
        'products': prods.length,
        'invoices': invs.length,
        'expenses': exps.length,
      },
      'customers': custs.map((c) => {'id': c.id, 'name': c.name, 'phone': c.phone, 'gstin': c.gstin}).toList(),
      'products': prods.map((p) => {'id': p.id, 'name': p.name, 'sku': p.sku, 'sellingPaise': p.sellingPricePaise, 'stockQty': p.stockQty}).toList(),
      'invoices': invs.map((i) => {'id': i.id, 'number': i.invoiceNumber, 'status': i.status, 'grandTotalPaise': i.grandTotalPaise}).toList(),
      'expenses': exps.map((e) => {'id': e.id, 'title': e.title, 'amountPaise': e.amountPaise, 'date': e.expenseDate}).toList(),
    };
    await Share.share(const JsonEncoder.withIndent('  ').convert(exportMap), subject: '${biz.name} Backup JSON');
  }

  void _showPolicyDialog(BuildContext context, String title, String content) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(content, style: const TextStyle(fontSize: 13))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  Future<void> _requestAccountDeletion(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Request Account Deletion'),
        content: const Text(
          'Tax invoices & audit records retained under statutory retention rules must be exported before closing your account. Submit an account deletion ticket to support?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Submit Request'),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      context.push('/support');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeControllerProvider);
    final prefs = ref.watch(appPreferencesProvider);
    final activeLang = ref.watch(activeLanguageProvider);
    final ent = ref.watch(entitlementControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Application Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Appearance & Localization', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Theme Mode', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined), label: Text('Light')),
                      ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined), label: Text('Dark')),
                      ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto_outlined), label: Text('System')),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (v) => ref.read(themeControllerProvider.notifier).setThemeMode(v.first),
                  ),
                  const Divider(height: 24),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.translate_rounded),
                    title: const Text('App Language'),
                    subtitle: Text('${activeLang.nativeName} (${activeLang.englishName})'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/language'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Billing, POS & Inventory Preferences', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Auto-Sync on App Launch'),
                  subtitle: const Text('Synchronize offline changes when backend is reachable'),
                  value: prefs.autoSyncOnLaunch,
                  onChanged: (v) => ref.read(appPreferencesProvider.notifier).update(prefs.copyWith(autoSyncOnLaunch: v)),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Default Thermal Receipt Format'),
                  subtitle: const Text('Prefer 80mm thermal PDF output on POS checkout'),
                  value: prefs.defaultThermalPrint,
                  onChanged: (v) => ref.read(appPreferencesProvider.notifier).update(prefs.copyWith(defaultThermalPrint: v)),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Allow Negative Stock in Billing'),
                  subtitle: const Text('Permit finalizing sales even when stock reaches 0'),
                  value: prefs.allowNegativeStock,
                  onChanged: (v) => ref.read(appPreferencesProvider.notifier).update(prefs.copyWith(allowNegativeStock: v)),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('POS Scan Beep & Auto-Print'),
                  subtitle: const Text('Instant feedback on barcode counter scan'),
                  value: prefs.posAutoPrint,
                  onChanged: (v) => ref.read(appPreferencesProvider.notifier).update(prefs.copyWith(posAutoPrint: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Subscription & Business Configuration', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.workspace_premium_outlined),
                  title: const Text('SaaS Plan & Usage Quotas'),
                  subtitle: Text('${ent.planName} (${ent.status})'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/subscriptions'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.tune_rounded),
                  title: const Text('35 Categories, Modules & Custom Fields'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/industry-modules'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Data, Privacy & Account', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.download_outlined),
                  title: const Text('Export Local Business Data (JSON)'),
                  subtitle: const Text('Download offline SQLite records snapshot'),
                  onTap: () => _exportLocalData(context, ref),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy Policy'),
                  onTap: () => _showPolicyDialog(
                    context,
                    'Privacy Policy',
                    'Business records are strictly isolated by tenant ID (business_id). Passwords use bcrypt hashing, JWT access/refresh tokens use secure hardware storage, and offline SQLite backups exclude auth credentials.',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Terms & Conditions'),
                  onTap: () => _showPolicyDialog(
                    context,
                    'Terms & GST Disclaimer',
                    'Finalized invoices are immutable. Generated PDFs comply with configurable tax templates; official IRN / e-Invoice / e-Way bill compliance requires authorized IRP credentials.',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_forever_outlined, color: AppColors.dangerRed),
                  title: const Text('Request Account Deletion', style: TextStyle(color: AppColors.dangerRed)),
                  onTap: () => _requestAccountDeletion(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout_rounded),
                  title: const Text('Sign Out'),
                  onTap: () => ref.read(authControllerProvider.notifier).logout(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
