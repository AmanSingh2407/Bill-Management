const bcrypt = require('bcryptjs');
const { getDefaultPermissionsForRole } = require('../../src/shared/permissions');
const { getFinancialYearLabel } = require('../../src/shared/gstin');

const DEMO_USER_ID = '90000000-0000-0000-0000-000000000001';
const DEMO_BIZ_1_ID = '91000000-0000-0000-0000-000000000001';
const DEMO_BIZ_2_ID = '91000000-0000-0000-0000-000000000002';

async function seedDemoAccount(conn) {
  const [existing] = await conn.query('SELECT id FROM users WHERE email = ? LIMIT 1', [
    'demo@smartbilling.in',
  ]);
  if (existing.length > 0) {
    console.log('[seed] Demo test account already exists: demo@smartbilling.in');
    return;
  }

  const passwordHash = await bcrypt.hash('Demo@1234', 12);
  await conn.query(
    `INSERT INTO users (id, full_name, email, phone, password_hash, is_email_verified, is_phone_verified)
     VALUES (?, ?, ?, ?, ?, 1, 1)`,
    [DEMO_USER_ID, 'Aarav Mehta (Demo Admin)', 'demo@smartbilling.in', '+919876543210', passwordHash]
  );

  const ownerPerms = JSON.stringify(getDefaultPermissionsForRole('OWNER'));
  const fy = getFinancialYearLabel(new Date(), 4);

  // Sample Business 1: GST-Registered Retail
  await conn.query(
    `INSERT INTO businesses (id, owner_id, name, legal_name, category, email, phone, city, state_name, state_code, pincode)
     VALUES (?, ?, ?, ?, 'RETAIL', ?, ?, 'Mumbai', 'Maharashtra', '27', '400001')`,
    [DEMO_BIZ_1_ID, DEMO_USER_ID, 'Apex Retail Mart', 'Apex Retail Mart Pvt Ltd', 'billing@apexretail.in', '+912240012200']
  );
  await conn.query(
    `INSERT INTO business_members (id, business_id, user_id, role, permissions_json, status, joined_at)
     VALUES ('92000000-0000-0000-0000-000000000001', ?, ?, 'OWNER', ?, 'ACTIVE', NOW(3))`,
    [DEMO_BIZ_1_ID, DEMO_USER_ID, ownerPerms]
  );
  await conn.query(
    `INSERT INTO business_gst_details (id, business_id, is_gst_enabled, gstin, pan, state_code, registration_type)
     VALUES ('93000000-0000-0000-0000-000000000001', ?, 1, '27AAPFU0939F1ZV', 'AAPFU0939F', '27', 'REGULAR')`,
    [DEMO_BIZ_1_ID]
  );
  await conn.query(
    `INSERT INTO business_settings (id, business_id, invoice_prefix, bank_name, upi_id)
     VALUES ('94000000-0000-0000-0000-000000000001', ?, 'APX', 'HDFC Bank', 'apexretail@hdfcbank')`,
    [DEMO_BIZ_1_ID]
  );
  await conn.query(
    `INSERT INTO invoice_sequences (id, business_id, invoice_type, financial_year, prefix, next_number)
     VALUES ('95000000-0000-0000-0000-000000000001', ?, 'GST_TAX_INVOICE', ?, 'APX', 1)`,
    [DEMO_BIZ_1_ID, fy]
  );

  // Sample Business 2: Non-GST Service Provider
  await conn.query(
    `INSERT INTO businesses (id, owner_id, name, legal_name, category, email, phone, city, state_name, state_code, pincode)
     VALUES (?, ?, ?, ?, 'SERVICE_PROVIDER', ?, ?, 'Bengaluru', 'Karnataka', '29', '560001')`,
    [DEMO_BIZ_2_ID, DEMO_USER_ID, 'Horizon IT Services', 'Horizon IT Services LLP', 'accounts@horizonit.in', '+918040023300']
  );
  await conn.query(
    `INSERT INTO business_members (id, business_id, user_id, role, permissions_json, status, joined_at)
     VALUES ('92000000-0000-0000-0000-000000000002', ?, ?, 'OWNER', ?, 'ACTIVE', NOW(3))`,
    [DEMO_BIZ_2_ID, DEMO_USER_ID, ownerPerms]
  );
  await conn.query(
    `INSERT INTO business_gst_details (id, business_id, is_gst_enabled, registration_type)
     VALUES ('93000000-0000-0000-0000-000000000002', ?, 0, 'UNREGISTERED')`,
    [DEMO_BIZ_2_ID]
  );
  await conn.query(
    `INSERT INTO business_settings (id, business_id, invoice_prefix, upi_id)
     VALUES ('94000000-0000-0000-0000-000000000002', ?, 'HRZ', 'horizonit@upi')`,
    [DEMO_BIZ_2_ID]
  );

  console.log('[seed] Created demo user: demo@smartbilling.in / Demo@1234');
}

module.exports = seedDemoAccount;
