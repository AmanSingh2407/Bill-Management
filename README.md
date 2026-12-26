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
- **Phase 3 (Completed)**:
  - **Expanded SQLite / Drift Schema v2**: Non-destructive `schemaVersion = 2` migration adding `LocalUsers`, `LocalBusinesses`, `LocalBusinessMembers`, `LocalBusinessSettings`, `LocalCustomerAddresses`, `LocalInvoices`, `LocalInvoiceItems`, `LocalInvoicePayments`, `SyncLogs`, `SyncConflicts`, `DeviceInformation`, foreign keys, composite indexes, and `PRAGMA integrity_check`.
  - **Offline Multi-Business & Connectivity Engine**: Centralized `ConnectivityService` (`online`, `offline`, `serverUnavailable`, `syncing`, `syncError`) combining `connectivity_plus` and `/sync/health` / `/sync/heartbeat` reachability checks, plus full offline switching across cached businesses.
  - **Dependency-Ordered Sync Engine & Conflict Resolution**: Batched outbox push (`business_settings` → `category` → `unit` → `customer` → `product` → `invoice` → `payment`), exponential backoff, `/sync/pull`, `/sync/changes`, `/sync/retry`, `/sync/conflicts`, `/sync/heartbeat`, and side-by-side field-level conflict review UI.
  - **Offline Invoice Preparation & Local Payments**: Create/edit/preview local invoice drafts offline with frozen customer & line-item snapshots, barcode scan quantity increments, manual quick-add items, server-reserved / collision-free provisional numbering, offline dashboard KPIs, and manual/local payment recording (`LOCALLY_RECORDED` vs `SERVER_RECORDED` vs `GATEWAY_VERIFIED`).
- **Phase 4 (Completed)**:
  - **Shared Precision GST Engine (`gst.engine.js` & `GstEngine`)**: Integer-paise / BigInt offline+online tax calculation supporting intra-state CGST+SGST, inter-state IGST, Place of Supply rules, tax-inclusive & tax-exclusive pricing, item & invoice `AMOUNT`/`PERCENTAGE` discounts, HSN/slab breakdown, exempt & non-GST suppression, SEZ/reverse charge, and configurable half-up rounding.
  - **Full Invoice Lifecycle & Sequential Numbering (`004_phase4_invoices_notes_quotations.sql`, Drift `schemaVersion = 3`)**: Support for GST Tax Invoice, Bill of Supply, Non-GST Invoice, Quotation, Proforma Invoice, Credit Note, Debit Note, Delivery Challan, and Payment Receipt; transactional server-authoritative `{PREFIX}/{FY}/{SEQ}` numbering; finalized immutability; Credit/Debit Note linking (`POST /invoices/:id/credit-notes`, `POST /invoices/:id/debit-notes`); Cancellation (`POST /invoices/:id/cancel`) with stock/ledger reversal; Quotation conversion (`POST /quotations/:id/convert`); and INR Amount-in-Words.
  - **Template-Driven Multi-Page PDF Engine & Viewer**: Snapshot-consistent PDF generation (`InvoicePdfService` + `GET /api/v1/invoices/:id/pdf`) supporting A4, A5, 80mm/58mm thermal receipts, Portrait/Landscape, UPI QR codes, bank details, repeated headers, local download, native printing, and WhatsApp/Email share sheet (`InvoicePdfViewerScreen`, `InvoiceDetailScreen`).
- **Phase 5 (Completed)**:
  - **Template Gallery & 10 Predefined Designs (`TemplatePresets`, `TemplatesGalleryScreen`)**: `Professional Blue`, `Minimal White`, `Modern Business`, `Classic Invoice`, `Corporate Dark`, `Retail Invoice`, `Wholesale Invoice`, `Service Invoice`, `Restaurant Receipt`, and `Compact Thermal Receipt`, with miniature previews, customization, duplication, renaming, default selection, and historical-safe archiving/deletion.
  - **Adaptive 3-Panel Visual Template Designer (`TemplateEditorScreen`)**: Left panel (drag-and-drop section ordering, custom text/divider blocks, product column visibility & ordering), Center live interactive canvas (drag-and-drop section reordering, alignment guides, zoom `60%-140%`, Sample vs Real invoice preview, A4/A5/58mm/80mm/Custom dimensions), Right properties inspector (element align/font/bold, branding color swatches, font families, logo/signature/stamp image uploads, GST & Bank/UPI QR visibility toggles, footer/tagline/table borders), and Top toolbar (Save, Save As, Undo, Redo, Live PDF Preview, Set Default).
  - **Versioned Schema, MySQL Migration `005`, Drift `schemaVersion = 4` & Sync**: Full backend `/api/v1/templates` + `/api/v1/businesses/:id/templates` + `/api/v1/templates/assets` endpoints (`005_phase5_templates_builder.sql`), XSS/script sanitization, `LocalInvoiceTemplates`/`LocalTemplateVersions`/`LocalTemplateAssets` offline persistence, offline asset caching, and unified `InvoicePdfService` rendering across live preview and PDF export.
- **Phase 6 (Next)**: Payment management, expense & vendor tracking, GST/financial analytics reports, and CSV/Excel/PDF exports.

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
