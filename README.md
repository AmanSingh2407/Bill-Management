# Universal Smart Billing & Invoice Generator

A production-oriented, offline-first, multi-business billing & GST invoicing platform built with **Flutter**, **Node.js (Express modular monolith)**, and **MySQL 8.0 + Drift (SQLite)**.

## Repository Structure

- `backend/` — Node.js / Express REST API, MySQL migrations & seeds, Swagger/OpenAPI docs, modular domain services.
- `frontend/` — Flutter mobile application (Riverpod, GoRouter, Dio, Drift SQLite, `mobile_scanner`, `barcode`, `pdf`, `printing`, `share_plus`, `fl_chart`).

## Phase Status

- **Phase 1 (Completed)**:
  - Full normalized MySQL 8.0 schema, migration runner, and default system seeds (`subscription_plans`, `units`, `tax_rates`, `payment_methods`, `expense_categories`, demo account `demo@smartbilling.in` / `Demo@1234`).
  - Express modular monolith with Helmet, CORS, rate limiting, Zod validation, Swagger/OpenAPI (`/api-docs`), and centralized error handling.
  - Authentication & Multi-Business RBAC with strict `tenantGuard` isolation.
  - Light-theme Enterprise Flutter foundation, branded icons & splash screens, full-page navigation.
- **Phase 2 (Completed)**:
  - **Customer Management**: Individual/Business customers, GSTIN/mobile/email/PIN validation, duplicate guard, billing & shipping addresses, purchase history, running ledger, soft-deactivate/restore, CSV bulk import & export.
  - **Product & Service Management**: Goods/Services, SKU, HSN/SAC, purchase/selling/MRP pricing, inclusive/exclusive tax, GST slabs, stock & low-stock alerts, list/grid view, search/filter/sort, CSV import/export.
  - **Categories & Units**: Business-specific categories and custom measurement units alongside system units (`PCS`, `KG`, `GM`, `LTR`, `ML`, `MTR`, `BOX`, `PACKET`, `DOZEN`, `SET`, `DAY`, `CUSTOM`).
  - **Barcode Scanner & Label Generator**: `mobile_scanner` supporting EAN-13, EAN-8, UPC-A, UPC-E, Code 128, Code 39, ITF, and QR Code with debouncing, torch, manual entry, local-first lookup (`SQLite -> API -> Create Product`), Code 128 / valid EAN-13 / QR generation, and thermal/A4 PDF label printing.
  - **Offline-First Drift SQLite & Cloud Sync**: Local SQLite persistence (`LocalCustomers`, `LocalProducts`, `LocalProductBarcodes`, `LocalCategories`, `LocalUnits`, `SyncOutbox`), idempotent `/api/v1/sync/push`, delta `/api/v1/sync/pull`, exponential backoff retries, and conflict resolution UI.
- **Phase 3 & 4 (Next)**: Local invoice engine, unified GST calculation engine, step-based invoice creation, and snapshot-consistent PDF generation.

## Setup & Verification

### Backend

1. Copy `backend/.env.example` to `backend/.env` and configure MySQL + JWT secrets.
2. Install dependencies:
   ```bash
   cd backend
   npm install
   ```
3. Run database migrations & seeds:
   ```bash
   npm run migrate
   npm run seed
   ```
4. Run unit & integration tests:
   ```bash
   npm test
   ```
5. Start development server & view Swagger UI at `http://localhost:4000/api-docs`:
   ```bash
   npm run dev
   ```

### Frontend (Flutter)

1. Install packages & generate Drift code:
   ```bash
   cd frontend
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   ```
2. Run static analysis & unit tests:
   ```bash
   flutter analyze --no-fatal-infos
   flutter test
   ```
3. Run the app:
   ```bash
   flutter run --dart-define=API_BASE_URL=http://127.0.0.1:4000/api/v1
   ```
