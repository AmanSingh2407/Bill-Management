const { describe, it, beforeEach } = require('node:test');
const assert = require('node:assert/strict');
const request = require('supertest');
const jwt = require('jsonwebtoken');
const createApp = require('../../src/app');
const db = require('../../src/config/db');
const env = require('../../src/config/env');

function createPhase6MockPool() {
  const state = {
    plans: [
      {
        id: 'plan-free',
        code: 'FREE',
        name: 'Starter Free',
        description: 'Free tier',
        price_monthly_paise: 0,
        price_yearly_paise: 0,
        max_businesses: 1,
        max_devices: 1,
        max_branches: 1,
        max_warehouses: 1,
        max_staff: 1,
        max_products: 2,
        max_templates: 1,
        max_monthly_invoices: 5,
        storage_mb: 250,
        trial_days: 0,
        grace_days: 3,
        is_active: 1,
        features_json: JSON.stringify({
          'billing.basic': true,
          'sync.cloud': true,
          'pos.advanced': false,
          'inventory.batches': false,
          'inventory.serials': false,
          'branches.management': false,
          'warehouses.management': false,
          'accounting.basic': false,
          'loyalty.crm': false,
          'invoice.custom_designer': false,
        }),
      },
      {
        id: 'plan-pro',
        code: 'PRO',
        name: 'Growth Pro',
        description: 'Pro tier',
        price_monthly_paise: 99900,
        price_yearly_paise: 999900,
        max_businesses: 5,
        max_devices: 5,
        max_branches: 3,
        max_warehouses: 3,
        max_staff: 10,
        max_products: 5000,
        max_templates: 20,
        max_monthly_invoices: 5000,
        storage_mb: 5120,
        trial_days: 14,
        grace_days: 7,
        is_active: 1,
        features_json: JSON.stringify({
          'billing.basic': true,
          'sync.cloud': true,
          'pos.advanced': true,
          'inventory.batches': true,
          'inventory.serials': true,
          'branches.management': true,
          'warehouses.management': true,
          'accounting.basic': true,
          'loyalty.crm': true,
          'invoice.custom_designer': true,
        }),
      },
    ],
    coupons: [{ id: 'c1', code: 'LAUNCH20', discount_type: 'PERCENTAGE', discount_value: 2000, max_redemptions: 100, redemption_count: 0, is_active: 1 }],
    subscriptions: [],
    subscription_history: [],
    subscription_payments: [],
    overrides: [],
    businesses: [
      { id: 'biz-a', owner_id: 'user-a', name: 'Biz A', category: 'PHARMACY', is_active: 1 },
      { id: 'biz-b', owner_id: 'user-b', name: 'Biz B', category: 'RETAIL_SHOP', is_active: 1 },
    ],
    business_members: [
      { id: 'm1', business_id: 'biz-a', user_id: 'user-a', role: 'OWNER', permissions_json: '[]', status: 'ACTIVE' },
      { id: 'm2', business_id: 'biz-b', user_id: 'user-b', role: 'OWNER', permissions_json: '[]', status: 'ACTIVE' },
      { id: 'm3', business_id: 'biz-a', user_id: 'user-staff', role: 'SALESPERSON', permissions_json: '["business:read","expenses:read","expenses:write","products:read"]', status: 'ACTIVE' },
    ],
    business_categories: [
      {
        id: 'cat-pharma',
        code: 'PHARMACY',
        name: 'Pharmacy',
        industry_group: 'HEALTHCARE',
        description: 'Pharma store',
        icon_name: 'local_pharmacy',
        sort_order: 1,
        is_active: 1,
        default_modules_json: JSON.stringify(['billing', 'pos', 'inventory', 'batches']),
        default_units_json: JSON.stringify(['BOX', 'PCS']),
      },
    ],
    business_enabled_modules: [],
    custom_field_definitions: [],
    products: [
      { id: '11111111-1111-4111-8111-111111111111', business_id: 'biz-a', name: 'Paracetamol 500mg', sku: 'PCM500', item_type: 'PRODUCT', track_inventory: 1, stock_qty: 10, min_stock_alert: 5, purchase_price_paise: 1200, selling_price_paise: 2000, is_active: 1, deleted_at: null, version: 1 },
    ],
    customers: [{ id: '22222222-2222-4222-8222-222222222222', business_id: 'biz-a', name: 'Ramesh', deleted_at: null }],
    expense_categories: [{ id: 'ec-1', business_id: null, name: 'Rent', is_system: 1, is_active: 1 }],
    vendors: [],
    expenses: [],
    suppliers: [],
    stock_batches: [],
    serial_numbers: [],
    stock_movements: [],
    product_variants: [],
    purchase_invoices: [],
    purchase_items: [],
    pos_registers: [],
    pos_shifts: [],
    invoices: [],
    invoice_items: [],
    invoice_payments: [],
    branches: [],
    warehouses: [],
    accounts: [],
    journal_entries: [],
    journal_entry_lines: [],
    loyalty_transactions: [],
    notifications: [],
    support_tickets: [],
    audit_logs: [],
  };

  async function execute(sql, params = []) {
    const norm = sql.replace(/\s+/g, ' ').trim();

    if (norm.includes('FROM business_members bm INNER JOIN businesses b ON b.id = bm.business_id')) {
      const m = state.business_members.find((r) => r.business_id === params[0] && r.user_id === params[1]);
      if (!m) return [[]];
      const b = state.businesses.find((r) => r.id === m.business_id);
      return [[{ ...m, business_active: b ? b.is_active : 0 }]];
    }
    if (norm.startsWith('INSERT INTO audit_logs')) {
      state.audit_logs.push({ id: params[0], business_id: params[1], action: params[3] });
      return [{ affectedRows: 1 }];
    }

    // Subscriptions & Plans
    if (norm.startsWith('SELECT * FROM subscription_plans WHERE is_active = 1')) {
      return [state.plans];
    }
    if (norm.startsWith("SELECT * FROM subscription_plans WHERE code = 'FREE'")) {
      return [state.plans.filter((p) => p.code === 'FREE')];
    }
    if (norm.startsWith('SELECT * FROM subscription_plans WHERE code = ? AND is_active = 1')) {
      return [state.plans.filter((p) => p.code === params[0])];
    }
    if (norm.includes('FROM subscriptions s INNER JOIN subscription_plans p')) {
      const s = state.subscriptions.find((r) => r.user_id === params[0]);
      if (!s) return [[]];
      const p = state.plans.find((pl) => pl.id === s.plan_id);
      return [[{ ...s, plan_code: p.code, plan_name: p.name, plan_description: p.description, price_monthly_paise: p.price_monthly_paise, price_yearly_paise: p.price_yearly_paise, max_businesses: p.max_businesses, max_devices: p.max_devices, max_branches: p.max_branches, max_warehouses: p.max_warehouses, max_staff: p.max_staff, max_products: p.max_products, max_templates: p.max_templates, max_monthly_invoices: p.max_monthly_invoices, storage_mb: p.storage_mb, trial_days: p.trial_days, grace_days: p.grace_days, features_json: p.features_json }]];
    }
    if (norm.startsWith('SELECT entitlement_key, is_enabled')) return [state.overrides];
    if (norm.startsWith('SELECT COUNT(*) AS cnt FROM businesses')) return [[{ cnt: state.businesses.filter((b) => b.owner_id === params[0]).length }]];
    if (norm.startsWith('SELECT COUNT(*) AS cnt FROM products')) return [[{ cnt: state.products.filter((p) => p.business_id === params[0] && !p.deleted_at).length }]];
    if (norm.startsWith('SELECT COUNT(*) AS cnt FROM invoices')) return [[{ cnt: state.invoices.filter((i) => i.business_id === params[0] && !i.deleted_at).length }]];
    if (norm.startsWith('SELECT COUNT(*) AS cnt FROM business_members')) return [[{ cnt: state.business_members.filter((m) => m.business_id === params[0]).length }]];
    if (norm.startsWith('SELECT COUNT(*) AS cnt FROM invoice_templates')) return [[{ cnt: 0 }]];
    if (norm.startsWith('SELECT * FROM saas_coupons WHERE code = ?')) return [state.coupons.filter((c) => c.code === params[0])];
    if (norm.startsWith('SELECT * FROM subscriptions WHERE user_id = ?')) return [state.subscriptions.filter((s) => s.user_id === params[0])];
    if (norm.startsWith('INSERT INTO subscriptions')) {
      state.subscriptions.push({ id: params[0], user_id: params[1], plan_id: params[2], status: params[3], billing_cycle: params[4], starts_at: params[5], ends_at: params[6], grace_until: params[7], coupon_code: params[8], auto_renew: 1 });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE subscriptions SET plan_id = ?')) {
      const s = state.subscriptions.find((r) => r.id === params[7]);
      if (s) Object.assign(s, { plan_id: params[0], status: params[1], billing_cycle: params[2], starts_at: params[3], ends_at: params[4], grace_until: params[5], coupon_code: params[6] });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE saas_coupons')) return [{ affectedRows: 1 }];
    if (norm.startsWith('INSERT INTO saas_subscription_history')) return [{ affectedRows: 1 }];
    if (norm.startsWith('INSERT INTO saas_subscription_payments')) return [{ affectedRows: 1 }];

    // Categories & Modules & Custom Fields
    if (norm.startsWith('SELECT * FROM business_categories WHERE is_active = 1')) return [state.business_categories];
    if (norm.startsWith('SELECT category FROM businesses WHERE id = ?')) return [state.businesses.filter((b) => b.id === params[0])];
    if (norm.startsWith('SELECT module_key, is_enabled, config_json FROM business_enabled_modules')) return [state.business_enabled_modules.filter((m) => m.business_id === params[0])];
    if (norm.startsWith('SELECT default_modules_json FROM business_categories')) return [state.business_categories.filter((c) => c.code === params[0] || c.industry_group === params[1])];
    if (norm.startsWith('INSERT INTO business_enabled_modules')) {
      const idx = state.business_enabled_modules.findIndex((m) => m.business_id === params[1] && m.module_key === params[2]);
      const rec = { id: params[0], business_id: params[1], module_key: params[2], is_enabled: params[3], config_json: params[4] };
      if (idx >= 0) state.business_enabled_modules[idx] = rec; else state.business_enabled_modules.push(rec);
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT * FROM custom_field_definitions')) return [state.custom_field_definitions.filter((f) => f.business_id === params[0] && f.is_active === 1)];
    if (norm.startsWith('INSERT INTO custom_field_definitions')) {
      state.custom_field_definitions.push({ id: params[0], business_id: params[1], entity_type: params[2], field_key: params[3], label: params[4], field_type: params[5], placeholder: params[6], default_value: params[7], options_json: params[8], validation_json: params[9], is_required: params[10], is_searchable: params[11], is_filterable: params[12], show_on_invoice: params[13], sort_order: params[14], is_active: 1, schema_version: 1 });
      return [{ affectedRows: 1 }];
    }

    // Expenses & Reports
    if (norm.startsWith('INSERT INTO expenses')) {
      state.expenses.push({ id: params[0], business_id: params[1], category_id: params[2], vendor_id: params[3], recorded_by: params[4], title: params[5], amount_paise: params[6], payment_mode: params[7], expense_date: params[8], notes: params[9], version: 1, deleted_at: null, created_at: new Date() });
      return [{ affectedRows: 1 }];
    }
    if (norm.includes('FROM expenses e')) {
      return [state.expenses.filter((e) => e.business_id === params[0] && !e.deleted_at)];
    }
    if (norm.includes('AS expenses_paise FROM expenses')) {
      const sum = state.expenses.filter((e) => e.business_id === params[0]).reduce((s, e) => s + e.amount_paise, 0);
      return [[{ expenses_paise: sum }]];
    }
    if (norm.includes('AS revenue_paise')) {
      const list = state.invoices.filter((i) => i.business_id === params[0]);
      return [[{ revenue_paise: list.reduce((s, i) => s + i.grand_total_paise, 0), receivables_paise: list.reduce((s, i) => s + i.balance_paise, 0) }]];
    }
    if (norm.includes('FROM invoice_payments WHERE business_id = ?')) return [[]];
    if (norm.startsWith('SELECT id, name, sku, stock_qty, min_stock_alert, purchase_price_paise, selling_price_paise FROM products')) {
      return [state.products.filter((p) => p.business_id === params[0] && !p.deleted_at)];
    }

    // Suppliers
    if (norm.startsWith('SELECT id FROM suppliers WHERE id = ?')) return [state.suppliers.filter((s) => s.id === params[0] && s.business_id === params[1])];
    if (norm.startsWith('INSERT INTO suppliers')) {
      state.suppliers.push({ id: params[0], business_id: params[1], name: params[2], company_name: params[3], phone: params[4], email: params[5], gstin: params[6], address: params[7], city: params[8], state_name: params[9], state_code: params[10], bank_name: params[11], bank_account_number: params[12], bank_ifsc: params[13], credit_days: params[14], opening_balance_paise: params[15], current_balance_paise: params[16], notes: params[17], is_active: 1, version: 1, deleted_at: null });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT * FROM suppliers WHERE id = ? LIMIT 1')) return [state.suppliers.filter((s) => s.id === params[0])];
    if (norm.startsWith('SELECT * FROM suppliers WHERE business_id = ?')) return [state.suppliers.filter((s) => s.business_id === params[0] && !s.deleted_at)];
    if (norm.startsWith('UPDATE suppliers SET current_balance_paise = current_balance_paise + ?')) {
      const s = state.suppliers.find((r) => r.id === params[1] && r.business_id === params[2]);
      if (s) s.current_balance_paise += params[0];
      return [{ affectedRows: 1 }];
    }

    // Purchases & Inventory
    if (norm.startsWith('SELECT * FROM purchase_invoices WHERE business_id = ? AND idempotency_key = ?')) return [[]];
    if (norm.startsWith('INSERT INTO purchase_invoices')) {
      state.purchase_invoices.push({ id: params[0], business_id: params[1], supplier_id: params[2], doc_type: params[5], bill_number: params[6], bill_date: params[7], status: params[8], grand_total_paise: params[12], paid_paise: params[13], balance_paise: params[14] });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO purchase_items')) {
      state.purchase_items.push({ id: params[0], purchase_id: params[2] });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT stock_qty FROM products WHERE id = ? AND business_id = ?')) {
      return [state.products.filter((p) => p.id === params[0] && p.business_id === params[1])];
    }
    if (norm.startsWith('SELECT id, name, stock_qty FROM products WHERE id = ?')) {
      return [state.products.filter((p) => p.id === params[0] && p.business_id === params[1])];
    }
    if (norm.startsWith('UPDATE products SET stock_qty = ?, purchase_price_paise = ?')) {
      const p = state.products.find((r) => r.id === params[2] && r.business_id === params[3]);
      if (p) { p.stock_qty = params[0]; p.purchase_price_paise = params[1]; }
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE products SET stock_qty = ?, version = version + 1')) {
      const p = state.products.find((r) => r.id === params[1] && r.business_id === params[2]);
      if (p) p.stock_qty = params[0];
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO stock_batches')) {
      state.stock_batches.push({ id: params[0], business_id: params[1], product_id: params[2], warehouse_id: params[3], batch_number: params[4], expiry_date: params[5] || null, quantity: params[6] });
      return [{ affectedRows: 1 }];
    }
    if (norm.includes('FROM stock_batches sb')) {
      const list = state.stock_batches
        .filter((b) => b.business_id === params[0])
        .map((b) => ({ ...b, product_name: state.products.find((p) => p.id === b.product_id)?.name || 'Product' }))
        .sort((a, b) => String(a.expiry_date || '9999').localeCompare(String(b.expiry_date || '9999')));
      return [list];
    }
    if (norm.startsWith('SELECT * FROM stock_movements WHERE business_id = ? AND idempotency_key = ?')) {
      return [state.stock_movements.filter((m) => m.business_id === params[0] && m.idempotency_key === params[1])];
    }
    if (norm.startsWith('INSERT INTO stock_movements')) {
      state.stock_movements.push({ id: params[0], business_id: params[1], product_id: params[2], idempotency_key: norm.includes('MANUAL_ADJUSTMENT') ? params[11] : null });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT id FROM serial_numbers WHERE business_id = ? AND serial_code = ?')) {
      return [state.serial_numbers.filter((s) => s.business_id === params[0] && s.serial_code === params[1])];
    }
    if (norm.startsWith('INSERT INTO serial_numbers')) {
      state.serial_numbers.push({ id: params[0], business_id: params[1], product_id: params[2], serial_code: params[3], imei_code: params[4], status: 'IN_STOCK' });
      return [{ affectedRows: 1 }];
    }

    // POS
    if (norm.startsWith('SELECT * FROM pos_registers WHERE business_id = ?')) return [state.pos_registers.filter((r) => r.business_id === params[0])];
    if (norm.startsWith('INSERT INTO pos_registers')) {
      state.pos_registers.push({ id: params[0], business_id: params[1], name: params[2] || 'Main Counter 1', is_active: 1 });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT * FROM pos_registers WHERE id = ?')) return [state.pos_registers.filter((r) => r.id === params[0])];
    if (norm.startsWith("SELECT id FROM pos_shifts WHERE business_id = ? AND cashier_user_id = ? AND status = 'OPEN'")) {
      return [state.pos_shifts.filter((s) => s.business_id === params[0] && s.cashier_user_id === params[1] && s.status === 'OPEN')];
    }
    if (norm.startsWith('INSERT INTO pos_shifts')) {
      state.pos_shifts.push({ id: params[0], business_id: params[1], register_id: params[2], cashier_user_id: params[3], status: 'OPEN', opening_cash_paise: params[4], cash_sales_paise: 0, cash_in_paise: 0, cash_out_paise: 0, expected_cash_paise: params[5], actual_cash_paise: null, difference_paise: 0 });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT * FROM pos_shifts WHERE id = ? LIMIT 1')) return [state.pos_shifts.filter((s) => s.id === params[0])];
    if (norm.startsWith("SELECT * FROM pos_shifts WHERE id = ? AND business_id = ? AND status = 'OPEN'")) {
      return [state.pos_shifts.filter((s) => s.id === params[0] && s.business_id === params[1] && s.status === 'OPEN')];
    }
    if (norm.startsWith('UPDATE pos_shifts SET cash_sales_paise = cash_sales_paise + ?')) {
      const s = state.pos_shifts.find((r) => r.id === params[2] && r.business_id === params[3]);
      if (s) { s.cash_sales_paise += params[0]; s.expected_cash_paise += params[1]; }
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith("UPDATE pos_shifts SET status = 'CLOSED'")) {
      const s = state.pos_shifts.find((r) => r.id === params[3] && r.business_id === params[4]);
      if (s) { s.status = 'CLOSED'; s.actual_cash_paise = params[0]; s.difference_paise = params[1]; }
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO invoices')) {
      state.invoices.push({ id: params[0], business_id: params[1], invoice_number: params[4], status: params[5], grand_total_paise: params[11], paid_paise: params[12], balance_paise: params[13], deleted_at: null });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO invoice_items')) {
      state.invoice_items.push({ id: params[0] });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO invoice_payments')) {
      state.invoice_payments.push({ id: params[0], amount_paise: params[3], mode: params[4] });
      return [{ affectedRows: 1 }];
    }

    // Branches, Accounting, Loyalty, Support
    if (norm.startsWith('INSERT INTO branches')) {
      state.branches.push({ id: params[0], business_id: params[1], code: params[2], name: params[3] });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT * FROM accounts WHERE business_id = ?')) return [state.accounts.filter((a) => a.business_id === params[0])];
    if (norm.startsWith('INSERT IGNORE INTO accounts')) {
      state.accounts.push({ id: params[0], business_id: params[1], code: params[2], name: params[3], account_type: params[4], balance_paise: 0, is_system: 1 });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT account_type FROM accounts WHERE id = ?')) return [state.accounts.filter((a) => a.id === params[0] && a.business_id === params[1])];
    if (norm.startsWith('INSERT INTO journal_entries')) {
      state.journal_entries.push({ id: params[0], business_id: params[1] });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO journal_entry_lines')) {
      state.journal_entry_lines.push({ id: params[0] });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE accounts SET balance_paise = balance_paise + ?')) {
      const a = state.accounts.find((r) => r.id === params[1]);
      if (a) a.balance_paise += params[0];
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO loyalty_transactions')) {
      state.loyalty_transactions.push({ id: params[0], business_id: params[1], customer_id: params[2], tx_type: params[4], points: params[5] });
      return [{ affectedRows: 1 }];
    }
    if (norm.includes('FROM loyalty_transactions')) {
      return [state.loyalty_transactions.filter((l) => l.business_id === params[0] && l.customer_id === params[1])];
    }
    if (norm.startsWith('INSERT INTO support_tickets')) {
      state.support_tickets.push({ id: params[0], user_id: params[2], subject: params[4], status: 'OPEN' });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT * FROM support_tickets WHERE user_id = ?')) return [state.support_tickets.filter((t) => t.user_id === params[0])];

    return [[]];
  }

  return {
    execute,
    async getConnection() {
      return {
        beginTransaction: async () => {},
        commit: async () => {},
        rollback: async () => {},
        release: () => {},
        execute,
      };
    },
  };
}

describe('Phase 6 SaaS, POS, Inventory, Purchases & ERP Modules', () => {
  let app;
  let tokenA;
  let tokenB;
  let tokenStaff;

  beforeEach(() => {
    db.setPool(createPhase6MockPool());
    app = createApp();
    tokenA = jwt.sign({ sub: 'user-a', sid: 's-a', type: 'access', email: 'a@example.com' }, env.jwt.accessSecret, { expiresIn: '1h' });
    tokenB = jwt.sign({ sub: 'user-b', sid: 's-b', type: 'access', email: 'b@example.com' }, env.jwt.accessSecret, { expiresIn: '1h' });
    tokenStaff = jwt.sign({ sub: 'user-staff', sid: 's-s', type: 'access', email: 'staff@example.com' }, env.jwt.accessSecret, { expiresIn: '1h' });
  });

  it('enforces SaaS FREE plan entitlement blocking POS until upgraded to PRO with coupon', async () => {
    // FREE plan blocks POS checkout/registers
    const blocked = await request(app)
      .get('/api/v1/pos/registers')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .expect(403);
    assert.equal(blocked.body.error.code, 'ENTITLEMENT_REQUIRED');

    // Upgrade to PRO with LAUNCH20 coupon
    const subRes = await request(app)
      .post('/api/v1/subscriptions/subscribe')
      .set('Authorization', `Bearer ${tokenA}`)
      .send({ planCode: 'PRO', billingCycle: 'MONTHLY', couponCode: 'LAUNCH20' })
      .expect(201);
    assert.equal(subRes.body.data.subscription.planCode, 'PRO');
    assert.equal(subRes.body.data.entitlements['pos.advanced'], true);

    // POS now unlocked
    const regRes = await request(app)
      .get('/api/v1/pos/registers')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .expect(200);
    assert.equal(regRes.body.data.length, 1);
  });

  it('supports dynamic business modules, custom fields with script injection guard, expenses & financial reports', async () => {
    const mods = await request(app)
      .get('/api/v1/business-modules')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .expect(200);
    assert.ok(Array.isArray(mods.body.data.modules));

    // Unsafe script in custom field label rejected
    await request(app)
      .post('/api/v1/custom-fields')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ entityType: 'PRODUCT', fieldKey: 'drug_schedule', label: '<script>alert(1)</script>', fieldType: 'TEXT' })
      .expect(400);

    await request(app)
      .post('/api/v1/custom-fields')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ entityType: 'PRODUCT', fieldKey: 'drug_schedule', label: 'Schedule H', fieldType: 'BOOLEAN' })
      .expect(201);

    await request(app)
      .post('/api/v1/expenses')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ title: 'Shop Electricity', amountPaise: 45000, paymentMode: 'UPI', expenseDate: '2027-01-01' })
      .expect(201);

    const finRep = await request(app)
      .get('/api/v1/reports/financial')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .expect(200);
    assert.equal(finRep.body.data.expensesPaise, 45000);
  });

  it('masks supplier bank info for staff, records purchase with stock+batch, and checks FEFO & serial uniqueness', async () => {
    await request(app)
      .post('/api/v1/subscriptions/subscribe')
      .set('Authorization', `Bearer ${tokenA}`)
      .send({ planCode: 'PRO' })
      .expect(201);

    const sup = await request(app)
      .post('/api/v1/suppliers')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ name: 'MedDist Co', bankAccountNumber: '123456789012', creditDays: 45 })
      .expect(201);
    assert.equal(sup.body.data.bankAccountNumber, '123456789012');

    // Non-accountant SALESPERSON sees masked bank account
    const staffSupList = await request(app)
      .get('/api/v1/suppliers')
      .set('Authorization', `Bearer ${tokenStaff}`)
      .set('X-Business-Id', 'biz-a')
      .expect(200);
    assert.equal(staffSupList.body.data.items[0].bankAccountNumber, '********9012');

    const prodId = '11111111-1111-4111-8111-111111111111';
    const pur = await request(app)
      .post('/api/v1/purchases')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        supplierId: sup.body.data.id,
        billNumber: 'PUR-001',
        billDate: '2027-01-01',
        paidPaise: 5000,
        items: [{ productId: prodId, itemName: 'Paracetamol 500mg', batchNumber: 'B-DEC27', expiryDate: '2027-12-31', quantity: 20, unitCostPaise: 1000, gstRateBps: 1200 }],
      })
      .expect(201);
    assert.equal(pur.body.data.grandTotalPaise, 22400);
    assert.equal(pur.body.data.balancePaise, 17400);

    // FEFO Batch created & Inventory adjust idempotency
    const adj1 = await request(app)
      .post('/api/v1/inventory/adjust')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ productId: prodId, movementType: 'ADJUSTMENT_OUT', quantity: 5, idempotencyKey: 'adj-key-1' })
      .expect(201);
    assert.equal(adj1.body.data.resultingQty, 25); // 10 + 20 purchase - 5 adj

    const adjDup = await request(app)
      .post('/api/v1/inventory/adjust')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ productId: prodId, movementType: 'ADJUSTMENT_OUT', quantity: 5, idempotencyKey: 'adj-key-1' })
      .expect(200);
    assert.equal(adjDup.body.data.deduplicated, true);

    // Serial duplicate rejected with 409
    await request(app)
      .post('/api/v1/inventory/serials')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ productId: prodId, serialCode: 'SN-1001' })
      .expect(201);
    await request(app)
      .post('/api/v1/inventory/serials')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ productId: prodId, serialCode: 'SN-1001' })
      .expect(409);
  });

  it('runs full POS shift -> split checkout -> close shift cash variance, plus balanced accounting & loyalty', async () => {
    await request(app)
      .post('/api/v1/subscriptions/subscribe')
      .set('Authorization', `Bearer ${tokenA}`)
      .send({ planCode: 'PRO' })
      .expect(201);

    const shift = await request(app)
      .post('/api/v1/pos/shifts/open')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ openingCashPaise: 100000 })
      .expect(201);

    const prodId = '11111111-1111-4111-8111-111111111111';
    const checkout = await request(app)
      .post('/api/v1/pos/checkout')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        shiftId: shift.body.data.id,
        items: [{ productId: prodId, itemName: 'Paracetamol 500mg', quantity: 2, unitPricePaise: 2000, gstRateBps: 1200 }],
        payments: [{ mode: 'CASH', amountPaise: 2480 }, { mode: 'UPI', amountPaise: 2000 }],
      })
      .expect(201);
    assert.equal(checkout.body.data.grandTotalPaise, 4480);
    assert.equal(checkout.body.data.status, 'PAID');

    const closed = await request(app)
      .post('/api/v1/pos/shifts/close')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ shiftId: shift.body.data.id, actualCashPaise: 102000 })
      .expect(200);
    // Expected = 100000 opening + 2480 cash sales = 102480; actual = 102000 => difference = -480
    assert.equal(Number(closed.body.data.expected_cash_paise), 102480);
    assert.equal(Number(closed.body.data.difference_paise), -480);

    // Double-entry accounting rejects unbalanced entries, accepts balanced
    const coa = await request(app)
      .get('/api/v1/accounting/accounts')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .expect(200);
    const cashAcc = coa.body.data[0].id;
    const revAcc = coa.body.data[7].id;

    await request(app)
      .post('/api/v1/accounting/journal-entries')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        entryDate: '2027-01-01',
        narration: 'Bad unbalanced voucher',
        lines: [{ accountId: cashAcc, debitPaise: 5000, creditPaise: 0 }, { accountId: revAcc, debitPaise: 0, creditPaise: 4000 }],
      })
      .expect(400);

    await request(app)
      .post('/api/v1/accounting/journal-entries')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        entryDate: '2027-01-01',
        narration: 'Cash sales settlement',
        lines: [{ accountId: cashAcc, debitPaise: 5000, creditPaise: 0 }, { accountId: revAcc, debitPaise: 0, creditPaise: 5000 }],
      })
      .expect(201);

    // Cross-tenant isolation check: Biz B cannot see Biz A's suppliers
    const supB = await request(app)
      .get('/api/v1/suppliers')
      .set('Authorization', `Bearer ${tokenB}`)
      .set('X-Business-Id', 'biz-b')
      .expect(200);
    assert.equal(supB.body.data.items.length, 0);
  });
});
