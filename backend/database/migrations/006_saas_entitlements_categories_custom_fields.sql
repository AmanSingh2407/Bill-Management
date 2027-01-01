-- ============================================================================
-- MIGRATION 006: SaaS Subscriptions, Entitlements, Usage, 35 Business Categories & Custom Fields
-- Non-destructive additive migration preserving existing 001-005 tables
-- ============================================================================

SET @db = DATABASE();

-- 1. Extend subscription_plans for full SaaS plan limits & entitlement flags
SELECT COUNT(*) INTO @sp1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'subscription_plans' AND COLUMN_NAME = 'max_branches';
SET @sql_sp1 = IF(@sp1 = 0, 'ALTER TABLE subscription_plans ADD COLUMN max_branches INT NOT NULL DEFAULT 1 AFTER max_devices', 'SELECT 1');
PREPARE s1 FROM @sql_sp1; EXECUTE s1; DEALLOCATE PREPARE s1;

SELECT COUNT(*) INTO @sp2 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'subscription_plans' AND COLUMN_NAME = 'max_warehouses';
SET @sql_sp2 = IF(@sp2 = 0, 'ALTER TABLE subscription_plans ADD COLUMN max_warehouses INT NOT NULL DEFAULT 1 AFTER max_branches', 'SELECT 1');
PREPARE s2 FROM @sql_sp2; EXECUTE s2; DEALLOCATE PREPARE s2;

SELECT COUNT(*) INTO @sp3 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'subscription_plans' AND COLUMN_NAME = 'max_staff';
SET @sql_sp3 = IF(@sp3 = 0, 'ALTER TABLE subscription_plans ADD COLUMN max_staff INT NOT NULL DEFAULT 2 AFTER max_warehouses', 'SELECT 1');
PREPARE s3 FROM @sql_sp3; EXECUTE s3; DEALLOCATE PREPARE s3;

SELECT COUNT(*) INTO @sp4 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'subscription_plans' AND COLUMN_NAME = 'max_products';
SET @sql_sp4 = IF(@sp4 = 0, 'ALTER TABLE subscription_plans ADD COLUMN max_products INT NULL AFTER max_staff', 'SELECT 1');
PREPARE s4 FROM @sql_sp4; EXECUTE s4; DEALLOCATE PREPARE s4;

SELECT COUNT(*) INTO @sp5 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'subscription_plans' AND COLUMN_NAME = 'max_templates';
SET @sql_sp5 = IF(@sp5 = 0, 'ALTER TABLE subscription_plans ADD COLUMN max_templates INT NULL AFTER max_products', 'SELECT 1');
PREPARE s5 FROM @sql_sp5; EXECUTE s5; DEALLOCATE PREPARE s5;

SELECT COUNT(*) INTO @sp6 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'subscription_plans' AND COLUMN_NAME = 'storage_mb';
SET @sql_sp6 = IF(@sp6 = 0, 'ALTER TABLE subscription_plans ADD COLUMN storage_mb INT NOT NULL DEFAULT 250 AFTER max_templates', 'SELECT 1');
PREPARE s6 FROM @sql_sp6; EXECUTE s6; DEALLOCATE PREPARE s6;

SELECT COUNT(*) INTO @sp7 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'subscription_plans' AND COLUMN_NAME = 'trial_days';
SET @sql_sp7 = IF(@sp7 = 0, 'ALTER TABLE subscription_plans ADD COLUMN trial_days INT NOT NULL DEFAULT 14 AFTER storage_mb', 'SELECT 1');
PREPARE s7 FROM @sql_sp7; EXECUTE s7; DEALLOCATE PREPARE s7;

SELECT COUNT(*) INTO @sp8 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'subscription_plans' AND COLUMN_NAME = 'grace_days';
SET @sql_sp8 = IF(@sp8 = 0, 'ALTER TABLE subscription_plans ADD COLUMN grace_days INT NOT NULL DEFAULT 7 AFTER trial_days', 'SELECT 1');
PREPARE s8 FROM @sql_sp8; EXECUTE s8; DEALLOCATE PREPARE s8;

-- Extend subscriptions lifecycle columns
SELECT COUNT(*) INTO @sub1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'subscriptions' AND COLUMN_NAME = 'grace_until';
SET @sql_sub1 = IF(@sub1 = 0, 'ALTER TABLE subscriptions ADD COLUMN grace_until DATETIME(3) NULL AFTER ends_at', 'SELECT 1');
PREPARE sb1 FROM @sql_sub1; EXECUTE sb1; DEALLOCATE PREPARE sb1;

SELECT COUNT(*) INTO @sub2 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'subscriptions' AND COLUMN_NAME = 'coupon_code';
SET @sql_sub2 = IF(@sub2 = 0, 'ALTER TABLE subscriptions ADD COLUMN coupon_code VARCHAR(40) NULL AFTER auto_renew', 'SELECT 1');
PREPARE sb2 FROM @sql_sub2; EXECUTE sb2; DEALLOCATE PREPARE sb2;

SELECT COUNT(*) INTO @sub3 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'subscriptions' AND COLUMN_NAME = 'offline_grace_hours';
SET @sql_sub3 = IF(@sub3 = 0, 'ALTER TABLE subscriptions ADD COLUMN offline_grace_hours INT NOT NULL DEFAULT 72 AFTER coupon_code', 'SELECT 1');
PREPARE sb3 FROM @sql_sub3; EXECUTE sb3; DEALLOCATE PREPARE sb3;

CREATE TABLE IF NOT EXISTS saas_coupons (
  id CHAR(36) NOT NULL PRIMARY KEY,
  code VARCHAR(40) NOT NULL,
  discount_type ENUM('PERCENTAGE', 'AMOUNT') NOT NULL DEFAULT 'PERCENTAGE',
  discount_value INT NOT NULL,
  max_redemptions INT NULL,
  redemption_count INT NOT NULL DEFAULT 0,
  valid_from DATETIME(3) NULL,
  valid_until DATETIME(3) NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_saas_coupon_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS saas_subscription_history (
  id CHAR(36) NOT NULL PRIMARY KEY,
  subscription_id CHAR(36) NOT NULL,
  user_id CHAR(36) NOT NULL,
  from_plan_id CHAR(36) NULL,
  to_plan_id CHAR(36) NOT NULL,
  event_type VARCHAR(50) NOT NULL,
  notes VARCHAR(300) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_ssh_user (user_id, created_at),
  CONSTRAINT fk_ssh_sub FOREIGN KEY (subscription_id) REFERENCES subscriptions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS saas_subscription_payments (
  id CHAR(36) NOT NULL PRIMARY KEY,
  subscription_id CHAR(36) NOT NULL,
  user_id CHAR(36) NOT NULL,
  provider VARCHAR(40) NOT NULL DEFAULT 'MANUAL_SANDBOX',
  provider_order_id VARCHAR(120) NULL,
  provider_payment_id VARCHAR(120) NULL,
  amount_paise BIGINT NOT NULL,
  currency CHAR(3) NOT NULL DEFAULT 'INR',
  status ENUM('PENDING', 'VERIFIED', 'FAILED', 'REFUNDED') NOT NULL DEFAULT 'PENDING',
  webhook_verified TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_ssp_user (user_id, created_at),
  CONSTRAINT fk_ssp_sub FOREIGN KEY (subscription_id) REFERENCES subscriptions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS saas_usage_records (
  id CHAR(36) NOT NULL PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  business_id CHAR(36) NULL,
  metric_key VARCHAR(60) NOT NULL,
  period_ym CHAR(7) NOT NULL DEFAULT 'ALL',
  used_count INT NOT NULL DEFAULT 0,
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_usage_metric (user_id, business_id, metric_key, period_ym),
  CONSTRAINT fk_usage_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS saas_entitlement_overrides (
  id CHAR(36) NOT NULL PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  business_id CHAR(36) NULL,
  entitlement_key VARCHAR(80) NOT NULL,
  is_enabled TINYINT(1) NOT NULL DEFAULT 1,
  limit_override INT NULL,
  expires_at DATETIME(3) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_ent_override (user_id, business_id, entitlement_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS saas_webhook_events (
  id CHAR(36) NOT NULL PRIMARY KEY,
  provider VARCHAR(40) NOT NULL,
  event_id VARCHAR(120) NOT NULL,
  event_type VARCHAR(80) NOT NULL,
  payload_json JSON NOT NULL,
  processed TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_webhook_event (provider, event_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Universal Business Category (35+ industries) & Dynamic Module Engine
CREATE TABLE IF NOT EXISTS business_categories (
  id CHAR(36) NOT NULL PRIMARY KEY,
  code VARCHAR(60) NOT NULL,
  name VARCHAR(120) NOT NULL,
  industry_group VARCHAR(60) NOT NULL,
  description VARCHAR(400) NULL,
  icon_name VARCHAR(60) NOT NULL DEFAULT 'storefront',
  default_modules_json JSON NOT NULL,
  default_units_json JSON NULL,
  default_widgets_json JSON NULL,
  product_field_hints_json JSON NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  sort_order INT NOT NULL DEFAULT 100,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_bcat_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS business_enabled_modules (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  module_key VARCHAR(60) NOT NULL,
  is_enabled TINYINT(1) NOT NULL DEFAULT 1,
  config_json JSON NULL,
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_bem_biz_mod (business_id, module_key),
  CONSTRAINT fk_bem_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Dynamic Custom Field Engine
CREATE TABLE IF NOT EXISTS custom_field_definitions (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  entity_type ENUM('PRODUCT', 'CUSTOMER', 'SUPPLIER', 'INVOICE', 'PURCHASE', 'SERVICE', 'JOB_CARD') NOT NULL,
  field_key VARCHAR(80) NOT NULL,
  label VARCHAR(120) NOT NULL,
  field_type ENUM('TEXT', 'LONG_TEXT', 'INTEGER', 'DECIMAL', 'DATE', 'DATETIME', 'DROPDOWN', 'MULTI_SELECT', 'CHECKBOX', 'BOOLEAN', 'EMAIL', 'PHONE', 'URL', 'IMAGE', 'FILE') NOT NULL DEFAULT 'TEXT',
  placeholder VARCHAR(200) NULL,
  default_value VARCHAR(500) NULL,
  options_json JSON NULL,
  validation_json JSON NULL,
  is_required TINYINT(1) NOT NULL DEFAULT 0,
  is_searchable TINYINT(1) NOT NULL DEFAULT 0,
  is_filterable TINYINT(1) NOT NULL DEFAULT 0,
  show_on_invoice TINYINT(1) NOT NULL DEFAULT 0,
  sort_order INT NOT NULL DEFAULT 0,
  schema_version INT NOT NULL DEFAULT 1,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_cfd_biz_entity_key (business_id, entity_type, field_key),
  CONSTRAINT fk_cfd_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS custom_field_values (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  field_id CHAR(36) NOT NULL,
  entity_type VARCHAR(30) NOT NULL,
  entity_id CHAR(36) NOT NULL,
  value_text TEXT NULL,
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_cfv_entity_field (business_id, entity_id, field_id),
  CONSTRAINT fk_cfv_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_cfv_field FOREIGN KEY (field_id) REFERENCES custom_field_definitions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
