# Database Schema Reference

## MySQL Cloud Schema (`backend/database/migrations/`)
All migrations run sequentially and additively (`001` through `007`).

- `001_initial_schema.sql`: `users`, `otp_verifications`, `device_registry`, `user_sessions`, `subscription_plans`, `subscriptions`, `businesses`, `business_members`, `business_gst_details`, `business_settings`, `customers`, `customer_addresses`, `product_categories`, `units`, `tax_rates`, `products`, `product_barcodes`, `invoice_templates`, `template_versions`, `invoices`, `invoice_items`, `invoice_taxes`, `payment_methods`, `invoice_payments`, `invoice_documents`, `expense_categories`, `vendors`, `expenses`, `invoice_sequences`, `sync_logs`, `audit_logs`, `notifications`.
- `002_phase2_catalog_customer_fields.sql`: Customer GST/address fields & catalog attributes.
- `003_phase3_sync_and_offline_invoices.sql`: `invoices.deleted_at`, idempotency keys on `invoice_payments`, sync update cursors, `business_devices`.
- `004_phase4_invoices_notes_quotations.sql`: `invoice_number_ranges`, `credit_notes`, `credit_note_items`, `debit_notes`, `debit_note_items`, invoice discount & snapshot fields.
- `005_phase5_templates_builder.sql`: `template_elements`, `business_template_settings`, `template_assets`.
- `006_saas_entitlements_categories_custom_fields.sql`: SaaS quotas/grace/coupons (`saas_coupons`, `saas_subscription_history`, `saas_subscription_payments`, `saas_usage_records`, `saas_entitlement_overrides`, `saas_webhook_events`), `business_categories`, `business_enabled_modules`, `custom_field_definitions`, `custom_field_values`.
- `007_saas_erp_pos_inventory_accounting.sql`: `branches`, `warehouses`, `suppliers`, `product_variants`, `stock_batches`, `serial_numbers`, `stock_movements`, `purchase_invoices`, `purchase_items`, `pos_registers`, `pos_shifts`, `accounts`, `journal_entries`, `journal_entry_lines`, `loyalty_transactions`, `support_tickets`, `support_messages`.

## Drift SQLite Offline Schema (`frontend/lib/core/database/app_database.dart`, `schemaVersion = 5`)
40 local tables mirroring tenant-isolated entities (`LocalUsers`, `LocalBusinesses`, `LocalBusinessMembers`, `LocalBusinessSettings`, `LocalCustomers`, `LocalCustomerAddresses`, `LocalCategories`, `LocalUnits`, `LocalTaxRates`, `LocalProducts`, `LocalProductBarcodes`, `LocalInvoices`, `LocalInvoiceItems`, `LocalInvoicePayments`, `LocalInvoiceTemplates`, `LocalTemplateVersions`, `LocalTemplateAssets`, `LocalSubscriptions`, `LocalBusinessCategories`, `LocalBusinessModules`, `LocalCustomFields`, `LocalVendors`, `LocalExpenses`, `LocalSuppliers`, `LocalStockMovements`, `LocalStockBatches`, `LocalPurchases`, `LocalPurchaseItems`, `LocalPosRegisters`, `LocalPosShifts`, `LocalHeldCarts`, `LocalBranches`, `LocalWarehouses`, `LocalAccounts`, `LocalJournalEntries`, `SyncOutbox`, `SyncMeta`, `SyncLogs`, `SyncConflicts`, `DeviceInformation`).

## Monetary & Quantity Precision
- Currency columns use `BIGINT` integer paise (`*_paise`) in MySQL and `IntColumn` paise in SQLite — zero floating-point arithmetic on money.
- Stock and quantity columns use `DECIMAL(12,3)` in MySQL.
