# PROJECT AUDIT REPORT
**Project:** Universal Smart Billing, POS, Inventory & Business Management SaaS Application  
**Audit Date:** 2027-01-01  
**Inspected Directories:** `backend/src`, `backend/database`, `backend/tests`, `frontend/lib`, `frontend/test`

---

## 1. Executive Summary

The repository contains a working multi-tenant, offline-first GST & Non-GST billing foundation (**Phases 1–5 previously implemented**) built with **Flutter (Riverpod, GoRouter, Dio, Drift/SQLite v4)** and **Node.js + Express + MySQL 8.0 + Swagger/OpenAPI**.

All Phase 1–5 core modules compile cleanly and have automated tests passing (`backend/tests`: 30 tests across 9 suites; `frontend/test`: 26 tests). However, transforming this into the **Complete Multi-Tenant SaaS POS, Inventory, Purchases, Accounting & Industry Platform** requires closing several major functional, structural, and backend gaps—including 4 active UI placeholders in `app_router.dart` (`/expenses`, `/expenses/new`, `/reports`, `/team`).

---

## 2. Existing Implementation Status Matrix

| Feature Area | Current Status | Inspected Files / Tables | Gaps & Required Work |
| :--- | :--- | :--- | :--- |
| **Authentication & Sessions** | **Completed (Core)** | `auth.service.js`, `auth_repository.dart`, `users`, `user_sessions`, `otp_verifications`, `device_registry` | Add account deletion request, privacy/terms view, and session/device revocation UI in Profile/Settings. |
| **Multi-Business & RBAC** | **Completed (Core)** | `businesses.service.js`, `tenantGuard.js`, `permissions.js`, `businesses`, `business_members` | Add custom roles API/UI, UI screens for `/team` (currently `ModuleDetailPage`), and branch/warehouse scoping. |
| **Universal Business Category & Module Engine** | **Missing (Partial Seed)** | `businesses.category` (`businesses.validation.js` has 9 static codes) | Create `business_categories` (35 industries), `business_category_modules`, `business_enabled_modules`, backend APIs, and dynamic Flutter navigation/dashboard adaptation. |
| **Dynamic Custom Field Engine** | **Missing** | `custom_fields_json` column exists on `products`/`customers` without schema validation | Create `custom_field_definitions`, `custom_field_values`, strict type/validation API (no executable JS), and dynamic Flutter renderer across forms/invoices. |
| **SaaS Subscriptions & Entitlements** | **Partially Implemented (DB only)** | `subscription_plans` & `subscriptions` seeded (`FREE`, `PRO`, `ENTERPRISE`) in `001_initial_schema.sql` | No `/plans`, `/subscriptions`, `/entitlements`, `/usage` APIs, no `requireEntitlement` backend guard, no offline entitlement grace logic, no Flutter upgrade/guard UI, no Razorpay/Cashfree webhook verifier. |
| **Customers Management** | **Completed** | `customers.service.js`, `customer_repository.dart`, `customers_screen.dart`, `customer_detail_screen.dart` | Add customer groups, loyalty points display, credit limit enforcement, statements PDF, and custom fields integration. |
| **Suppliers Management** | **Missing (DB partial)** | `vendors` table exists in `001_initial_schema.sql`; no API or UI | Create full `suppliers` & `supplier_addresses` + ledger/statements/import-export + AP tracking. |
| **Products, Categories, Units & Variants** | **Completed (Core Products)** | `products.service.js`, `categories.routes.js`, `units.routes.js`, `product_repository.dart` | Add `product_variants` (size/color/material/weight), bundles/composite items, `unit_conversions`, wholesale/MSP pricing, bulk price update. |
| **Barcode & QR System** | **Completed (Camera & Labels)** | `barcode_scanner_screen.dart`, `barcode_generator_screen.dart`, `barcode_utils.dart` | Add weighted EAN-13 price/weight barcode parsing for grocery/supermarket and external HID keyboard scanner focus support. |
| **Billing & GST Engine** | **Completed (Core)** | `gst.engine.js`, `invoices.service.js`, `gst_engine.dart`, `invoice_prep_screen.dart` | Add UTGST & Cess support cleanly, Sales Return link, Duplicate-as-Draft, and server-side quota check via entitlement engine. |
| **Advanced Invoice Designer** | **Completed (Phase 5)** | `templates.service.js`, `template.schema.js`, `template_presets.dart`, `template_editor_screen.dart`, `invoice_pdf_service.dart` | Already supports 10 presets, drag-and-drop sections, product column customization, offline image caching, A4/A5/58mm/80mm, and immutable finalized snapshots. Add JSON template import/export & Bluetooth ESC/POS thermal helper abstraction. |
| **POS & Cash Register** | **Missing** | Bottom nav uses `/create-tab` rather than `/pos` | Build `pos_registers`, `pos_shifts`, `pos_transactions`, offline cart hold/resume, split payments, cash-in/out & shift reconciliation. |
| **Advanced Inventory (Ledger, Batches, Serials)** | **Missing (Flat Qty only)** | `products.stock_qty` updated on finalize/cancel | Create auditable `stock_movements` ledger, `stock_batches` (expiry/FEFO/FIFO), `serial_numbers` (IMEI/warranty), `stock_adjustments`, `stock_transfers`, `stock_audits`. |
| **Purchase & Sales Orders** | **Missing (Quotations only)** | `quotations.routes.js` implemented | Build `purchase_orders`, `purchase_invoices`, `purchase_items`, `purchase_returns`, `sales_orders`, `sales_returns`. |
| **Payments & Expenses** | **Payments Done / Expenses Placeholder** | `invoice_payments` works offline/online; `expenses` & `expense_categories` DB tables exist with NO backend routes; `/expenses` & `/expenses/new` are placeholders | Implement `/api/v1/expenses`, Drift `LocalExpenses`/`LocalVendors`, receipt upload, expense categories, approvals & reports. |
| **Accounting & Financial Reports** | **Placeholder** | `/reports` is a `ModuleDetailPage` placeholder | Build `/api/v1/accounting` (cashbook, bankbook, COA, journal entries, trial balance, P&L) and `/api/v1/reports` (sales, inventory, GST GSTR summaries, profit estimates, `fl_chart`, CSV/PDF export). |
| **Branches & Warehouses** | **Missing** | Business level only (`business_id`) | Build `branches`, `warehouses`, branch-scoped stock & billing filters, warehouse stock transfers. |
| **Industry-Specific Modules** | **Missing** | None beyond category string | Build configurable backend-gated modules sharing billing/inventory core (Restaurant KOT/Tables, Pharmacy Expiry/FEFO/DL, Electronics IMEI/Warranty, Jewellery Weights/Making Charges, Repair Job Cards, etc.). |
| **Loyalty, Notifications & Support** | **Partial (DB Notifications only)** | `notifications` table exists without API/UI; Loyalty & Support missing | Add `loyalty_transactions`, `/notifications` + expiry/low-stock alerts generator, `/support` ticket system. |
| **Settings & Theme** | **Partial (Language Only)** | `/language` works for 6 languages; `AppTheme.lightTheme` forced (`ThemeMode.light`) | Add dark/system theme toggle alongside light default, Billing/Inventory/Printing settings, Business Data Export/Backup, Privacy/Terms. |

---

## 3. Identified Placeholders & Blockers

1. **Placeholder Routes Currently in `frontend/lib/core/router/app_router.dart`**:
   - `/expenses` -> `ModuleDetailPage` ("PHASE 6 MODULE")
   - `/expenses/new` -> `ModuleDetailPage` ("PHASE 6 MODULE")
   - `/reports` -> `ModuleDetailPage` ("PHASE 6 MODULE")
   - `/team` -> `ModuleDetailPage` ("PHASE 7 MODULE")
2. **External Dependencies / Credentials Requiring Owner Configuration**:
   - **Payment Gateways (Razorpay / Cashfree)** & **Firebase Cloud Messaging (FCM)** & **Cloudflare R2/S3** & **E-Invoice/IRN GSP**: Must NOT be fabricated without real merchant keys/credentials; offline manual recording, local upload storage, and webhook-ready verification architecture will be implemented cleanly with clear configuration hooks and `KNOWN_ISSUES.md` documentation.

---

## 4. Dependency-Ordered Implementation Sequence

1. **SaaS Entitlements, Plans & Subscriptions Foundation** (MySQL `006`, `/plans`, `/subscriptions`, `/entitlements`, `/usage`, Flutter `EntitlementService` + UI)
2. **Universal Business Category (35 Industries), Module Engine & Dynamic Custom Fields** (Backend + Drift + Flutter dynamic screens)
3. **Expenses, Vendors, Suppliers & Purchase Management** (replacing `/expenses` placeholder + adding `/suppliers` & `/purchases`)
4. **Inventory Stock Movement Ledger, Variants, Batches & Serials** (`stock_movements`, FEFO/FIFO, adjustments, stock audits)
5. **Fast Retail POS & Cash Register Management** (replacing quick-create hub or adding dedicated POS tab + hold/resume/split pay/shifts)
6. **Reports, Financial Analytics (`fl_chart`) & Accounting Engine** (replacing `/reports` placeholder + Cashbook/Bankbook/Journal/P&L)
7. **Staff, Roles, Audit Logs, Branches & Warehouses** (replacing `/team` placeholder + `/branches`, `/warehouses`)
8. **Industry Modules, Loyalty/CRM, Notifications, Support & Settings** (Dark/Light/System theme, printing/inventory/backup settings)
9. **Full Regression Testing, Documentation Suite & Release Verification**.
