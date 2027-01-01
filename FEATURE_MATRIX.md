# Universal SaaS Feature Matrix

| Module / Capability | Backend API | Drift Offline DB | Flutter UI | Auth/Entitlement Guard |
| --- | --- | --- | --- | --- |
| Auth, JWT Rotation, Demo Login | Implemented | `LocalUsers` | Implemented | JWT + bcrypt |
| Multi-Business Switcher & RBAC | Implemented | `LocalBusinesses` | Implemented | `tenantGuard`, `businesses` quota |
| 35 Categories & Module Toggles | Implemented | `LocalBusinessCategories`, `LocalBusinessModules` | Implemented | `BUSINESS_READ` / `SETTINGS_WRITE` |
| Dynamic Custom Fields (7x15) | Implemented | `LocalCustomFields` | Implemented | Script injection validation |
| Customers, GSTIN & Ledger | Implemented | `LocalCustomers` | Implemented | `CUSTOMERS_READ/WRITE` |
| Products, Barcodes, Voice Entry | Implemented | `LocalProducts`, `LocalProductBarcodes` | Implemented | `products` quota |
| GST Engine, Invoices, Credit/Debit | Implemented | `LocalInvoices`, `LocalInvoiceItems` | Implemented | `monthlyInvoices` quota |
| Visual Template Builder & PDF | Implemented | `LocalInvoiceTemplates`, `LocalTemplateVersions` | Implemented | `invoice.custom_designer` |
| POS, Shifts, Hold Carts, Split Pay | Implemented | `LocalPosShifts`, `LocalHeldCarts` | Implemented | `pos.advanced` |
| Inventory, Batches FEFO, Serials | Implemented | `LocalStockMovements`, `LocalStockBatches` | Implemented | `inventory.batches` / `serials` |
| Suppliers & Purchases (PO/Bill/Ret) | Implemented | `LocalSuppliers`, `LocalPurchases` | Implemented | `EXPENSES_WRITE` + masked bank |
| Expenses & Financial/GST Reports | Implemented | `LocalExpenses` | Implemented | `REPORTS_FINANCIAL` |
| Multi-Branch & Warehouses | Implemented | `LocalBranches`, `LocalWarehouses` | Implemented | `branches/warehouses.management` |
| Double-Entry Accounting & COA | Implemented | `LocalAccounts`, `LocalJournalEntries` | Implemented | `accounting.basic` |
| SaaS Subscriptions & Coupons | Implemented | `LocalSubscriptions` | Implemented | Backend authority |
| Team, Audit Logs, Notifications, Support | Implemented | Outbox + SyncLogs | Implemented | Role & user scoped |
| Light / Dark / System Theme & L10n | N/A | SecureStorage prefs | Implemented | Immediate local apply |
