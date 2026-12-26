-- Universal Smart Billing & Invoice Generator
-- Initial Normalized Multi-Tenant MySQL 8.0 Schema
-- All monetary amounts are stored as BIGINT integer paise (1 INR = 100 paise).
-- All tax rates are stored as INT basis points (e.g. 1800 = 18.00%).

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- 1. USERS & AUTHENTICATION
CREATE TABLE IF NOT EXISTS users (
  id CHAR(36) NOT NULL PRIMARY KEY,
  full_name VARCHAR(150) NOT NULL,
  email VARCHAR(255) NULL,
  phone VARCHAR(20) NULL,
  password_hash VARCHAR(255) NOT NULL,
  is_email_verified TINYINT(1) NOT NULL DEFAULT 0,
  is_phone_verified TINYINT(1) NOT NULL DEFAULT 0,
  avatar_url VARCHAR(500) NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  last_login_at DATETIME(3) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_users_email (email),
  UNIQUE KEY uq_users_phone (phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS otp_verifications (
  id CHAR(36) NOT NULL PRIMARY KEY,
  user_id CHAR(36) NULL,
  identifier VARCHAR(255) NOT NULL,
  channel ENUM('EMAIL', 'PHONE') NOT NULL,
  purpose ENUM('REGISTER', 'LOGIN', 'RESET_PASSWORD', 'VERIFY_CONTACT') NOT NULL,
  otp_hash VARCHAR(255) NOT NULL,
  attempts INT NOT NULL DEFAULT 0,
  expires_at DATETIME(3) NOT NULL,
  consumed_at DATETIME(3) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_otp_identifier_purpose (identifier, purpose, expires_at),
  CONSTRAINT fk_otp_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS device_registry (
  id CHAR(36) NOT NULL PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  device_uuid VARCHAR(100) NOT NULL,
  device_name VARCHAR(150) NULL,
  platform ENUM('ANDROID', 'IOS', 'WEB', 'WINDOWS', 'MACOS', 'LINUX') NOT NULL DEFAULT 'ANDROID',
  app_version VARCHAR(40) NULL,
  fcm_token VARCHAR(500) NULL,
  last_seen_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  version INT NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  deleted_at DATETIME(3) NULL,
  UNIQUE KEY uq_device_user_uuid (user_id, device_uuid),
  CONSTRAINT fk_device_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS user_sessions (
  id CHAR(36) NOT NULL PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  device_id CHAR(36) NULL,
  token_family_id CHAR(36) NOT NULL,
  refresh_token_hash VARCHAR(255) NOT NULL,
  ip_address VARCHAR(64) NULL,
  user_agent VARCHAR(500) NULL,
  expires_at DATETIME(3) NOT NULL,
  revoked_at DATETIME(3) NULL,
  revoked_reason VARCHAR(100) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_sessions_user (user_id, revoked_at),
  INDEX idx_sessions_family (token_family_id),
  CONSTRAINT fk_session_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_session_device FOREIGN KEY (device_id) REFERENCES device_registry(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. SUBSCRIPTIONS
CREATE TABLE IF NOT EXISTS subscription_plans (
  id CHAR(36) NOT NULL PRIMARY KEY,
  code VARCHAR(50) NOT NULL,
  name VARCHAR(100) NOT NULL,
  description TEXT NULL,
  price_monthly_paise BIGINT NOT NULL DEFAULT 0,
  price_yearly_paise BIGINT NOT NULL DEFAULT 0,
  max_businesses INT NOT NULL DEFAULT 1,
  max_devices INT NOT NULL DEFAULT 1,
  max_monthly_invoices INT NULL,
  features_json JSON NOT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_plan_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS subscriptions (
  id CHAR(36) NOT NULL PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  plan_id CHAR(36) NOT NULL,
  status ENUM('TRIAL', 'ACTIVE', 'PAST_DUE', 'CANCELLED', 'EXPIRED') NOT NULL DEFAULT 'TRIAL',
  billing_cycle ENUM('MONTHLY', 'YEARLY', 'LIFETIME') NOT NULL DEFAULT 'MONTHLY',
  starts_at DATETIME(3) NOT NULL,
  ends_at DATETIME(3) NULL,
  auto_renew TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  INDEX idx_subscriptions_user (user_id, status),
  CONSTRAINT fk_sub_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_sub_plan FOREIGN KEY (plan_id) REFERENCES subscription_plans(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. MULTI-BUSINESS & ISOLATION
CREATE TABLE IF NOT EXISTS businesses (
  id CHAR(36) NOT NULL PRIMARY KEY,
  owner_id CHAR(36) NOT NULL,
  name VARCHAR(200) NOT NULL,
  legal_name VARCHAR(200) NULL,
  category VARCHAR(80) NOT NULL DEFAULT 'RETAIL',
  email VARCHAR(255) NULL,
  phone VARCHAR(20) NULL,
  website VARCHAR(255) NULL,
  logo_url VARCHAR(500) NULL,
  signature_url VARCHAR(500) NULL,
  stamp_url VARCHAR(500) NULL,
  address_line1 VARCHAR(255) NULL,
  address_line2 VARCHAR(255) NULL,
  city VARCHAR(100) NULL,
  state_name VARCHAR(100) NULL,
  state_code CHAR(2) NULL,
  pincode VARCHAR(20) NULL,
  country VARCHAR(80) NOT NULL DEFAULT 'India',
  currency_code CHAR(3) NOT NULL DEFAULT 'INR',
  financial_year_start_month TINYINT NOT NULL DEFAULT 4,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  version INT NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  INDEX idx_businesses_owner (owner_id),
  CONSTRAINT fk_business_owner FOREIGN KEY (owner_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS business_members (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  user_id CHAR(36) NOT NULL,
  role ENUM('OWNER', 'ADMIN', 'ACCOUNTANT', 'SALESPERSON', 'VIEWER') NOT NULL,
  permissions_json JSON NOT NULL,
  status ENUM('INVITED', 'ACTIVE', 'SUSPENDED') NOT NULL DEFAULT 'ACTIVE',
  invited_by CHAR(36) NULL,
  joined_at DATETIME(3) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_business_member (business_id, user_id),
  INDEX idx_member_user (user_id, status),
  CONSTRAINT fk_member_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_member_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS business_gst_details (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  is_gst_enabled TINYINT(1) NOT NULL DEFAULT 0,
  gstin VARCHAR(15) NULL,
  pan VARCHAR(10) NULL,
  state_code CHAR(2) NULL,
  registration_type ENUM('UNREGISTERED', 'REGULAR', 'COMPOSITION', 'SEZ') NOT NULL DEFAULT 'UNREGISTERED',
  default_reverse_charge TINYINT(1) NOT NULL DEFAULT 0,
  default_tax_inclusive TINYINT(1) NOT NULL DEFAULT 0,
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_business_gst (business_id),
  CONSTRAINT fk_gst_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS business_settings (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  default_template_id CHAR(36) NULL,
  invoice_prefix VARCHAR(20) NOT NULL DEFAULT 'INV',
  quotation_prefix VARCHAR(20) NOT NULL DEFAULT 'QTN',
  proforma_prefix VARCHAR(20) NOT NULL DEFAULT 'PRF',
  credit_note_prefix VARCHAR(20) NOT NULL DEFAULT 'CN',
  debit_note_prefix VARCHAR(20) NOT NULL DEFAULT 'DN',
  challan_prefix VARCHAR(20) NOT NULL DEFAULT 'DC',
  receipt_prefix VARCHAR(20) NOT NULL DEFAULT 'RCPT',
  default_due_days INT NOT NULL DEFAULT 15,
  enable_round_off TINYINT(1) NOT NULL DEFAULT 1,
  bank_name VARCHAR(150) NULL,
  bank_account_number VARCHAR(50) NULL,
  bank_ifsc VARCHAR(20) NULL,
  bank_branch VARCHAR(150) NULL,
  upi_id VARCHAR(150) NULL,
  default_terms TEXT NULL,
  default_notes TEXT NULL,
  category_config_json JSON NULL,
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_business_settings (business_id),
  CONSTRAINT fk_settings_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS business_devices (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  device_id CHAR(36) NOT NULL,
  short_code VARCHAR(12) NOT NULL,
  is_authorized TINYINT(1) NOT NULL DEFAULT 1,
  last_sync_at DATETIME(3) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_biz_device (business_id, device_id),
  UNIQUE KEY uq_biz_device_code (business_id, short_code),
  CONSTRAINT fk_bdev_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_bdev_device FOREIGN KEY (device_id) REFERENCES device_registry(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS invoice_sequences (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  invoice_type VARCHAR(30) NOT NULL,
  financial_year VARCHAR(15) NOT NULL,
  prefix VARCHAR(20) NOT NULL,
  next_number INT NOT NULL DEFAULT 1,
  reserved_ranges_json JSON NULL,
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_seq_biz_type_fy (business_id, invoice_type, financial_year),
  CONSTRAINT fk_seq_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. CUSTOMERS & LEDGER
CREATE TABLE IF NOT EXISTS customers (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  name VARCHAR(200) NOT NULL,
  customer_type ENUM('INDIVIDUAL', 'BUSINESS') NOT NULL DEFAULT 'INDIVIDUAL',
  company_name VARCHAR(200) NULL,
  phone VARCHAR(20) NULL,
  email VARCHAR(255) NULL,
  gstin VARCHAR(15) NULL,
  pan VARCHAR(10) NULL,
  opening_balance_paise BIGINT NOT NULL DEFAULT 0,
  current_balance_paise BIGINT NOT NULL DEFAULT 0,
  credit_limit_paise BIGINT NULL,
  notes TEXT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  version INT NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  deleted_at DATETIME(3) NULL,
  INDEX idx_customers_biz_name (business_id, name),
  INDEX idx_customers_biz_phone (business_id, phone),
  CONSTRAINT fk_cust_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS customer_addresses (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  customer_id CHAR(36) NOT NULL,
  address_type ENUM('BILLING', 'SHIPPING') NOT NULL DEFAULT 'BILLING',
  label VARCHAR(80) NULL,
  line1 VARCHAR(255) NOT NULL,
  line2 VARCHAR(255) NULL,
  city VARCHAR(100) NULL,
  state_name VARCHAR(100) NULL,
  state_code CHAR(2) NULL,
  pincode VARCHAR(20) NULL,
  country VARCHAR(80) NOT NULL DEFAULT 'India',
  is_default TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  INDEX idx_caddr_customer (business_id, customer_id),
  CONSTRAINT fk_caddr_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_caddr_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS customer_ledger (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  customer_id CHAR(36) NOT NULL,
  entry_type ENUM('OPENING', 'INVOICE', 'PAYMENT', 'CREDIT_NOTE', 'DEBIT_NOTE', 'REFUND', 'ADJUSTMENT') NOT NULL,
  reference_id CHAR(36) NULL,
  reference_number VARCHAR(60) NULL,
  description VARCHAR(255) NULL,
  debit_paise BIGINT NOT NULL DEFAULT 0,
  credit_paise BIGINT NOT NULL DEFAULT 0,
  running_balance_paise BIGINT NOT NULL DEFAULT 0,
  entry_date DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_ledger_biz_cust_date (business_id, customer_id, entry_date),
  CONSTRAINT fk_ledger_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_ledger_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. PRODUCTS, CATEGORIES, UNITS, BARCODES, TAX RATES
CREATE TABLE IF NOT EXISTS product_categories (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  name VARCHAR(120) NOT NULL,
  description VARCHAR(255) NULL,
  parent_id CHAR(36) NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  version INT NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  deleted_at DATETIME(3) NULL,
  UNIQUE KEY uq_pcat_biz_name (business_id, name),
  CONSTRAINT fk_pcat_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS units (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NULL,
  code VARCHAR(20) NOT NULL,
  name VARCHAR(80) NOT NULL,
  is_system TINYINT(1) NOT NULL DEFAULT 0,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  version INT NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  deleted_at DATETIME(3) NULL,
  UNIQUE KEY uq_unit_biz_code (business_id, code),
  CONSTRAINT fk_unit_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS tax_rates (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NULL,
  name VARCHAR(100) NOT NULL,
  rate_bps INT NOT NULL,
  cgst_bps INT NOT NULL,
  sgst_bps INT NOT NULL,
  igst_bps INT NOT NULL,
  cess_bps INT NOT NULL DEFAULT 0,
  is_exempt TINYINT(1) NOT NULL DEFAULT 0,
  is_non_gst TINYINT(1) NOT NULL DEFAULT 0,
  effective_from DATE NOT NULL,
  effective_to DATE NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_tax_biz_active (business_id, is_active, effective_from),
  CONSTRAINT fk_tax_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS products (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  category_id CHAR(36) NULL,
  unit_id CHAR(36) NULL,
  tax_rate_id CHAR(36) NULL,
  item_type ENUM('PRODUCT', 'SERVICE') NOT NULL DEFAULT 'PRODUCT',
  name VARCHAR(200) NOT NULL,
  description TEXT NULL,
  sku VARCHAR(80) NULL,
  hsn_sac VARCHAR(20) NULL,
  image_url VARCHAR(500) NULL,
  purchase_price_paise BIGINT NOT NULL DEFAULT 0,
  selling_price_paise BIGINT NOT NULL DEFAULT 0,
  mrp_paise BIGINT NULL,
  discount_bps INT NOT NULL DEFAULT 0,
  gst_rate_bps INT NOT NULL DEFAULT 0,
  is_tax_inclusive TINYINT(1) NOT NULL DEFAULT 0,
  track_inventory TINYINT(1) NOT NULL DEFAULT 1,
  stock_qty DECIMAL(12,3) NOT NULL DEFAULT 0.000,
  min_stock_alert DECIMAL(12,3) NOT NULL DEFAULT 0.000,
  custom_fields_json JSON NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  version INT NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  deleted_at DATETIME(3) NULL,
  INDEX idx_prod_biz_name (business_id, name),
  INDEX idx_prod_biz_sku (business_id, sku),
  CONSTRAINT fk_prod_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_prod_category FOREIGN KEY (category_id) REFERENCES product_categories(id) ON DELETE SET NULL,
  CONSTRAINT fk_prod_unit FOREIGN KEY (unit_id) REFERENCES units(id) ON DELETE SET NULL,
  CONSTRAINT fk_prod_tax FOREIGN KEY (tax_rate_id) REFERENCES tax_rates(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS product_barcodes (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  product_id CHAR(36) NOT NULL,
  barcode VARCHAR(128) NOT NULL,
  barcode_format VARCHAR(30) NOT NULL DEFAULT 'EAN13',
  is_primary TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_biz_barcode (business_id, barcode),
  INDEX idx_pbar_product (product_id),
  CONSTRAINT fk_pbar_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_pbar_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. INVOICE TEMPLATES & VERSIONS
CREATE TABLE IF NOT EXISTS invoice_templates (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  name VARCHAR(120) NOT NULL,
  page_size ENUM('A4', 'A5', 'THERMAL_80MM', 'THERMAL_58MM', 'CUSTOM') NOT NULL DEFAULT 'A4',
  orientation ENUM('PORTRAIT', 'LANDSCAPE') NOT NULL DEFAULT 'PORTRAIT',
  is_default TINYINT(1) NOT NULL DEFAULT 0,
  active_version_id CHAR(36) NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  version INT NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  INDEX idx_tpl_business (business_id, is_default),
  CONSTRAINT fk_tpl_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS template_versions (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  template_id CHAR(36) NOT NULL,
  version_number INT NOT NULL,
  schema_json JSON NOT NULL,
  created_by CHAR(36) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_tpl_ver (template_id, version_number),
  CONSTRAINT fk_tver_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_tver_template FOREIGN KEY (template_id) REFERENCES invoice_templates(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. INVOICES, ITEMS, TAXES, PAYMENTS, DOCUMENTS
CREATE TABLE IF NOT EXISTS invoices (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  customer_id CHAR(36) NULL,
  created_by CHAR(36) NOT NULL,
  device_id CHAR(36) NULL,
  template_version_id CHAR(36) NULL,
  reference_invoice_id CHAR(36) NULL,
  invoice_type ENUM(
    'GST_TAX_INVOICE', 'BILL_OF_SUPPLY', 'NON_GST_INVOICE',
    'QUOTATION', 'PROFORMA_INVOICE', 'CREDIT_NOTE',
    'DEBIT_NOTE', 'DELIVERY_CHALLAN', 'PAYMENT_RECEIPT'
  ) NOT NULL,
  invoice_number VARCHAR(60) NULL,
  temp_local_number VARCHAR(80) NULL,
  financial_year VARCHAR(15) NOT NULL,
  status ENUM('DRAFT', 'UNPAID', 'PARTIALLY_PAID', 'PAID', 'OVERDUE', 'CANCELLED') NOT NULL DEFAULT 'DRAFT',
  issue_date DATE NOT NULL,
  due_date DATE NULL,
  place_of_supply_state CHAR(2) NULL,
  is_inter_state TINYINT(1) NOT NULL DEFAULT 0,
  is_reverse_charge TINYINT(1) NOT NULL DEFAULT 0,
  is_tax_inclusive TINYINT(1) NOT NULL DEFAULT 0,
  subtotal_paise BIGINT NOT NULL DEFAULT 0,
  item_discount_paise BIGINT NOT NULL DEFAULT 0,
  invoice_discount_paise BIGINT NOT NULL DEFAULT 0,
  taxable_paise BIGINT NOT NULL DEFAULT 0,
  cgst_paise BIGINT NOT NULL DEFAULT 0,
  sgst_paise BIGINT NOT NULL DEFAULT 0,
  igst_paise BIGINT NOT NULL DEFAULT 0,
  cess_paise BIGINT NOT NULL DEFAULT 0,
  shipping_paise BIGINT NOT NULL DEFAULT 0,
  other_charges_paise BIGINT NOT NULL DEFAULT 0,
  round_off_paise BIGINT NOT NULL DEFAULT 0,
  grand_total_paise BIGINT NOT NULL DEFAULT 0,
  paid_paise BIGINT NOT NULL DEFAULT 0,
  balance_paise BIGINT NOT NULL DEFAULT 0,
  notes TEXT NULL,
  terms TEXT NULL,
  business_snapshot_json JSON NULL,
  customer_snapshot_json JSON NULL,
  template_snapshot_json JSON NULL,
  custom_fields_json JSON NULL,
  finalized_at DATETIME(3) NULL,
  cancelled_at DATETIME(3) NULL,
  cancel_reason VARCHAR(255) NULL,
  version INT NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_inv_biz_number (business_id, invoice_number),
  INDEX idx_inv_biz_status_date (business_id, status, issue_date),
  INDEX idx_inv_biz_customer (business_id, customer_id),
  CONSTRAINT fk_inv_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_inv_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL,
  CONSTRAINT fk_inv_tpl_ver FOREIGN KEY (template_version_id) REFERENCES template_versions(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS invoice_items (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  invoice_id CHAR(36) NOT NULL,
  product_id CHAR(36) NULL,
  line_order INT NOT NULL DEFAULT 0,
  item_name VARCHAR(200) NOT NULL,
  description VARCHAR(500) NULL,
  sku VARCHAR(80) NULL,
  hsn_sac VARCHAR(20) NULL,
  unit_code VARCHAR(20) NULL,
  quantity DECIMAL(12,3) NOT NULL,
  unit_price_paise BIGINT NOT NULL,
  discount_paise BIGINT NOT NULL DEFAULT 0,
  is_tax_inclusive TINYINT(1) NOT NULL DEFAULT 0,
  tax_rate_id CHAR(36) NULL,
  tax_rate_bps INT NOT NULL DEFAULT 0,
  taxable_paise BIGINT NOT NULL DEFAULT 0,
  cgst_paise BIGINT NOT NULL DEFAULT 0,
  sgst_paise BIGINT NOT NULL DEFAULT 0,
  igst_paise BIGINT NOT NULL DEFAULT 0,
  cess_paise BIGINT NOT NULL DEFAULT 0,
  line_total_paise BIGINT NOT NULL DEFAULT 0,
  is_custom_item TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_inv_items_invoice (invoice_id, line_order),
  CONSTRAINT fk_iitem_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_iitem_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE,
  CONSTRAINT fk_iitem_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS invoice_taxes (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  invoice_id CHAR(36) NOT NULL,
  hsn_sac VARCHAR(20) NULL,
  tax_rate_bps INT NOT NULL,
  taxable_paise BIGINT NOT NULL DEFAULT 0,
  cgst_paise BIGINT NOT NULL DEFAULT 0,
  sgst_paise BIGINT NOT NULL DEFAULT 0,
  igst_paise BIGINT NOT NULL DEFAULT 0,
  cess_paise BIGINT NOT NULL DEFAULT 0,
  total_tax_paise BIGINT NOT NULL DEFAULT 0,
  INDEX idx_itax_invoice (invoice_id),
  CONSTRAINT fk_itax_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_itax_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS payment_methods (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NULL,
  code VARCHAR(30) NOT NULL,
  name VARCHAR(80) NOT NULL,
  is_system TINYINT(1) NOT NULL DEFAULT 0,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  UNIQUE KEY uq_pmethod_biz_code (business_id, code),
  CONSTRAINT fk_pmethod_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS invoice_payments (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  invoice_id CHAR(36) NOT NULL,
  customer_id CHAR(36) NULL,
  payment_method_id CHAR(36) NULL,
  recorded_by CHAR(36) NOT NULL,
  mode ENUM('CASH', 'UPI', 'BANK_TRANSFER', 'CARD', 'CHEQUE', 'OTHER') NOT NULL,
  amount_paise BIGINT NOT NULL,
  is_refund TINYINT(1) NOT NULL DEFAULT 0,
  status ENUM('VERIFIED', 'PENDING', 'FAILED') NOT NULL DEFAULT 'VERIFIED',
  reference_no VARCHAR(120) NULL,
  notes VARCHAR(500) NULL,
  paid_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  version INT NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_ipay_biz_inv (business_id, invoice_id),
  INDEX idx_ipay_biz_date (business_id, paid_at),
  CONSTRAINT fk_ipay_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_ipay_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE,
  CONSTRAINT fk_ipay_method FOREIGN KEY (payment_method_id) REFERENCES payment_methods(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS invoice_documents (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  invoice_id CHAR(36) NOT NULL,
  doc_type ENUM('PDF', 'THERMAL_RECEIPT', 'ATTACHMENT') NOT NULL DEFAULT 'PDF',
  storage_key VARCHAR(500) NOT NULL,
  file_url VARCHAR(600) NOT NULL,
  file_size_bytes BIGINT NOT NULL DEFAULT 0,
  checksum_sha256 CHAR(64) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_idoc_invoice (invoice_id),
  CONSTRAINT fk_idoc_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_idoc_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. EXPENSES & VENDORS
CREATE TABLE IF NOT EXISTS expense_categories (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NULL,
  name VARCHAR(120) NOT NULL,
  is_system TINYINT(1) NOT NULL DEFAULT 0,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  UNIQUE KEY uq_ecat_biz_name (business_id, name),
  CONSTRAINT fk_ecat_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS vendors (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  name VARCHAR(200) NOT NULL,
  phone VARCHAR(20) NULL,
  email VARCHAR(255) NULL,
  gstin VARCHAR(15) NULL,
  address VARCHAR(500) NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  version INT NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  deleted_at DATETIME(3) NULL,
  INDEX idx_vendor_biz_name (business_id, name),
  CONSTRAINT fk_vendor_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS expenses (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  category_id CHAR(36) NULL,
  vendor_id CHAR(36) NULL,
  recorded_by CHAR(36) NOT NULL,
  title VARCHAR(200) NOT NULL,
  amount_paise BIGINT NOT NULL,
  payment_mode ENUM('CASH', 'UPI', 'BANK_TRANSFER', 'CARD', 'CHEQUE', 'OTHER') NOT NULL DEFAULT 'CASH',
  expense_date DATE NOT NULL,
  receipt_url VARCHAR(500) NULL,
  notes TEXT NULL,
  version INT NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  deleted_at DATETIME(3) NULL,
  INDEX idx_exp_biz_date (business_id, expense_date),
  CONSTRAINT fk_exp_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_exp_category FOREIGN KEY (category_id) REFERENCES expense_categories(id) ON DELETE SET NULL,
  CONSTRAINT fk_exp_vendor FOREIGN KEY (vendor_id) REFERENCES vendors(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. SYNC, AUDIT, NOTIFICATIONS
CREATE TABLE IF NOT EXISTS sync_logs (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  device_id CHAR(36) NULL,
  user_id CHAR(36) NOT NULL,
  operation_id CHAR(36) NOT NULL,
  entity_type VARCHAR(50) NOT NULL,
  entity_id CHAR(36) NOT NULL,
  action ENUM('CREATE', 'UPDATE', 'DELETE', 'FINALIZE', 'CANCEL') NOT NULL,
  status ENUM('APPLIED', 'DUPLICATE_IGNORED', 'CONFLICT', 'FAILED') NOT NULL,
  conflict_payload_json JSON NULL,
  error_message VARCHAR(500) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_sync_op (business_id, operation_id),
  INDEX idx_sync_biz_created (business_id, created_at),
  CONSTRAINT fk_sync_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS audit_logs (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NULL,
  actor_user_id CHAR(36) NULL,
  action VARCHAR(100) NOT NULL,
  entity_type VARCHAR(60) NOT NULL,
  entity_id CHAR(36) NULL,
  before_json JSON NULL,
  after_json JSON NULL,
  ip_address VARCHAR(64) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_audit_biz_created (business_id, created_at),
  INDEX idx_audit_actor (actor_user_id, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS notifications (
  id CHAR(36) NOT NULL PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  business_id CHAR(36) NULL,
  type VARCHAR(60) NOT NULL,
  title VARCHAR(200) NOT NULL,
  body TEXT NOT NULL,
  data_json JSON NULL,
  is_read TINYINT(1) NOT NULL DEFAULT 0,
  read_at DATETIME(3) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_notif_user_read (user_id, is_read, created_at),
  CONSTRAINT fk_notif_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS schema_migrations (
  version VARCHAR(100) NOT NULL PRIMARY KEY,
  applied_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;
