-- Phase 2 Schema Additions (MySQL 8.0 compatible)
-- Preserves all Phase 1 tables and data.

ALTER TABLE customers
  ADD COLUMN customer_type ENUM('INDIVIDUAL', 'BUSINESS') NOT NULL DEFAULT 'INDIVIDUAL' AFTER name;

ALTER TABLE products
  ADD COLUMN mrp_paise BIGINT NULL AFTER selling_price_paise,
  ADD COLUMN discount_bps INT NOT NULL DEFAULT 0 AFTER mrp_paise,
  ADD COLUMN gst_rate_bps INT NOT NULL DEFAULT 0 AFTER discount_bps;

ALTER TABLE product_categories
  ADD COLUMN version INT NOT NULL DEFAULT 1 AFTER is_active,
  ADD COLUMN deleted_at DATETIME(3) NULL AFTER updated_at;

ALTER TABLE units
  ADD COLUMN is_active TINYINT(1) NOT NULL DEFAULT 1 AFTER is_system,
  ADD COLUMN version INT NOT NULL DEFAULT 1 AFTER is_active,
  ADD COLUMN updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) AFTER created_at,
  ADD COLUMN deleted_at DATETIME(3) NULL AFTER updated_at;

ALTER TABLE product_barcodes
  ADD COLUMN updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) AFTER created_at;
