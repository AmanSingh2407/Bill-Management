import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/entitlements/entitlement_service.dart';
import '../../../core/theme/app_theme.dart';

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  ConsumerState<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  String _billingCycle = 'MONTHLY';
  final _couponCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(entitlementControllerProvider.notifier).loadAll(syncRemote: true),
    );
  }

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  String _inr(int paise) {
    return NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0)
        .format(paise / 100);
  }

  Future<void> _selectPlan(SaaSPlanModel plan, {bool trial = false}) async {
    final err = await ref.read(entitlementControllerProvider.notifier).changePlan(
          planCode: plan.code,
          billingCycle: _billingCycle,
          couponCode: _couponCtrl.text.trim(),
          startTrial: trial,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          err == null
              ? 'Updated subscription to ${plan.name} (${plan.code})'
              : 'Could not update plan online: $err',
        ),
        backgroundColor: err == null ? AppColors.successGreen : AppColors.dangerRed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ent = ref.watch(entitlementControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SaaS Plans & Entitlements'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () =>
                ref.read(entitlementControllerProvider.notifier).loadAll(syncRemote: true),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(entitlementControllerProvider.notifier).loadAll(syncRemote: true),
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
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryBlue.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            ent.planCode,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.secondaryBlue,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            ent.planName,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                          ),
                        ),
                        Chip(
                          label: Text(ent.status, style: const TextStyle(fontSize: 11)),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Offline grace allowance: ${ent.offlineGraceHours}h • Cycle: ${ent.billingCycle}',
                      style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                    ),
                    if (ent.usage.isNotEmpty) ...[
                      const Divider(height: 22),
                      const Text(
                        'Active Quota Usage',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      _QuotaRow('Businesses', ent.usage['businesses'], ent.limits['maxBusinesses']),
                      _QuotaRow('Products', ent.usage['products'], ent.limits['maxProducts']),
                      _QuotaRow(
                        'Monthly Invoices',
                        ent.usage['monthlyInvoices'],
                        ent.limits['maxMonthlyInvoices'],
                      ),
                      _QuotaRow('Staff Seats', ent.usage['staff'], ent.limits['maxStaff']),
                      _QuotaRow('Templates', ent.usage['templates'], ent.limits['maxTemplates']),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'MONTHLY', label: Text('Monthly')),
                      ButtonSegment(value: 'YEARLY', label: Text('Yearly (Save)')),
                    ],
                    selected: {_billingCycle},
                    onSelectionChanged: (v) => setState(() => _billingCycle = v.first),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _couponCtrl,
              decoration: const InputDecoration(
                labelText: 'Promo / Coupon Code (e.g. LAUNCH20)',
                prefixIcon: Icon(Icons.local_offer_outlined),
              ),
            ),
            const SizedBox(height: 16),
            if (ent.isLoading && ent.plans.isEmpty)
              const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
            else if (ent.plans.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Connect to server to browse & upgrade SaaS subscription tiers. Cached plan: ${ent.planName}.',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              )
            else
              ...ent.plans.map((plan) {
                final isCurrent = plan.code == ent.planCode;
                final price = _billingCycle == 'YEARLY'
                    ? plan.priceYearlyPaise
                    : plan.priceMonthlyPaise;
                final enabledKeys = plan.features.entries
                    .where((e) => e.value)
                    .map((e) => e.key)
                    .toList();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: isCurrent ? AppColors.secondaryBlue : AppColors.borderSlate,
                        width: isCurrent ? 2 : 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  plan.name,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                ),
                              ),
                              Text(
                                price == 0
                                    ? 'Free'
                                    : '${_inr(price)} / ${_billingCycle == 'YEARLY' ? 'yr' : 'mo'}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.secondaryBlue,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            plan.description,
                            style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              Chip(
                                label: Text(
                                  'Biz: ${plan.limits['maxBusinesses'] ?? 'Unlimited'}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                              Chip(
                                label: Text(
                                  'Branches: ${plan.limits['maxBranches'] ?? 1}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                              Chip(
                                label: Text(
                                  'Products: ${plan.limits['maxProducts'] ?? 'Unlimited'}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Includes ${enabledKeys.length} modules: ${enabledKeys.take(6).join(', ')}${enabledKeys.length > 6 ? '...' : ''}',
                            style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              if (!isCurrent && plan.code != 'FREE' && plan.trialDays > 0) ...[
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: ent.isLoading
                                        ? null
                                        : () => _selectPlan(plan, trial: true),
                                    child: Text('${plan.trialDays}d Trial'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                              ],
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: (isCurrent || ent.isLoading)
                                      ? null
                                      : () => _selectPlan(plan),
                                  child: Text(isCurrent ? 'Active Plan' : 'Select ${plan.code}'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _QuotaRow extends StatelessWidget {
  const _QuotaRow(this.label, this.used, this.limit);

  final String label;
  final dynamic used;
  final dynamic limit;

  @override
  Widget build(BuildContext context) {
    final u = (used as num?)?.toInt() ?? 0;
    final l = (limit as num?)?.toInt();
    final ratio = l != null && l > 0 ? (u / l).clamp(0.0, 1.0) : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 12.5)),
              Text(
                l == null ? '$u / Unlimited' : '$u / $l',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          if (l != null) ...[
            const SizedBox(height: 3),
            LinearProgressIndicator(value: ratio, minHeight: 5),
          ],
        ],
      ),
    );
  }
}
