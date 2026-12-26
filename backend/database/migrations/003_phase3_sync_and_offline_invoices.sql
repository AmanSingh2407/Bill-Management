-- Phase 3 Schema Additions: Offline Invoices, Idempotent Payments & Incremental Sync Cursors
-- Preserves all Phase 1 and Phase 2 tables and data.

ALTER TABLE invoices
  ADD COLUMN deleted_at DATETIME(3) NULL AFTER updated_at,
  ADD INDEX idx_inv_biz_updated (business_id, updated_at);

ALTER TABLE invoice_payments
  ADD COLUMN payment_source ENUM('LOCAL_RECORDED', 'SERVER_RECORDED', 'GATEWAY_VERIFIED') NOT NULL DEFAULT 'SERVER_RECORDED' AFTER status,
  ADD COLUMN idempotency_key CHAR(36) NULL AFTER reference_no,
  ADD COLUMN updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) AFTER created_at,
  ADD UNIQUE KEY uq_ipay_idemp (business_id, idempotency_key),
  ADD INDEX idx_ipay_biz_updated (business_id, updated_at);
