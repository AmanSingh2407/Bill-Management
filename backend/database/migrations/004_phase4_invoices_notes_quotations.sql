-- Phase 4 Schema Additions: Complete Invoice Generator, GST Snapshots, Number Ranges, Notes & Quotations
-- Preserves all Phase 1, Phase 2, and Phase 3 tables and data.

ALTER TABLE invoices
  ADD COLUMN discount_type ENUM('AMOUNT', 'PERCENTAGE') NOT NULL DEFAULT 'AMOUNT' AFTER item_discount_paise,
  ADD COLUMN discount_value INT NOT NULL DEFAULT 0 AFTER discount_type,
  ADD COLUMN converted_from_id CHAR(36) NULL AFTER reference_invoice_id,
  ADD COLUMN validity_date DATE NULL AFTER due_date,
  ADD COLUMN credit_debit_reason VARCHAR(255) NULL AFTER cancel_reason;

ALTER TABLE invoice_items
  ADD COLUMN discount_type ENUM('AMOUNT', 'PERCENTAGE') NOT NULL DEFAULT 'AMOUNT' AFTER discount_paise,
  ADD COLUMN discount_value INT NOT NULL DEFAULT 0 AFTER discount_type;

ALTER TABLE invoice_sequences
  ADD COLUMN suffix VARCHAR(30) NOT NULL DEFAULT '' AFTER prefix,
  ADD COLUMN number_format VARCHAR(80) NOT NULL DEFAULT '{PREFIX}/{FY}/{SEQ}' AFTER suffix;

CREATE TABLE IF NOT EXISTS invoice_number_ranges (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  sequence_id CHAR(36) NOT NULL,
  device_id CHAR(36) NULL,
  start_number INT NOT NULL,
  end_number INT NOT NULL,
  next_number INT NOT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_inr_biz_seq (business_id, sequence_id),
  CONSTRAINT fk_inr_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_inr_sequence FOREIGN KEY (sequence_id) REFERENCES invoice_sequences(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS credit_notes (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  original_invoice_id CHAR(36) NULL,
  invoice_record_id CHAR(36) NOT NULL,
  note_number VARCHAR(60) NULL,
  reason VARCHAR(255) NULL,
  grand_total_paise BIGINT NOT NULL DEFAULT 0,
  created_by CHAR(36) NOT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_cn_biz (business_id, original_invoice_id),
  CONSTRAINT fk_cn_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS credit_note_items (
  id CHAR(36) NOT NULL PRIMARY KEY,
  credit_note_id CHAR(36) NOT NULL,
  item_name VARCHAR(200) NOT NULL,
  quantity DECIMAL(12,3) NOT NULL,
  unit_price_paise BIGINT NOT NULL,
  tax_rate_bps INT NOT NULL DEFAULT 0,
  line_total_paise BIGINT NOT NULL DEFAULT 0,
  CONSTRAINT fk_cni_cn FOREIGN KEY (credit_note_id) REFERENCES credit_notes(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS debit_notes (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  original_invoice_id CHAR(36) NULL,
  invoice_record_id CHAR(36) NOT NULL,
  note_number VARCHAR(60) NULL,
  reason VARCHAR(255) NULL,
  grand_total_paise BIGINT NOT NULL DEFAULT 0,
  created_by CHAR(36) NOT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_dn_biz (business_id, original_invoice_id),
  CONSTRAINT fk_dn_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS debit_note_items (
  id CHAR(36) NOT NULL PRIMARY KEY,
  debit_note_id CHAR(36) NOT NULL,
  item_name VARCHAR(200) NOT NULL,
  quantity DECIMAL(12,3) NOT NULL,
  unit_price_paise BIGINT NOT NULL,
  tax_rate_bps INT NOT NULL DEFAULT 0,
  line_total_paise BIGINT NOT NULL DEFAULT 0,
  CONSTRAINT fk_dni_dn FOREIGN KEY (debit_note_id) REFERENCES debit_notes(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS quotations (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  invoice_record_id CHAR(36) NOT NULL,
  quotation_number VARCHAR(60) NULL,
  validity_date DATE NULL,
  status VARCHAR(30) NOT NULL DEFAULT 'DRAFT',
  converted_invoice_id CHAR(36) NULL,
  grand_total_paise BIGINT NOT NULL DEFAULT 0,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_qtn_biz (business_id, status),
  CONSTRAINT fk_qtn_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS quotation_items (
  id CHAR(36) NOT NULL PRIMARY KEY,
  quotation_id CHAR(36) NOT NULL,
  item_name VARCHAR(200) NOT NULL,
  quantity DECIMAL(12,3) NOT NULL,
  unit_price_paise BIGINT NOT NULL,
  tax_rate_bps INT NOT NULL DEFAULT 0,
  line_total_paise BIGINT NOT NULL DEFAULT 0,
  CONSTRAINT fk_qi_qtn FOREIGN KEY (quotation_id) REFERENCES quotations(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS invoice_audit_logs (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  invoice_id CHAR(36) NOT NULL,
  actor_user_id CHAR(36) NULL,
  action VARCHAR(80) NOT NULL,
  details_json JSON NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_ial_biz_inv (business_id, invoice_id, created_at),
  CONSTRAINT fk_ial_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
