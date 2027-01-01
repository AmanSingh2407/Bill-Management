# System Architecture

## Overview
The platform follows a **Modular Monolith Backend** (Node.js + Express + MySQL) paired with an **Offline-First Clean Feature-First Flutter Client** (Riverpod + Drift SQLite + GoRouter + Dio).

## Backend Architecture (`backend/src`)
- `config/`: MySQL connection pool (`db.js` with `withTransaction`), Swagger OpenAPI spec (`swagger.js`), environment validation (`env.js`).
- `middleware/`:
  - `authJwt.js`: Bearer JWT verification (`type === 'access'`).
  - `tenantGuard.js`: Enforces active membership in `business_members` and attaches resolved `req.tenant.role` & `permissions`. Client `businessId` is never trusted blindly.
  - `entitlementGuard.js`: `requireEntitlement(key)` and `enforceQuotaLimit(metric)` backed by `subscriptions.service.js`.
  - `validate.js`: Zod payload validation before business logic runs.
- `modules/`: Domain-isolated controllers/routes/services (`auth`, `users`, `businesses`, `categories`, `customFields`, `units`, `products`, `customers`, `gst`, `invoices`, `quotations`, `templates`, `payments`, `expenses`, `reports`, `subscriptions`, `suppliers`, `purchases`, `inventory`, `pos`, `branches`, `accounting`, `engagement`, `synchronization`).
- `shared/`: `errors.js`, `permissions.js`, `audit.js`, `csv.js`, `pdfRenderer.js`.

## Frontend Architecture (`frontend/lib`)
- `core/database/app_database.dart`: Drift SQLite `schemaVersion = 5` with 40 local tables and non-destructive versioned `onUpgrade` migrations (`from < 2`, `from < 3`, `from < 4`, `from < 5`).
- `core/entitlements/entitlement_service.dart`: Caches plan entitlements, limits, 35 categories, and module states offline in Drift with 72h offline grace rules.
- `core/network/`: `ApiClient` (Dio JWT + automatic refresh token rotation + `X-Business-Id` injection) and `ConnectivityService` (network + backend `/sync/heartbeat` reachability).
- `core/theme/app_theme.dart`: Material 3 `AppTheme.light()` & `AppTheme.dark()` with persistent `ThemeController`.
- `features/`: Independent screens and controllers for Auth, Businesses, Dashboard, Customers, Products/Barcodes/Categories/Units, Invoices/Payments/Templates, POS, Inventory, Suppliers/Purchases, Expenses, Reports, Branches/Warehouses, Accounting, Industry Modules/Custom Fields, Subscriptions, Notifications/Support, Team/Settings, and Sync.
