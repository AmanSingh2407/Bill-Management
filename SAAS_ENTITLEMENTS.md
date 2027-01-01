# SaaS Plans, Entitlements & Quotas

## Seeded Tiers (`003_seed_saas_and_categories.sql`)
1. **FREE (`Starter Free`)**: Core billing, sync, basic catalog/customers. Blocks POS (`pos.advanced`), custom designer, batches, serials, accounting, multi-branch, loyalty.
2. **STARTER**: Unlocks POS counter, expense vendors, standard reports, higher invoice/product quotas.
3. **PRO**: Unlocks custom invoice designer, FEFO batches, serial/IMEI tracking, accounting, branches/warehouses, loyalty CRM.
4. **ENTERPRISE**: Unlimited scale tiers, multi-branch, multi-warehouse, priority support, API/advanced audit features.

## Enforcement Model
- **Backend Authority**: `backend/src/middleware/entitlementGuard.js` exposes `requireEntitlement(key)` and `enforceQuotaLimit(metricKey)` driven by `subscription_plans.features_json`, `saas_entitlement_overrides`, and live counts from `computeUsage()`.
- **Offline Grace Window**: `offline_grace_hours` defaults to **72 hours**. `EntitlementController` caches signed-in plan entitlements in `LocalSubscriptions` and falls back to `billing.basic` if an expired account exceeds the grace window.
- **Upgrade Prompts**: UI screens gated by entitlements render `UpgradePromptCard` directing owners to `/subscriptions` without leaking privileged backend endpoints.
