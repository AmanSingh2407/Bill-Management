-- ============================================================================
-- MIGRATION 007: Branches, Warehouses, Suppliers, Inventory Ledger, Batches,
-- Serials, Purchases, POS Registers/Shifts, Accounting, Loyalty & Support
-- Non-destructive additive SaaS schema
-- ============================================================================

CREATE TABLE IF NOT EXISTS branches (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  code VARCHAR(30) NOT NULL,
  name VARCHAR(150) NOT NULL,
  phone VARCHAR(20) NULL,
  address_line1 VARCHAR(255) NULL,
  city VARCHAR(100) NULL,
  state_name VARCHAR(100) NULL,
  state_code CHAR(2) NULL,
  is_head_office TINYINT(1) NOT NULL DEFAULT 0,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  version INT NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_branch_biz_code (business_id, code),
  CONSTRAINT fk_branch_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS warehouses (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  branch_id CHAR(36) NULL,
  code VARCHAR(30) NOT NULL,
  name VARCHAR(150) NOT NULL,
  address VARCHAR(300) NULL,
  is_primary TINYINT(1) NOT NULL DEFAULT 0,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_wh_biz_code (business_id, code),
  CONSTRAINT fk_wh_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_wh_branch FOREIGN KEY (branch_id) REFERENCES branches(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS suppliers (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  name VARCHAR(200) NOT NULL,
  company_name VARCHAR(200) NULL,
  phone VARCHAR(20) NULL,
  email VARCHAR(255) NULL,
  gstin VARCHAR(15) NULL,
  address VARCHAR(500) NULL,
  city VARCHAR(100) NULL,
  state_name VARCHAR(100) NULL,
  state_code CHAR(2) NULL,
  bank_name VARCHAR(120) NULL,
  bank_account_number VARCHAR(60) NULL,
  bank_ifsc VARCHAR(20) NULL,
  credit_days INT NOT NULL DEFAULT 30,
  opening_balance_paise BIGINT NOT NULL DEFAULT 0,
  current_balance_paise BIGINT NOT NULL DEFAULT 0,
  notes TEXT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  version INT NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  deleted_at DATETIME(3) NULL,
  INDEX idx_sup_biz_name (business_id, name),
  CONSTRAINT fk_sup_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS product_variants (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  product_id CHAR(36) NOT NULL,
  sku VARCHAR(80) NULL,
  barcode VARCHAR(128) NULL,
  size_label VARCHAR(40) NULL,
  color_label VARCHAR(40) NULL,
  material_label VARCHAR(60) NULL,
  attributes_json JSON NULL,
  purchase_price_paise BIGINT NOT NULL DEFAULT 0,
  selling_price_paise BIGINT NOT NULL DEFAULT 0,
  mrp_paise BIGINT NULL,
  stock_qty DECIMAL(12,3) NOT NULL DEFAULT 0.000,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  INDEX idx_pv_prod (business_id, product_id),
  CONSTRAINT fk_pv_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_pv_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS stock_batches (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  product_id CHAR(36) NOT NULL,
  warehouse_id CHAR(36) NULL,
  batch_number VARCHAR(80) NOT NULL,
  mfg_date DATE NULL,
  expiry_date DATE NULL,
  quantity DECIMAL(12,3) NOT NULL DEFAULT 0.000,
  purchase_price_paise BIGINT NOT NULL DEFAULT 0,
  selling_price_paise BIGINT NOT NULL DEFAULT 0,
  mrp_paise BIGINT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  INDEX idx_batch_biz_prod_exp (business_id, product_id, expiry_date),
  CONSTRAINT fk_batch_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_batch_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS serial_numbers (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  product_id CHAR(36) NOT NULL,
  serial_code VARCHAR(120) NOT NULL,
  imei_code VARCHAR(60) NULL,
  status ENUM('IN_STOCK', 'SOLD', 'RETURNED', 'DEFECTIVE') NOT NULL DEFAULT 'IN_STOCK',
  warranty_months INT NOT NULL DEFAULT 12,
  warranty_until DATE NULL,
  sold_invoice_id CHAR(36) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_serial_biz_code (business_id, serial_code),
  CONSTRAINT fk_ser_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_ser_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS stock_movements (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  product_id CHAR(36) NOT NULL,
  variant_id CHAR(36) NULL,
  batch_id CHAR(36) NULL,
  branch_id CHAR(36) NULL,
  warehouse_id CHAR(36) NULL,
  movement_type ENUM('OPENING', 'PURCHASE_IN', 'SALE_OUT', 'RETURN_IN', 'RETURN_OUT', 'ADJUSTMENT_IN', 'ADJUSTMENT_OUT', 'TRANSFER_IN', 'TRANSFER_OUT', 'DAMAGED', 'EXPIRED', 'LOST', 'AUDIT') NOT NULL,
  quantity_delta DECIMAL(12,3) NOT NULL,
  previous_qty DECIMAL(12,3) NOT NULL DEFAULT 0.000,
  resulting_qty DECIMAL(12,3) NOT NULL DEFAULT 0.000,
  reference_type VARCHAR(40) NULL,
  reference_id CHAR(36) NULL,
  idempotency_key VARCHAR(80) NULL,
  notes VARCHAR(400) NULL,
  created_by CHAR(36) NOT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_sm_idemp (business_id, idempotency_key),
  INDEX idx_sm_biz_prod_date (business_id, product_id, created_at),
  CONSTRAINT fk_sm_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_sm_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS purchase_invoices (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  supplier_id CHAR(36) NULL,
  branch_id CHAR(36) NULL,
  warehouse_id CHAR(36) NULL,
  doc_type ENUM('PURCHASE_ORDER', 'PURCHASE_INVOICE', 'PURCHASE_RETURN') NOT NULL DEFAULT 'PURCHASE_INVOICE',
  bill_number VARCHAR(60) NOT NULL,
  bill_date DATE NOT NULL,
  status ENUM('DRAFT', 'ORDERED', 'RECEIVED', 'PARTIALLY_PAID', 'PAID', 'CANCELLED') NOT NULL DEFAULT 'RECEIVED',
  subtotal_paise BIGINT NOT NULL DEFAULT 0,
  tax_paise BIGINT NOT NULL DEFAULT 0,
  discount_paise BIGINT NOT NULL DEFAULT 0,
  grand_total_paise BIGINT NOT NULL DEFAULT 0,
  paid_paise BIGINT NOT NULL DEFAULT 0,
  balance_paise BIGINT NOT NULL DEFAULT 0,
  notes TEXT NULL,
  idempotency_key VARCHAR(80) NULL,
  created_by CHAR(36) NOT NULL,
  version INT NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_pur_idemp (business_id, idempotency_key),
  INDEX idx_pur_biz_date (business_id, bill_date),
  CONSTRAINT fk_pur_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_pur_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS purchase_items (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  purchase_id CHAR(36) NOT NULL,
  product_id CHAR(36) NULL,
  item_name VARCHAR(200) NOT NULL,
  batch_number VARCHAR(80) NULL,
  expiry_date DATE NULL,
  quantity DECIMAL(12,3) NOT NULL DEFAULT 1.000,
  unit_cost_paise BIGINT NOT NULL DEFAULT 0,
  gst_rate_bps INT NOT NULL DEFAULT 0,
  tax_paise BIGINT NOT NULL DEFAULT 0,
  line_total_paise BIGINT NOT NULL DEFAULT 0,
  CONSTRAINT fk_pi_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_pi_purchase FOREIGN KEY (purchase_id) REFERENCES purchase_invoices(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS pos_registers (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  branch_id CHAR(36) NULL,
  name VARCHAR(120) NOT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  CONSTRAINT fk_reg_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS pos_shifts (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  register_id CHAR(36) NULL,
  cashier_user_id CHAR(36) NOT NULL,
  status ENUM('OPEN', 'CLOSED') NOT NULL DEFAULT 'OPEN',
  opening_cash_paise BIGINT NOT NULL DEFAULT 0,
  cash_sales_paise BIGINT NOT NULL DEFAULT 0,
  cash_in_paise BIGINT NOT NULL DEFAULT 0,
  cash_out_paise BIGINT NOT NULL DEFAULT 0,
  expected_cash_paise BIGINT NOT NULL DEFAULT 0,
  actual_cash_paise BIGINT NULL,
  difference_paise BIGINT NOT NULL DEFAULT 0,
  notes VARCHAR(400) NULL,
  opened_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  closed_at DATETIME(3) NULL,
  INDEX idx_shift_biz_status (business_id, status),
  CONSTRAINT fk_shift_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS accounts (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  code VARCHAR(20) NOT NULL,
  name VARCHAR(120) NOT NULL,
  account_type ENUM('ASSET', 'LIABILITY', 'EQUITY', 'INCOME', 'EXPENSE') NOT NULL,
  balance_paise BIGINT NOT NULL DEFAULT 0,
  is_system TINYINT(1) NOT NULL DEFAULT 0,
  UNIQUE KEY uq_acc_biz_code (business_id, code),
  CONSTRAINT fk_acc_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS journal_entries (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  entry_date DATE NOT NULL,
  reference_type VARCHAR(40) NULL,
  reference_id CHAR(36) NULL,
  narration VARCHAR(300) NOT NULL,
  created_by CHAR(36) NOT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_je_biz_date (business_id, entry_date),
  CONSTRAINT fk_je_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS journal_entry_lines (
  id CHAR(36) NOT NULL PRIMARY KEY,
  journal_entry_id CHAR(36) NOT NULL,
  account_id CHAR(36) NOT NULL,
  debit_paise BIGINT NOT NULL DEFAULT 0,
  credit_paise BIGINT NOT NULL DEFAULT 0,
  CONSTRAINT fk_jel_entry FOREIGN KEY (journal_entry_id) REFERENCES journal_entries(id) ON DELETE CASCADE,
  CONSTRAINT fk_jel_account FOREIGN KEY (account_id) REFERENCES accounts(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS loyalty_transactions (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  customer_id CHAR(36) NOT NULL,
  invoice_id CHAR(36) NULL,
  tx_type ENUM('EARN', 'REDEEM', 'EXPIRE', 'ADJUST') NOT NULL,
  points INT NOT NULL,
  notes VARCHAR(250) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_loy_biz_cust (business_id, customer_id),
  CONSTRAINT fk_loy_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_loy_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS support_tickets (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NULL,
  user_id CHAR(36) NOT NULL,
  category VARCHAR(60) NOT NULL DEFAULT 'GENERAL',
  subject VARCHAR(200) NOT NULL,
  description TEXT NOT NULL,
  status ENUM('OPEN', 'IN_PROGRESS', 'RESOLVED', 'CLOSED') NOT NULL DEFAULT 'OPEN',
  priority ENUM('LOW', 'MEDIUM', 'HIGH') NOT NULL DEFAULT 'MEDIUM',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  INDEX idx_tkt_user (user_id, created_at),
  CONSTRAINT fk_tkt_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS support_messages (
  id CHAR(36) NOT NULL PRIMARY KEY,
  ticket_id CHAR(36) NOT NULL,
  sender_user_id CHAR(36) NOT NULL,
  message TEXT NOT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  CONSTRAINT fk_smsg_ticket FOREIGN KEY (ticket_id) REFERENCES support_tickets(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
