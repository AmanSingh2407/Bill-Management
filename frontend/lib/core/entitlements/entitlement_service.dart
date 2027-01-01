import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../database/app_database.dart';
import '../network/api_client.dart';
import '../storage/secure_storage_service.dart';
import '../theme/app_theme.dart';
import '../../features/authentication/presentation/auth_controller.dart';
import '../../features/business/presentation/business_controller.dart';

class SaaSPlanModel {
  const SaaSPlanModel({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.priceMonthlyPaise,
    required this.priceYearlyPaise,
    required this.limits,
    required this.features,
    this.trialDays = 14,
  });

  final String id;
  final String code;
  final String name;
  final String description;
  final int priceMonthlyPaise;
  final int priceYearlyPaise;
  final Map<String, dynamic> limits;
  final Map<String, bool> features;
  final int trialDays;

  factory SaaSPlanModel.fromJson(Map<String, dynamic> json) {
    final rawFeatures = json['features'] as Map<String, dynamic>? ?? {};
    return SaaSPlanModel(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? 'FREE').toString(),
      name: (json['name'] ?? 'Plan').toString(),
      description: (json['description'] ?? '').toString(),
      priceMonthlyPaise: (json['priceMonthlyPaise'] as num?)?.toInt() ?? 0,
      priceYearlyPaise: (json['priceYearlyPaise'] as num?)?.toInt() ?? 0,
      limits: Map<String, dynamic>.from(json['limits'] as Map? ?? {}),
      features: rawFeatures.map((k, v) => MapEntry(k, v == true)),
      trialDays: (json['trialDays'] as num?)?.toInt() ?? 14,
    );
  }
}

class BusinessModuleConfig {
  const BusinessModuleConfig({
    required this.key,
    required this.label,
    required this.entitlement,
    required this.enabled,
    required this.allowedByPlan,
  });

  final String key;
  final String label;
  final String entitlement;
  final bool enabled;
  final bool allowedByPlan;

  bool get effectiveEnabled => enabled && allowedByPlan;
}

class BusinessCategoryOption {
  const BusinessCategoryOption({
    required this.id,
    required this.code,
    required this.name,
    required this.industryGroup,
    required this.description,
    required this.defaultModules,
    required this.defaultUnits,
  });

  final String id;
  final String code;
  final String name;
  final String industryGroup;
  final String description;
  final List<String> defaultModules;
  final List<String> defaultUnits;
}

class EntitlementState {
  const EntitlementState({
    this.planCode = 'FREE',
    this.planName = 'Starter Free',
    this.status = 'ACTIVE',
    this.billingCycle = 'MONTHLY',
    this.inGracePeriod = false,
    this.offlineGraceHours = 72,
    this.endsAt,
    this.syncedAt,
    this.entitlements = const {'billing.basic': true, 'sync.cloud': true},
    this.limits = const {},
    this.usage = const {},
    this.plans = const [],
    this.modules = const [],
    this.categories = const [],
    this.isLoading = false,
    this.error,
  });

  final String planCode;
  final String planName;
  final String status;
  final String billingCycle;
  final bool inGracePeriod;
  final int offlineGraceHours;
  final DateTime? endsAt;
  final DateTime? syncedAt;
  final Map<String, bool> entitlements;
  final Map<String, dynamic> limits;
  final Map<String, dynamic> usage;
  final List<SaaSPlanModel> plans;
  final List<BusinessModuleConfig> modules;
  final List<BusinessCategoryOption> categories;
  final bool isLoading;
  final String? error;

  bool hasFeature(String key) {
    if (status == 'EXPIRED' && !inGracePeriod) {
      return key == 'billing.basic' || key == 'sync.cloud';
    }
    if (syncedAt != null) {
      final elapsedHours = DateTime.now().difference(syncedAt!).inHours;
      if (elapsedHours > offlineGraceHours && status != 'ACTIVE' && status != 'TRIAL') {
        return key == 'billing.basic';
      }
    }
    return entitlements[key] ?? false;
  }

  bool isModuleEnabled(String key) {
    final m = modules.where((x) => x.key == key).firstOrNull;
    if (m == null) return true;
    return m.effectiveEnabled;
  }

  EntitlementState copyWith({
    String? planCode,
    String? planName,
    String? status,
    String? billingCycle,
    bool? inGracePeriod,
    int? offlineGraceHours,
    DateTime? endsAt,
    DateTime? syncedAt,
    Map<String, bool>? entitlements,
    Map<String, dynamic>? limits,
    Map<String, dynamic>? usage,
    List<SaaSPlanModel>? plans,
    List<BusinessModuleConfig>? modules,
    List<BusinessCategoryOption>? categories,
    bool? isLoading,
    String? error,
  }) {
    return EntitlementState(
      planCode: planCode ?? this.planCode,
      planName: planName ?? this.planName,
      status: status ?? this.status,
      billingCycle: billingCycle ?? this.billingCycle,
      inGracePeriod: inGracePeriod ?? this.inGracePeriod,
      offlineGraceHours: offlineGraceHours ?? this.offlineGraceHours,
      endsAt: endsAt ?? this.endsAt,
      syncedAt: syncedAt ?? this.syncedAt,
      entitlements: entitlements ?? this.entitlements,
      limits: limits ?? this.limits,
      usage: usage ?? this.usage,
      plans: plans ?? this.plans,
      modules: modules ?? this.modules,
      categories: categories ?? this.categories,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class EntitlementController extends StateNotifier<EntitlementState> {
  EntitlementController(this._ref) : super(const EntitlementState());

  final Ref _ref;

  Future<void> loadAll({bool syncRemote = true}) async {
    final user = _ref.read(authControllerProvider).user;
    final biz = _ref.read(businessControllerProvider).activeBusiness;
    if (user == null) return;

    state = state.copyWith(isLoading: true, error: null);
    await _loadLocalCache(user.id, biz?.id);
    if (!syncRemote) {
      state = state.copyWith(isLoading: false);
      return;
    }

    final dio = _ref.read(dioProvider);
    try {
      final resList = await Future.wait([
        dio.get('/entitlements', queryParameters: {if (biz != null) 'businessId': biz.id}),
        dio.get('/plans'),
        dio.get('/business-categories'),
      ]);

      final entData = resList[0].data['data'] as Map<String, dynamic>;
      final plansData = (resList[1].data['data'] as List? ?? [])
          .map((e) => SaaSPlanModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final catsData = (resList[2].data['data'] as List? ?? []).map((e) {
        final m = Map<String, dynamic>.from(e as Map);
        return BusinessCategoryOption(
          id: m['id'].toString(),
          code: m['code'].toString(),
          name: m['name'].toString(),
          industryGroup: m['industryGroup'].toString(),
          description: (m['description'] ?? '').toString(),
          defaultModules: List<String>.from(m['defaultModules'] as List? ?? const []),
          defaultUnits: List<String>.from(m['defaultUnits'] as List? ?? const []),
        );
      }).toList();

      List<BusinessModuleConfig> modConfigs = state.modules;
      if (biz != null) {
        final modRes = await dio.get('/business-modules');
        final rawMods = modRes.data['data']['modules'] as List? ?? [];
        modConfigs = rawMods.map((e) {
          final m = Map<String, dynamic>.from(e as Map);
          return BusinessModuleConfig(
            key: m['key'].toString(),
            label: m['label'].toString(),
            entitlement: m['entitlement'].toString(),
            enabled: m['enabled'] == true,
            allowedByPlan: m['allowedByPlan'] == true,
          );
        }).toList();
        await _saveModulesLocal(biz.id, modConfigs);
      }

      await _saveSubscriptionLocal(user.id, entData);
      await _saveCategoriesLocal(catsData);

      final sub = Map<String, dynamic>.from(entData['subscription'] as Map? ?? {});
      final rawEnts = Map<String, dynamic>.from(entData['entitlements'] as Map? ?? {});

      state = state.copyWith(
        planCode: (sub['planCode'] ?? 'FREE').toString(),
        planName: (sub['planName'] ?? 'Starter Free').toString(),
        status: (sub['status'] ?? 'ACTIVE').toString(),
        billingCycle: (sub['billingCycle'] ?? 'MONTHLY').toString(),
        inGracePeriod: sub['inGracePeriod'] == true,
        offlineGraceHours: (sub['offlineGraceHours'] as num?)?.toInt() ?? 72,
        syncedAt: DateTime.now(),
        entitlements: rawEnts.map((k, v) => MapEntry(k, v == true)),
        limits: Map<String, dynamic>.from(entData['limits'] as Map? ?? {}),
        usage: Map<String, dynamic>.from(entData['usage'] as Map? ?? {}),
        plans: plansData,
        modules: modConfigs,
        categories: catsData,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Offline mode: using cached entitlements');
    }
  }

  Future<String?> changePlan({
    required String planCode,
    String billingCycle = 'MONTHLY',
    String? couponCode,
    bool startTrial = false,
  }) async {
    final dio = _ref.read(dioProvider);
    state = state.copyWith(isLoading: true, error: null);
    try {
      await dio.post('/subscriptions/subscribe', data: {
        'planCode': planCode,
        'billingCycle': billingCycle,
        if (couponCode != null && couponCode.trim().isNotEmpty) 'couponCode': couponCode.trim(),
        'startTrial': startTrial,
      });
      await loadAll(syncRemote: true);
      return null;
    } catch (e) {
      state = state.copyWith(isLoading: false);
      return e.toString();
    }
  }

  Future<void> toggleModule(String moduleKey, bool enabled) async {
    final biz = _ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    final dio = _ref.read(dioProvider);
    final updated = state.modules
        .map((m) => m.key == moduleKey
            ? BusinessModuleConfig(
                key: m.key,
                label: m.label,
                entitlement: m.entitlement,
                enabled: enabled,
                allowedByPlan: m.allowedByPlan,
              )
            : m)
        .toList();
    state = state.copyWith(modules: updated);
    await _saveModulesLocal(biz.id, updated);
    try {
      await dio.put('/business-modules', data: {
        'modules': [
          {'key': moduleKey, 'enabled': enabled}
        ]
      });
    } catch (_) {}
  }

  Future<void> applyCategory(String categoryCode) async {
    final biz = _ref.read(businessControllerProvider).activeBusiness;
    if (biz == null) return;
    final dio = _ref.read(dioProvider);
    try {
      await dio.post('/business-modules/apply-category', data: {'categoryCode': categoryCode});
      await _ref.read(businessControllerProvider.notifier).loadBusinesses();
      await loadAll(syncRemote: true);
    } catch (_) {}
  }

  Future<void> _loadLocalCache(String userId, String? businessId) async {
    final db = _ref.read(appDatabaseProvider);
    final subRow = await (db.select(db.localSubscriptions)..where((t) => t.userId.equals(userId)))
        .getSingleOrNull();
    final catRows = await db.select(db.localBusinessCategories).get();
    final modRows = businessId == null
        ? const <LocalBusinessModule>[]
        : await (db.select(db.localBusinessModules)..where((t) => t.businessId.equals(businessId))).get();

    Map<String, bool> ents = state.entitlements;
    Map<String, dynamic> lims = state.limits;
    Map<String, dynamic> usg = state.usage;
    if (subRow != null) {
      final rawE = jsonDecode(subRow.entitlementsJson) as Map<String, dynamic>;
      ents = rawE.map((k, v) => MapEntry(k, v == true));
      lims = jsonDecode(subRow.limitsJson) as Map<String, dynamic>;
      usg = jsonDecode(subRow.usageJson) as Map<String, dynamic>;
    }

    state = state.copyWith(
      planCode: subRow?.planCode ?? state.planCode,
      planName: subRow?.planName ?? state.planName,
      status: subRow?.status ?? state.status,
      billingCycle: subRow?.billingCycle ?? state.billingCycle,
      offlineGraceHours: subRow?.offlineGraceHours ?? 72,
      syncedAt: subRow?.syncedAt,
      entitlements: ents,
      limits: lims,
      usage: usg,
      categories: catRows
          .map((c) => BusinessCategoryOption(
                id: c.id,
                code: c.code,
                name: c.name,
                industryGroup: c.industryGroup,
                description: c.description ?? '',
                defaultModules: List<String>.from(jsonDecode(c.defaultModulesJson) as List),
                defaultUnits: List<String>.from(jsonDecode(c.defaultUnitsJson) as List),
              ))
          .toList(),
      modules: modRows
          .map((m) => BusinessModuleConfig(
                key: m.moduleKey,
                label: m.label,
                entitlement: m.entitlementKey,
                enabled: m.isEnabled,
                allowedByPlan: m.isAllowedByPlan,
              ))
          .toList(),
    );
  }

  Future<void> _saveSubscriptionLocal(String userId, Map<String, dynamic> entData) async {
    final db = _ref.read(appDatabaseProvider);
    final sub = Map<String, dynamic>.from(entData['subscription'] as Map? ?? {});
    await db.into(db.localSubscriptions).insertOnConflictUpdate(
          LocalSubscriptionsCompanion.insert(
            userId: userId,
            planId: Value(sub['planId']?.toString()),
            planCode: Value((sub['planCode'] ?? 'FREE').toString()),
            planName: Value((sub['planName'] ?? 'Starter Free').toString()),
            status: Value((sub['status'] ?? 'ACTIVE').toString()),
            billingCycle: Value((sub['billingCycle'] ?? 'MONTHLY').toString()),
            entitlementsJson: Value(jsonEncode(entData['entitlements'] ?? {})),
            limitsJson: Value(jsonEncode(entData['limits'] ?? {})),
            usageJson: Value(jsonEncode(entData['usage'] ?? {})),
            offlineGraceHours: Value((sub['offlineGraceHours'] as num?)?.toInt() ?? 72),
            syncedAt: Value(DateTime.now()),
          ),
        );
  }

  Future<void> _saveCategoriesLocal(List<BusinessCategoryOption> cats) async {
    final db = _ref.read(appDatabaseProvider);
    for (final c in cats) {
      await db.into(db.localBusinessCategories).insertOnConflictUpdate(
            LocalBusinessCategoriesCompanion.insert(
              id: c.id,
              code: c.code,
              name: c.name,
              industryGroup: c.industryGroup,
              description: Value(c.description),
              defaultModulesJson: Value(jsonEncode(c.defaultModules)),
              defaultUnitsJson: Value(jsonEncode(c.defaultUnits)),
            ),
          );
    }
  }

  Future<void> _saveModulesLocal(String businessId, List<BusinessModuleConfig> mods) async {
    final db = _ref.read(appDatabaseProvider);
    for (final m in mods) {
      await db.into(db.localBusinessModules).insertOnConflictUpdate(
            LocalBusinessModulesCompanion.insert(
              id: '${businessId}_${m.key}',
              businessId: businessId,
              moduleKey: m.key,
              label: m.label,
              entitlementKey: Value(m.entitlement),
              isEnabled: Value(m.enabled),
              isAllowedByPlan: Value(m.allowedByPlan),
              updatedAt: Value(DateTime.now()),
            ),
          );
    }
  }
}

final entitlementControllerProvider =
    StateNotifierProvider<EntitlementController, EntitlementState>((ref) {
  return EntitlementController(ref);
});

class UpgradePromptCard extends StatelessWidget {
  const UpgradePromptCard({
    super.key,
    required this.featureName,
    this.description,
  });

  final String featureName;
  final String? description;

  @override
  Widget build(BuildContext context) {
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
                      color: AppColors.secondaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.workspace_premium_rounded, size: 40, color: AppColors.secondaryBlue),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Upgrade Required for $featureName',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description ??
                        'This module requires an active Starter/Pro/Enterprise SaaS subscription entitlement.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: () => context.push('/subscriptions'),
                    icon: const Icon(Icons.rocket_launch_rounded),
                    label: const Text('View SaaS Plans & Upgrade'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppPreferencesState {
  const AppPreferencesState({
    this.defaultThermalPrint = false,
    this.allowNegativeStock = false,
    this.autoSyncOnLaunch = true,
    this.posSoundBeep = true,
    this.posAutoPrint = false,
    this.lowStockAlertThreshold = 5,
  });

  final bool defaultThermalPrint;
  final bool allowNegativeStock;
  final bool autoSyncOnLaunch;
  final bool posSoundBeep;
  final bool posAutoPrint;
  final int lowStockAlertThreshold;

  AppPreferencesState copyWith({
    bool? defaultThermalPrint,
    bool? allowNegativeStock,
    bool? autoSyncOnLaunch,
    bool? posSoundBeep,
    bool? posAutoPrint,
    int? lowStockAlertThreshold,
  }) {
    return AppPreferencesState(
      defaultThermalPrint: defaultThermalPrint ?? this.defaultThermalPrint,
      allowNegativeStock: allowNegativeStock ?? this.allowNegativeStock,
      autoSyncOnLaunch: autoSyncOnLaunch ?? this.autoSyncOnLaunch,
      posSoundBeep: posSoundBeep ?? this.posSoundBeep,
      posAutoPrint: posAutoPrint ?? this.posAutoPrint,
      lowStockAlertThreshold: lowStockAlertThreshold ?? this.lowStockAlertThreshold,
    );
  }
}

class AppPreferencesController extends StateNotifier<AppPreferencesState> {
  AppPreferencesController(this._storage) : super(const AppPreferencesState()) {
    _load();
  }

  final SecureStorageService _storage;

  Future<void> _load() async {
    final raw = await _storage.getAppPrefsJson();
    if (raw == null || raw.isEmpty) return;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      state = AppPreferencesState(
        defaultThermalPrint: m['defaultThermalPrint'] == true,
        allowNegativeStock: m['allowNegativeStock'] == true,
        autoSyncOnLaunch: m['autoSyncOnLaunch'] != false,
        posSoundBeep: m['posSoundBeep'] != false,
        posAutoPrint: m['posAutoPrint'] == true,
        lowStockAlertThreshold: (m['lowStockAlertThreshold'] as num?)?.toInt() ?? 5,
      );
    } catch (_) {}
  }

  Future<void> update(AppPreferencesState next) async {
    state = next;
    await _storage.saveAppPrefsJson(jsonEncode({
      'defaultThermalPrint': next.defaultThermalPrint,
      'allowNegativeStock': next.allowNegativeStock,
      'autoSyncOnLaunch': next.autoSyncOnLaunch,
      'posSoundBeep': next.posSoundBeep,
      'posAutoPrint': next.posAutoPrint,
      'lowStockAlertThreshold': next.lowStockAlertThreshold,
    }));
  }
}

final appPreferencesProvider =
    StateNotifierProvider<AppPreferencesController, AppPreferencesState>((ref) {
  return AppPreferencesController(ref.watch(secureStorageProvider));
});
