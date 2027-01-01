-- ============================================================================
-- Seed SaaS Plans (with full entitlement keys) & 35 Universal Business Categories
-- ============================================================================

INSERT INTO subscription_plans
  (id, code, name, description, price_monthly_paise, price_yearly_paise, max_businesses, max_devices, max_branches, max_warehouses, max_staff, max_products, max_templates, max_monthly_invoices, storage_mb, trial_days, grace_days, features_json)
VALUES
  (
    '10000000-0000-0000-0000-000000000001',
    'FREE',
    'Starter Free',
    'Single store offline & GST billing with core catalog & reports.',
    0, 0, 1, 1, 1, 1, 2, 200, 2, 100, 250, 14, 7,
    '{"billing.basic":true,"billing.gst":true,"billing.unlimited":false,"pos.advanced":false,"inventory.basic":true,"inventory.batch_tracking":false,"inventory.serial_tracking":false,"invoice.custom_designer":false,"reports.advanced":false,"staff.management":false,"branches.management":false,"warehouses.management":false,"custom_fields":true,"accounting.basic":false,"loyalty.crm":false,"industry.pharmacy":false,"industry.restaurant":false,"industry.jewellery":false,"industry.repair":false,"sync.cloud":true,"storage.cloud":false,"api.access":false}'
  ),
  (
    '10000000-0000-0000-0000-000000000004',
    'STARTER',
    'Starter Retail',
    'Growing retail shop with POS counter, expenses, and 2 staff.',
    24900, 249900, 2, 2, 1, 1, 5, 2000, 5, 1000, 1024, 14, 7,
    '{"billing.basic":true,"billing.gst":true,"billing.unlimited":true,"pos.advanced":true,"inventory.basic":true,"inventory.batch_tracking":false,"inventory.serial_tracking":false,"invoice.custom_designer":true,"reports.advanced":true,"staff.management":true,"branches.management":false,"warehouses.management":false,"custom_fields":true,"accounting.basic":true,"loyalty.crm":true,"industry.pharmacy":false,"industry.restaurant":true,"industry.jewellery":false,"industry.repair":true,"sync.cloud":true,"storage.cloud":true,"api.access":false}'
  ),
  (
    '10000000-0000-0000-0000-000000000002',
    'PRO',
    'Professional',
    'Multi-business POS, batches/serials, custom designer & all industry modules.',
    49900, 499900, 5, 5, 3, 3, 15, NULL, NULL, NULL, 5120, 14, 7,
    '{"billing.basic":true,"billing.gst":true,"billing.unlimited":true,"pos.advanced":true,"inventory.basic":true,"inventory.batch_tracking":true,"inventory.serial_tracking":true,"invoice.custom_designer":true,"reports.advanced":true,"staff.management":true,"branches.management":true,"warehouses.management":true,"custom_fields":true,"accounting.basic":true,"loyalty.crm":true,"industry.pharmacy":true,"industry.restaurant":true,"industry.jewellery":true,"industry.repair":true,"sync.cloud":true,"storage.cloud":true,"api.access":false}'
  ),
  (
    '10000000-0000-0000-0000-000000000003',
    'ENTERPRISE',
    'Enterprise Scale',
    'Multi-branch/warehouse enterprise billing, full accounting & API access.',
    149900, 1499900, 50, 50, 25, 25, 200, NULL, NULL, NULL, 51200, 30, 14,
    '{"billing.basic":true,"billing.gst":true,"billing.unlimited":true,"pos.advanced":true,"inventory.basic":true,"inventory.batch_tracking":true,"inventory.serial_tracking":true,"invoice.custom_designer":true,"reports.advanced":true,"staff.management":true,"branches.management":true,"warehouses.management":true,"custom_fields":true,"accounting.basic":true,"loyalty.crm":true,"industry.pharmacy":true,"industry.restaurant":true,"industry.jewellery":true,"industry.repair":true,"sync.cloud":true,"storage.cloud":true,"api.access":true}'
  )
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  description = VALUES(description),
  price_monthly_paise = VALUES(price_monthly_paise),
  price_yearly_paise = VALUES(price_yearly_paise),
  max_businesses = VALUES(max_businesses),
  max_devices = VALUES(max_devices),
  max_branches = VALUES(max_branches),
  max_warehouses = VALUES(max_warehouses),
  max_staff = VALUES(max_staff),
  max_products = VALUES(max_products),
  max_templates = VALUES(max_templates),
  max_monthly_invoices = VALUES(max_monthly_invoices),
  storage_mb = VALUES(storage_mb),
  features_json = VALUES(features_json);

INSERT IGNORE INTO saas_coupons (id, code, discount_type, discount_value, max_redemptions, is_active) VALUES
  ('90000000-0000-0000-0000-000000000001', 'LAUNCH20', 'PERCENTAGE', 2000, 1000, 1),
  ('90000000-0000-0000-0000-000000000002', 'FLAT100', 'AMOUNT', 10000, 500, 1);

INSERT IGNORE INTO business_categories (id, code, name, industry_group, description, icon_name, default_modules_json, default_units_json, sort_order) VALUES
  ('c0000000-0000-0000-0000-000000000001', 'GROCERY_STORE', 'Grocery Store', 'RETAIL', 'Weighted goods, loose billing, fast POS & low-stock alerts', 'local_grocery_store', '["billing","pos","inventory","purchases","suppliers","expenses","reports","loyalty","industry_grocery"]', '["KG","GM","LTR","PKT","PCS"]', 1),
  ('c0000000-0000-0000-0000-000000000002', 'KIRANA_STORE', 'Kirana Store', 'RETAIL', 'Quick counter billing, udhar ledger & loose quantity items', 'store', '["billing","pos","inventory","customers","expenses","reports","industry_grocery"]', '["KG","GM","PKT","PCS"]', 2),
  ('c0000000-0000-0000-0000-000000000003', 'SUPERMARKET', 'Supermarket', 'RETAIL', 'Weighted barcodes, multi-counter POS, batches & expiry alerts', 'shopping_cart', '["billing","pos","inventory","batches","purchases","suppliers","expenses","reports","loyalty","staff","industry_grocery"]', '["KG","GM","LTR","BOX","PCS"]', 3),
  ('c0000000-0000-0000-0000-000000000004', 'DEPARTMENTAL_STORE', 'Departmental Store', 'RETAIL', 'Multi-category retail with variants, POS & loyalty', 'storefront', '["billing","pos","inventory","variants","purchases","suppliers","expenses","reports","loyalty"]', '["PCS","BOX","SET"]', 4),
  ('c0000000-0000-0000-0000-000000000005', 'MEDICAL_STORE', 'Medical Store', 'PHARMACY', 'Batch, expiry, FEFO stock selection & prescription notes', 'medical_services', '["billing","pos","inventory","batches","purchases","suppliers","expenses","reports","industry_pharmacy"]', '["STRIP","BOTTLE","BOX","PCS"]', 5),
  ('c0000000-0000-0000-0000-000000000006', 'PHARMACY', 'Pharmacy', 'PHARMACY', 'FEFO expiry tracking, drug licence metadata & generic search', 'local_pharmacy', '["billing","pos","inventory","batches","purchases","suppliers","expenses","reports","industry_pharmacy"]', '["STRIP","TAB","BOTTLE","PCS"]', 6),
  ('c0000000-0000-0000-0000-000000000007', 'CLOTHING_STORE', 'Clothing Store', 'APPAREL', 'Size & colour variants, exchange handling & seasonal stock', 'checkroom', '["billing","pos","inventory","variants","purchases","suppliers","expenses","reports","loyalty","industry_apparel"]', '["PCS","SET","BOX"]', 7),
  ('c0000000-0000-0000-0000-000000000008', 'FOOTWEAR_STORE', 'Footwear Store', 'APPAREL', 'Size matrix, pair pricing & variant barcodes', 'directions_run', '["billing","pos","inventory","variants","purchases","suppliers","expenses","reports","industry_apparel"]', '["PAIR","BOX","PCS"]', 8),
  ('c0000000-0000-0000-0000-000000000009', 'JEWELLERY_SHOP', 'Jewellery Shop', 'LUXURY', 'Gold/silver purity, gross/net weight & making charges', 'diamond', '["billing","inventory","customers","expenses","reports","accounting","industry_jewellery"]', '["GM","MG","PCS"]', 9),
  ('c0000000-0000-0000-0000-000000000010', 'ELECTRONICS_STORE', 'Electronics Store', 'ELECTRONICS', 'Serial numbers, warranty tracking & EMI/part payments', 'devices', '["billing","pos","inventory","serials","purchases","suppliers","expenses","reports","industry_electronics"]', '["PCS","BOX","SET"]', 10),
  ('c0000000-0000-0000-0000-000000000011', 'MOBILE_SHOP', 'Mobile Shop', 'ELECTRONICS', 'IMEI numbers, accessory bundles & repair receipts', 'smartphone', '["billing","pos","inventory","serials","purchases","suppliers","expenses","reports","industry_electronics"]', '["PCS","BOX"]', 11),
  ('c0000000-0000-0000-0000-000000000012', 'COMPUTER_ACCESSORIES', 'Computer Accessories Shop', 'ELECTRONICS', 'Serial tracking, warranty & B2B GST quotations', 'computer', '["billing","pos","inventory","serials","quotations","purchases","suppliers","reports","industry_electronics"]', '["PCS","SET","BOX"]', 12),
  ('c0000000-0000-0000-0000-000000000013', 'HARDWARE_SHOP', 'Hardware Shop', 'HARDWARE', 'Length/weight conversions, wholesale & contractor ledgers', 'hardware', '["billing","pos","inventory","purchases","suppliers","expenses","reports","industry_hardware"]', '["PCS","KG","MTR","BOX","FEET"]', 13),
  ('c0000000-0000-0000-0000-000000000014', 'ELECTRICAL_SHOP', 'Electrical Shop', 'HARDWARE', 'Wire length coils, warranty items & B2B billing', 'electrical_services', '["billing","inventory","serials","purchases","suppliers","expenses","reports","industry_hardware"]', '["MTR","COIL","PCS","BOX"]', 14),
  ('c0000000-0000-0000-0000-000000000015', 'FURNITURE_SHOP', 'Furniture Shop', 'RETAIL', 'Custom orders, delivery challans & part advances', 'chair', '["billing","inventory","quotations","purchases","suppliers","expenses","reports"]', '["PCS","SET"]', 15),
  ('c0000000-0000-0000-0000-000000000016', 'RESTAURANT', 'Restaurant', 'FOOD', 'Table management, KOT, dine-in/takeaway & split bills', 'restaurant', '["billing","pos","inventory","expenses","reports","staff","industry_restaurant"]', '["PLATE","PCS","BOTTLE"]', 16),
  ('c0000000-0000-0000-0000-000000000017', 'CAFE', 'Café', 'FOOD', 'Fast counter POS, modifiers, add-ons & 80mm thermal receipts', 'local_cafe', '["billing","pos","inventory","expenses","reports","industry_restaurant"]', '["CUP","PCS","ML"]', 17),
  ('c0000000-0000-0000-0000-000000000018', 'BAKERY', 'Bakery', 'FOOD', 'Weight-based billing, batch expiry & pre-orders', 'bakery_dining', '["billing","pos","inventory","batches","expenses","reports","industry_bakery"]', '["KG","GM","PCS","BOX"]', 18),
  ('c0000000-0000-0000-0000-000000000019', 'SWEET_SHOP', 'Sweet Shop', 'FOOD', 'Loose weight trays, gift hampers & festival bulk orders', 'cake', '["billing","pos","inventory","batches","expenses","reports","industry_bakery"]', '["KG","GM","BOX","PCS"]', 19),
  ('c0000000-0000-0000-0000-000000000020', 'DAIRY_SHOP', 'Dairy Shop', 'FOOD', 'Daily recurring delivery schedules & monthly statements', 'water_drop', '["billing","pos","inventory","customers","expenses","reports","industry_dairy"]', '["LTR","ML","PKT","KG"]', 20),
  ('c0000000-0000-0000-0000-000000000021', 'FRUIT_VEGETABLE', 'Fruit & Vegetable Shop', 'FOOD', 'Rapid loose-weight POS & daily fresh stock adjustments', 'eco', '["billing","pos","inventory","expenses","reports","industry_grocery"]', '["KG","GM","DOZEN","PCS"]', 21),
  ('c0000000-0000-0000-0000-000000000022', 'STATIONERY_SHOP', 'Stationery Shop', 'RETAIL', 'Bulk packet/piece conversions, institutional bills & POS', 'edit_note', '["billing","pos","inventory","purchases","suppliers","expenses","reports"]', '["PCS","PKT","BOX","DOZEN"]', 22),
  ('c0000000-0000-0000-0000-000000000023', 'BOOKSHOP', 'Bookshop', 'RETAIL', 'ISBN/barcode search, academic bundles & exempt GST books', 'menu_book', '["billing","pos","inventory","purchases","suppliers","expenses","reports"]', '["PCS","SET","BOX"]', 23),
  ('c0000000-0000-0000-0000-000000000024', 'COSMETIC_SHOP', 'Cosmetic Shop', 'RETAIL', 'Shade/size variants, batch expiry & loyalty points', 'face', '["billing","pos","inventory","variants","batches","loyalty","reports"]', '["PCS","ML","GM","BOX"]', 24),
  ('c0000000-0000-0000-0000-000000000025', 'SALON', 'Salon & Spa', 'SERVICES', 'Service catalogue, appointments, staff commission & memberships', 'content_cut', '["billing","pos","customers","expenses","reports","staff","loyalty","industry_salon"]', '["SRV","HRS","PCS"]', 25),
  ('c0000000-0000-0000-0000-000000000026', 'AUTO_SPARE_PARTS', 'Automobile Spare Parts Shop', 'AUTO', 'Part numbers, wholesale discounts & vehicle compatibility custom fields', 'car_repair', '["billing","pos","inventory","serials","purchases","suppliers","reports","industry_auto"]', '["PCS","SET","LTR","BOX"]', 26),
  ('c0000000-0000-0000-0000-000000000027', 'VEHICLE_SERVICE', 'Vehicle Service Centre', 'AUTO', 'Job cards, vehicle reg/VIN, technician assignment & spare billing', 'build', '["billing","inventory","customers","expenses","reports","staff","industry_auto"]', '["SRV","HRS","PCS","LTR"]', 27),
  ('c0000000-0000-0000-0000-000000000028', 'BUILDING_MATERIAL', 'Building Material Supplier', 'WHOLESALE', 'Area/volume/weight billing, delivery challans & credit limits', 'foundation', '["billing","inventory","quotations","purchases","suppliers","expenses","reports","industry_hardware"]', '["SQFT","KG","TON","PCS","BAG"]', 28),
  ('c0000000-0000-0000-0000-000000000029', 'AGRICULTURE_SHOP', 'Agricultural Products Shop', 'RETAIL', 'Seeds/fertilizer batches, expiry & seasonal wholesale billing', 'agriculture', '["billing","inventory","batches","purchases","suppliers","expenses","reports"]', '["BAG","KG","LTR","PCS"]', 29),
  ('c0000000-0000-0000-0000-000000000030', 'WHOLESALE', 'Wholesale Business', 'WHOLESALE', 'Tiered wholesale pricing, bulk orders, challans & AP/AR ledgers', 'warehouse', '["billing","inventory","quotations","purchases","suppliers","expenses","reports","accounting","branches","warehouses","industry_wholesale"]', '["BOX","CASE","KG","PCS","DOZEN"]', 30),
  ('c0000000-0000-0000-0000-000000000031', 'DISTRIBUTOR', 'Distributor', 'WHOLESALE', 'Route sales reps, multi-warehouse stock transfers & credit control', 'local_shipping', '["billing","inventory","quotations","purchases","suppliers","expenses","reports","accounting","staff","branches","warehouses","industry_wholesale"]', '["BOX","CASE","PKT","PCS"]', 31),
  ('c0000000-0000-0000-0000-000000000032', 'MANUFACTURING', 'Manufacturing Business', 'MANUFACTURING', 'Raw materials, Bill of Materials (BOM), batches & finished goods costing', 'precision_manufacturing', '["billing","inventory","batches","purchases","suppliers","expenses","reports","accounting","warehouses","industry_manufacturing"]', '["KG","MTR","UNIT","BOX","PCS"]', 32),
  ('c0000000-0000-0000-0000-000000000033', 'PROFESSIONAL_SERVICE', 'Professional Service Provider', 'SERVICES', 'SAC GST billing, quotations, retainers & time/hourly billing', 'work_outline', '["billing","quotations","customers","expenses","reports","accounting"]', '["SRV","HRS","DAY","MTH"]', 33),
  ('c0000000-0000-0000-0000-000000000034', 'REPAIR_SERVICE', 'Repair Service Business', 'SERVICES', 'Repair tickets, device serial tracking, parts & labour invoices', 'handyman', '["billing","inventory","serials","customers","expenses","reports","industry_auto"]', '["SRV","HRS","PCS"]', 34),
  ('c0000000-0000-0000-0000-000000000035', 'CUSTOM_BUSINESS', 'Custom Business Category', 'CUSTOM', 'Configure custom modules, units & custom fields for any commercial establishment', 'tune', '["billing","pos","inventory","purchases","suppliers","expenses","reports"]', '["PCS","HRS","KG","BOX"]', 35);
