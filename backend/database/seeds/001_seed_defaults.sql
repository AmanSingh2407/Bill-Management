-- Default System Seed Data (Idempotent)

INSERT IGNORE INTO subscription_plans (id, code, name, description, price_monthly_paise, price_yearly_paise, max_businesses, max_devices, max_monthly_invoices, features_json) VALUES
  ('10000000-0000-0000-0000-000000000001', 'FREE', 'Starter Free', 'Single business offline & online billing', 0, 0, 1, 1, 100, '{"customTemplates": false, "multiUser": false, "cloudBackup": true}'),
  ('10000000-0000-0000-0000-000000000002', 'PRO', 'Business Pro', 'Multi-business GST billing with custom templates', 49900, 499900, 5, 5, NULL, '{"customTemplates": true, "multiUser": true, "cloudBackup": true}'),
  ('10000000-0000-0000-0000-000000000003', 'ENTERPRISE', 'Enterprise Scale', 'Unlimited businesses, devices, and priority support', 149900, 1499900, 50, 50, NULL, '{"customTemplates": true, "multiUser": true, "cloudBackup": true, "auditExports": true}');

INSERT IGNORE INTO units (id, business_id, code, name, is_system) VALUES
  ('20000000-0000-0000-0000-000000000001', NULL, 'PCS', 'Pieces', 1),
  ('20000000-0000-0000-0000-000000000002', NULL, 'NOS', 'Numbers', 1),
  ('20000000-0000-0000-0000-000000000003', NULL, 'KG', 'Kilograms', 1),
  ('20000000-0000-0000-0000-000000000004', NULL, 'GM', 'Grams', 1),
  ('20000000-0000-0000-0000-000000000005', NULL, 'LTR', 'Litres', 1),
  ('20000000-0000-0000-0000-000000000006', NULL, 'BOX', 'Box', 1),
  ('20000000-0000-0000-0000-000000000007', NULL, 'HRS', 'Hours', 1),
  ('20000000-0000-0000-0000-000000000008', NULL, 'SRV', 'Service', 1);

INSERT IGNORE INTO tax_rates (id, business_id, name, rate_bps, cgst_bps, sgst_bps, igst_bps, cess_bps, is_exempt, is_non_gst, effective_from) VALUES
  ('30000000-0000-0000-0000-000000000001', NULL, 'GST 0% (Zero Rated)', 0, 0, 0, 0, 0, 0, 0, '2017-07-01'),
  ('30000000-0000-0000-0000-000000000002', NULL, 'GST Exempt', 0, 0, 0, 0, 0, 1, 0, '2017-07-01'),
  ('30000000-0000-0000-0000-000000000003', NULL, 'Non-GST', 0, 0, 0, 0, 0, 0, 1, '2017-07-01'),
  ('30000000-0000-0000-0000-000000000004', NULL, 'GST 5%', 500, 250, 250, 500, 0, 0, 0, '2017-07-01'),
  ('30000000-0000-0000-0000-000000000005', NULL, 'GST 12%', 1200, 600, 600, 1200, 0, 0, 0, '2017-07-01'),
  ('30000000-0000-0000-0000-000000000006', NULL, 'GST 18%', 1800, 900, 900, 1800, 0, 0, 0, '2017-07-01'),
  ('30000000-0000-0000-0000-000000000007', NULL, 'GST 28%', 2800, 1400, 1400, 2800, 0, 0, 0, '2017-07-01');

INSERT IGNORE INTO payment_methods (id, business_id, code, name, is_system) VALUES
  ('40000000-0000-0000-0000-000000000001', NULL, 'CASH', 'Cash', 1),
  ('40000000-0000-0000-0000-000000000002', NULL, 'UPI', 'UPI', 1),
  ('40000000-0000-0000-0000-000000000003', NULL, 'BANK_TRANSFER', 'Bank Transfer', 1),
  ('40000000-0000-0000-0000-000000000004', NULL, 'CARD', 'Debit/Credit Card', 1),
  ('40000000-0000-0000-0000-000000000005', NULL, 'CHEQUE', 'Cheque', 1),
  ('40000000-0000-0000-0000-000000000006', NULL, 'OTHER', 'Other', 1);

INSERT IGNORE INTO expense_categories (id, business_id, name, is_system) VALUES
  ('50000000-0000-0000-0000-000000000001', NULL, 'Rent & Utilities', 1),
  ('50000000-0000-0000-0000-000000000002', NULL, 'Inventory Purchase', 1),
  ('50000000-0000-0000-0000-000000000003', NULL, 'Salaries & Wages', 1),
  ('50000000-0000-0000-0000-000000000004', NULL, 'Shipping & Logistics', 1),
  ('50000000-0000-0000-0000-000000000005', NULL, 'Marketing & Misc', 1);
