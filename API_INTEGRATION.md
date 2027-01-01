# REST API Reference (`/api/v1`)

Interactive OpenAPI/Swagger docs served at `/api-docs` when running the backend.

## Core Endpoints
- **Health**: `GET /health`, `GET /sync/health`
- **Auth & Users**: `POST /auth/register`, `POST /auth/login`, `POST /auth/refresh`, `POST /auth/logout`, `GET /users/me`
- **Businesses & RBAC**: `GET/POST /businesses`, `GET/PATCH /businesses/:id`, `POST /businesses/:id/switch`, `GET/POST /businesses/:id/members`, `GET /businesses/:id/audit-logs`
- **SaaS Plans & Usage**: `GET /plans`, `GET /subscriptions/current`, `POST /subscriptions/subscribe`, `POST /subscriptions/cancel`, `GET /subscriptions/history`, `GET /entitlements`, `GET /usage`
- **35 Business Categories & Modules**: `GET /business-categories`, `GET/PUT /business-modules`, `POST /business-modules/apply-category`
- **Custom Fields**: `GET/POST/DELETE /custom-fields`
- **Catalog & Customers**: `GET/POST/PUT/DELETE /customers`, `GET/POST/PUT/DELETE /products`, `GET /products/barcode/:barcode`, `POST /products/bulk-import`, `GET /products/export`, `/categories`, `/units`, `/tax-rates`
- **Invoices, GST, Quotations & Templates**: `POST /gst/calculate`, `GET/POST/PUT /invoices`, `POST /invoices/:id/finalize`, `POST /invoices/:id/cancel`, `GET /invoices/:id/pdf`, `POST /invoices/:id/credit-notes`, `POST /invoices/:id/debit-notes`, `/quotations`, `/templates`
- **Expenses & Reports**: `GET/POST/DELETE /expenses`, `/expenses/categories`, `/expenses/vendors`, `GET /reports/sales|gst|financial|inventory`
- **Suppliers, Purchases & Inventory**: `GET/POST/PUT/DELETE /suppliers`, `GET /suppliers/:id/ledger`, `GET/POST/:id /purchases`, `GET /inventory/summary|low-stock|movements|batches|serials|variants`, `POST /inventory/adjust|transfer|batches|serials|variants`
- **POS & Cash Register**: `GET/POST /pos/registers`, `GET /pos/shifts/current`, `POST /pos/shifts/open|cash-movement|close`, `POST /pos/checkout`
- **Branches, Warehouses & Accounting**: `GET/POST/DELETE /branches`, `GET/POST/DELETE /warehouses`, `GET /accounting/accounts|journal-entries|trial-balance`, `POST /accounting/journal-entries`
- **Engagement**: `GET/POST /loyalty`, `GET /notifications`, `PATCH /notifications/:id/read`, `GET/POST /support/tickets`
- **Offline Sync**: `POST /sync/heartbeat`, `POST /sync/push`, `POST /sync/pull`, `GET /sync/status|changes|conflicts`, `POST /sync/retry`, `POST /sync/conflicts/:id/resolve`
