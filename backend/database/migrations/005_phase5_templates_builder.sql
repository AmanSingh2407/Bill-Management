-- ============================================================================
-- PHASE 5 MIGRATION: Custom Invoice Designer, Elements, Settings & Assets
-- Non-destructive incremental migration on top of Phases 1-4
-- ============================================================================

SET @db = DATABASE();

-- Extend invoice_templates with gallery metadata, custom page sizing, and soft-delete
SELECT COUNT(*) INTO @c1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'invoice_templates' AND COLUMN_NAME = 'description';
SET @s1 = IF(@c1 = 0, 'ALTER TABLE invoice_templates ADD COLUMN description VARCHAR(500) NULL AFTER name', 'SELECT 1');
PREPARE st1 FROM @s1; EXECUTE st1; DEALLOCATE PREPARE st1;

SELECT COUNT(*) INTO @c2 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'invoice_templates' AND COLUMN_NAME = 'preset_key';
SET @s2 = IF(@c2 = 0, 'ALTER TABLE invoice_templates ADD COLUMN preset_key VARCHAR(64) NULL AFTER description', 'SELECT 1');
PREPARE st2 FROM @s2; EXECUTE st2; DEALLOCATE PREPARE st2;

SELECT COUNT(*) INTO @c3 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'invoice_templates' AND COLUMN_NAME = 'supported_doc_types_json';
SET @s3 = IF(@c3 = 0, 'ALTER TABLE invoice_templates ADD COLUMN supported_doc_types_json JSON NULL AFTER preset_key', 'SELECT 1');
PREPARE st3 FROM @s3; EXECUTE st3; DEALLOCATE PREPARE st3;

SELECT COUNT(*) INTO @c4 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'invoice_templates' AND COLUMN_NAME = 'custom_width_mm';
SET @s4 = IF(@c4 = 0, 'ALTER TABLE invoice_templates ADD COLUMN custom_width_mm DECIMAL(7,2) NOT NULL DEFAULT 210.00 AFTER orientation', 'SELECT 1');
PREPARE st4 FROM @s4; EXECUTE st4; DEALLOCATE PREPARE st4;

SELECT COUNT(*) INTO @c5 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'invoice_templates' AND COLUMN_NAME = 'custom_height_mm';
SET @s5 = IF(@c5 = 0, 'ALTER TABLE invoice_templates ADD COLUMN custom_height_mm DECIMAL(7,2) NOT NULL DEFAULT 297.00 AFTER custom_width_mm', 'SELECT 1');
PREPARE st5 FROM @s5; EXECUTE st5; DEALLOCATE PREPARE st5;

SELECT COUNT(*) INTO @c6 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'invoice_templates' AND COLUMN_NAME = 'deleted_at';
SET @s6 = IF(@c6 = 0, 'ALTER TABLE invoice_templates ADD COLUMN deleted_at DATETIME(3) NULL AFTER updated_at', 'SELECT 1');
PREPARE st6 FROM @s6; EXECUTE st6; DEALLOCATE PREPARE st6;

-- Normalized element placements per template version
CREATE TABLE IF NOT EXISTS template_elements (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  template_id CHAR(36) NOT NULL,
  version_id CHAR(36) NOT NULL,
  element_key VARCHAR(80) NOT NULL,
  element_type VARCHAR(50) NOT NULL,
  sort_order INT NOT NULL DEFAULT 0,
  is_visible TINYINT(1) NOT NULL DEFAULT 1,
  props_json JSON NOT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_te_tpl_ver (template_id, version_id, sort_order),
  CONSTRAINT fk_te_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_te_template FOREIGN KEY (template_id) REFERENCES invoice_templates(id) ON DELETE CASCADE,
  CONSTRAINT fk_te_version FOREIGN KEY (version_id) REFERENCES template_versions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Per-business default template mapping & branding preferences
CREATE TABLE IF NOT EXISTS business_template_settings (
  business_id CHAR(36) NOT NULL PRIMARY KEY,
  default_template_id CHAR(36) NULL,
  auto_snapshot_on_finalize TINYINT(1) NOT NULL DEFAULT 1,
  logo_url VARCHAR(500) NULL,
  signature_url VARCHAR(500) NULL,
  stamp_url VARCHAR(500) NULL,
  updated_by CHAR(36) NULL,
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  CONSTRAINT fk_bts_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_bts_default_tpl FOREIGN KEY (default_template_id) REFERENCES invoice_templates(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Uploaded template assets (logo, signature, stamp, watermark)
CREATE TABLE IF NOT EXISTS template_assets (
  id CHAR(36) NOT NULL PRIMARY KEY,
  business_id CHAR(36) NOT NULL,
  template_id CHAR(36) NULL,
  asset_type ENUM('LOGO', 'SIGNATURE', 'STAMP', 'WATERMARK') NOT NULL,
  storage_key VARCHAR(500) NOT NULL,
  url VARCHAR(500) NOT NULL,
  mime_type VARCHAR(80) NOT NULL,
  size_bytes INT NOT NULL,
  created_by CHAR(36) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX idx_ta_biz_type (business_id, asset_type),
  CONSTRAINT fk_ta_business FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE,
  CONSTRAINT fk_ta_template FOREIGN KEY (template_id) REFERENCES invoice_templates(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
