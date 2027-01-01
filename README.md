# SmartBill Pro — Universal Smart Billing, POS, Inventory & SaaS Management Platform

Production multi-tenant SaaS application built with **Flutter** (Riverpod + GoRouter + Drift SQLite offline-first) and **Node.js / Express / MySQL**.

## Implemented Modules & Capabilities
- **Authentication & Security**: JWT access + rotating refresh tokens, bcrypt password hashing, device registration, session revocation, offline session cache, RBAC (`OWNER`, `ADMIN`, `ACCOUNTANT`, `SALESPERSON`, `VIEWER`).
- **Multi-Business Tenant Isolation**: Independent businesses under one account, strict `X-Business-Id` server membership verification, audit logs, and multi-branch/multi-warehouse support.
- **Universal Business Category Engine (35 Categories)**: Dynamic module activation (`billing`, `pos`, `inventory`, `batches`, `serials`, `variants`, `purchases`, `suppliers`, `expenses`, `reports`, `accounting`, `branches`, `warehouses`, `loyalty`, `staff`) and **Dynamic Custom Fields** across 7 entities and 15 field types.
- **SaaS Plans & Entitlements**: Backend-driven `FREE`, `STARTER`, `PRO`, `ENTERPRISE` plans, coupon codes (`LAUNCH20`, `FLAT100`), trial periods, quota limits, 72h offline grace window, and route-level `requireEntitlement` / `enforceQuotaLimit`.
- **GST & Non-GST Billing + Visual Template Builder**: Exact integer-paise / BigInt GST calculations (CGST/SGST/IGST, inclusive/exclusive, discounts, round-off, HSN/SAC), A4/A5/Thermal 58mm/80mm PDF generation & printing, Credit/Debit Notes, Quotations, Proforma Invoices, immutable finalized snapshots.
- **POS Counter & Cash Register**: Fast search/barcode scan-to-cart, category chips, hold/resume carts, split payments (Cash/UPI/Card/Credit), cash shift open/in-out/close reconciliation.
- **Inventory, Suppliers & Purchases**: Immutable stock movement ledger, FEFO batches & expiry alerts, serial/IMEI uniqueness tracking, product variants, suppliers directory with masked bank info, Purchase Orders / Purchase Invoices / Purchase Returns.
- **Expenses, Double-Entry Accounting & Reports**: Offline expenses & vendors, default COA, balanced journal entries (`SUM(debit) == SUM(credit)`), trial balance, `fl_chart` reports & CSV export.
- **Multi-Language & Theme**: Interactive Light / Dark / System theme persistence and multi-language switcher (English, Hindi, Hinglish, etc.) + voice-assisted product entry.

## Local Development Setup
```powershell
# Backend
cd backend
npm install
npm run migrate
npm run seed
npm run dev

# Frontend
cd frontend
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000/api/v1
```

## QA / Testing Credentials
- Seeded demo account (for local QA): `demo@smartbilling.in` / `Demo@1234`
