const { describe, it, beforeEach } = require('node:test');
const assert = require('node:assert/strict');
const request = require('supertest');
const jwt = require('jsonwebtoken');
const createApp = require('../../src/app');
const db = require('../../src/config/db');
const env = require('../../src/config/env');

function createPhase2MockPool() {
  const state = {
    businesses: [
      { id: 'biz-a', is_active: 1 },
      { id: 'biz-b', is_active: 1 },
    ],
    business_members: [
      { id: 'm1', business_id: 'biz-a', user_id: 'user-a', role: 'OWNER', permissions_json: '[]', status: 'ACTIVE' },
      { id: 'm2', business_id: 'biz-b', user_id: 'user-b', role: 'OWNER', permissions_json: '[]', status: 'ACTIVE' },
    ],
    customers: [],
    customer_addresses: [],
    customer_ledger: [],
    categories: [],
    units: [
      { id: 'unit-pcs', business_id: null, code: 'PCS', name: 'Pieces', is_system: 1, is_active: 1, version: 1, updated_at: new Date() },
    ],
    products: [],
    product_barcodes: [],
    sync_logs: [],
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

    // Customers
    if (norm.startsWith('SELECT id, name FROM customers WHERE business_id = ? AND gstin = ?')) {
      return [state.customers.filter((c) => c.business_id === params[0] && c.gstin === params[1] && c.is_active === 1)];
    }
    if (norm.startsWith('SELECT id, name FROM customers WHERE business_id = ? AND phone = ?')) {
      return [
        state.customers.filter(
          (c) =>
            c.business_id === params[0] &&
            c.phone === params[1] &&
            c.name.toLowerCase() === params[2].toLowerCase() &&
            c.is_active === 1
        ),
      ];
    }
    if (norm.startsWith('INSERT INTO customers')) {
      state.customers.push({
        id: params[0],
        business_id: params[1],
        name: params[2],
        customer_type: params[3],
        company_name: params[4],
        phone: params[5],
        email: params[6],
        gstin: params[7],
        pan: params[8],
        opening_balance_paise: params[9],
        current_balance_paise: params[10],
        credit_limit_paise: params[11],
        notes: params[12],
        is_active: 1,
        version: 1,
        created_at: new Date(),
        updated_at: new Date(),
        deleted_at: null,
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT id, name, is_active FROM customers WHERE id = ? AND business_id = ?')) {
      return [state.customers.filter((c) => c.id === params[0] && c.business_id === params[1])];
    }
    if (norm.startsWith('SELECT * FROM customers WHERE id = ? AND business_id = ?')) {
      return [state.customers.filter((c) => c.id === params[0] && c.business_id === params[1])];
    }
    if (norm.startsWith('SELECT id FROM customers WHERE id = ? AND business_id = ?')) {
      return [state.customers.filter((c) => c.id === params[0] && c.business_id === params[1])];
    }
    if (norm.startsWith('SELECT * FROM customer_addresses WHERE customer_id = ? AND business_id = ?')) {
      return [state.customer_addresses.filter((a) => a.customer_id === params[0] && a.business_id === params[1])];
    }
    if (norm.includes('FROM invoices WHERE business_id = ? AND customer_id = ?')) {
      return [[{ total_invoices: 0, total_billed_paise: 0, total_paid_paise: 0, outstanding_paise: 0 }]];
    }
    if (norm.startsWith('SELECT COUNT(*) AS total FROM customers')) {
      const list = state.customers.filter((c) => c.business_id === params[0] && c.is_active === 1);
      return [[{ total: list.length }]];
    }
    if (norm.includes('FROM customers c LEFT JOIN customer_addresses')) {
      return [state.customers.filter((c) => c.business_id === params[0] && c.is_active === 1)];
    }
    if (norm.startsWith('UPDATE customers SET is_active = 0')) {
      const c = state.customers.find((r) => r.id === params[0] && r.business_id === params[1]);
      if (c) {
        c.is_active = 0;
        c.version += 1;
      }
      return [{ affectedRows: c ? 1 : 0 }];
    }
    if (norm.startsWith('UPDATE customers SET ')) {
      const id = params[params.length - 2];
      const bizId = params[params.length - 1];
      const c = state.customers.find((r) => r.id === id && r.business_id === bizId);
      if (c) {
        c.version += 1;
        c.updated_at = new Date();
      }
      return [{ affectedRows: c ? 1 : 0 }];
    }

    // Categories
    if (norm.startsWith('SELECT id FROM product_categories WHERE business_id = ? AND LOWER(name)')) {
      return [state.categories.filter((c) => c.business_id === params[0] && c.name.toLowerCase() === params[1].toLowerCase())];
    }
    if (norm.startsWith('INSERT INTO product_categories')) {
      state.categories.push({
        id: params[0],
        business_id: params[1],
        name: params[2],
        description: params[3],
        parent_id: params[4],
        is_active: 1,
        version: 1,
        created_at: new Date(),
        updated_at: new Date(),
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT * FROM product_categories WHERE id = ?')) {
      return [state.categories.filter((c) => c.id === params[0])];
    }

    // Products & Barcodes
    if (norm.startsWith('SELECT id, name FROM products WHERE business_id = ? AND sku = ?')) {
      return [state.products.filter((p) => p.business_id === params[0] && p.sku === params[1] && p.is_active === 1)];
    }
    if (norm.startsWith('INSERT INTO products')) {
      state.products.push({
        id: params[0],
        business_id: params[1],
        category_id: params[2],
        unit_id: params[3],
        tax_rate_id: params[4],
        item_type: params[5],
        name: params[6],
        description: params[7],
        sku: params[8],
        hsn_sac: params[9],
        purchase_price_paise: params[10],
        selling_price_paise: params[11],
        mrp_paise: params[12],
        discount_bps: params[13],
        gst_rate_bps: params[14],
        is_tax_inclusive: params[15],
        track_inventory: params[16],
        stock_qty: params[17],
        min_stock_alert: params[18],
        is_active: 1,
        version: 1,
        created_at: new Date(),
        updated_at: new Date(),
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT product_id FROM product_barcodes WHERE business_id = ? AND barcode = ?')) {
      return [state.product_barcodes.filter((b) => b.business_id === params[0] && b.barcode === params[1])];
    }
    if (norm.startsWith('SELECT id, product_id FROM product_barcodes WHERE business_id = ? AND barcode = ?')) {
      return [state.product_barcodes.filter((b) => b.business_id === params[0] && b.barcode === params[1])];
    }
    if (norm.startsWith('INSERT INTO product_barcodes')) {
      state.product_barcodes.push({
        id: params[0],
        business_id: params[1],
        product_id: params[2],
        barcode: params[3],
        barcode_format: params[4],
        is_primary: params[5],
        created_at: new Date(),
        updated_at: new Date(),
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.includes('FROM products p LEFT JOIN product_categories') && norm.includes('WHERE p.id = ? AND p.business_id = ?')) {
      return [state.products.filter((p) => p.id === params[0] && p.business_id === params[1])];
    }
    if (norm.startsWith('SELECT * FROM product_barcodes WHERE business_id = ? AND product_id = ?')) {
      return [state.product_barcodes.filter((b) => b.business_id === params[0] && b.product_id === params[1])];
    }
    if (norm.startsWith('SELECT * FROM product_barcodes WHERE id = ?')) {
      return [state.product_barcodes.filter((b) => b.id === params[0])];
    }
    if (norm.includes('FROM product_barcodes pb INNER JOIN products p')) {
      const b = state.product_barcodes.find((r) => r.business_id === params[0] && r.barcode === params[1]);
      if (!b) return [[]];
      const p = state.products.find((r) => r.id === b.product_id && r.is_active === 1);
      return [p ? [{ product_id: p.id }] : []];
    }
    if (norm.startsWith('SELECT id FROM products WHERE id = ? AND business_id = ?')) {
      return [state.products.filter((p) => p.id === params[0] && p.business_id === params[1])];
    }
    if (norm.startsWith('SELECT * FROM products WHERE id = ? AND business_id = ?')) {
      return [state.products.filter((p) => p.id === params[0] && p.business_id === params[1])];
    }
    if (norm.startsWith('UPDATE products SET version = version + 1')) {
      const p = state.products.find((r) => r.id === params[0] && r.business_id === params[1]);
      if (p) p.version += 1;
      return [{ affectedRows: p ? 1 : 0 }];
    }
    if (norm.startsWith('UPDATE products SET ')) {
      const id = params[params.length - 2];
      const bizId = params[params.length - 1];
      const p = state.products.find((r) => r.id === id && r.business_id === bizId);
      if (p) {
        p.version += 1;
        p.updated_at = new Date();
      }
      return [{ affectedRows: p ? 1 : 0 }];
    }

    // Sync logs
    if (norm.startsWith('SELECT status FROM sync_logs WHERE business_id = ? AND operation_id = ?')) {
      return [state.sync_logs.filter((s) => s.business_id === params[0] && s.operation_id === params[1])];
    }
    if (norm.startsWith('INSERT IGNORE INTO sync_logs')) {
      const exists = state.sync_logs.some((s) => s.business_id === params[1] && s.operation_id === params[4]);
      if (!exists) {
        state.sync_logs.push({
          id: params[0],
          business_id: params[1],
          device_id: params[2],
          user_id: params[3],
          operation_id: params[4],
          entity_type: params[5],
          entity_id: params[6],
          action: params[7],
          status: params[8],
          conflict_payload_json: params[9],
          error_message: params[10],
          created_at: new Date(),
        });
      }
      return [{ affectedRows: exists ? 0 : 1 }];
    }

    throw new Error(`Unhandled mock SQL: ${norm}`);
  }

  return {
    execute,
    query: execute,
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

function makeToken(userId) {
  return jwt.sign({ sub: userId, sid: 'sess-1', type: 'access' }, env.jwt.accessSecret, { expiresIn: '15m' });
}

describe('Phase 2 API integration (Customers, Products, Barcodes, Sync)', () => {
  let app;
  let tokenA;
  let tokenB;

  beforeEach(() => {
    db.setPool(createPhase2MockPool());
    app = createApp();
    tokenA = makeToken('user-a');
    tokenB = makeToken('user-b');
  });

  it('creates customers with GSTIN validation, duplicate detection, and soft deactivation', async () => {
    const createRes = await request(app)
      .post('/api/v1/customers')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        name: 'Kiran Enterprises',
        customerType: 'BUSINESS',
        phone: '+919876543210',
        gstin: '27AAPFU0939F1ZV',
      });
    assert.equal(createRes.status, 201);
    const custId = createRes.body.data.id;

    // Duplicate GSTIN prevented within same business
    const dupRes = await request(app)
      .post('/api/v1/customers')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        name: 'Kiran Duplicate',
        gstin: '27AAPFU0939F1ZV',
      });
    assert.equal(dupRes.status, 409);
    assert.equal(dupRes.body.error.code, 'DUPLICATE_CUSTOMER');

    // Soft-deactivate preserves record
    const delRes = await request(app)
      .delete(`/api/v1/customers/${custId}`)
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a');
    assert.equal(delRes.status, 200);
    assert.equal(delRes.body.data.deactivated, true);
  });

  it('creates products, prevents duplicate barcodes, and isolates barcode lookup across businesses', async () => {
    const prodRes = await request(app)
      .post('/api/v1/products')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        name: 'Wireless Mouse',
        sku: 'WM-100',
        barcode: '8901234567890',
        barcodeType: 'EAN13',
        sellingPricePaise: 79900,
        gstRateBps: 1800,
      });
    assert.equal(prodRes.status, 201);
    const prodId = prodRes.body.data.id;

    // Lookup by barcode succeeds for biz-a
    const lookupA = await request(app)
      .get('/api/v1/products/barcode/8901234567890')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a');
    assert.equal(lookupA.status, 200);
    assert.equal(lookupA.body.data.name, 'Wireless Mouse');

    // Same barcode lookup returns 404 for biz-b (strict isolation!)
    const lookupB = await request(app)
      .get('/api/v1/products/barcode/8901234567890')
      .set('Authorization', `Bearer ${tokenB}`)
      .set('X-Business-Id', 'biz-b');
    assert.equal(lookupB.status, 404);

    // Duplicate barcode in biz-a rejected with 409
    const dupProd = await request(app)
      .post('/api/v1/products')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        name: 'Another Mouse',
        barcode: '8901234567890',
        sellingPricePaise: 50000,
      });
    assert.equal(dupProd.status, 409);
    assert.equal(dupProd.body.error.code, 'DUPLICATE_BARCODE');

    // Adding secondary barcode to same product works
    const addBar = await request(app)
      .post(`/api/v1/products/${prodId}/barcodes`)
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ barcode: 'WM-ALT-01', barcodeType: 'CODE128' });
    assert.equal(addBar.status, 201);
  });

  it('handles idempotent sync push and detects optimistic version conflicts', async () => {
    const opId = '11111111-1111-4111-8111-111111111111';
    const prodId = '22222222-2222-4222-8222-222222222222';

    const push1 = await request(app)
      .post('/api/v1/sync/push')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        operations: [
          {
            operationId: opId,
            entityType: 'product',
            action: 'CREATE',
            entityId: prodId,
            payload: { name: 'Offline Item', sellingPricePaise: 10000, gstRateBps: 500 },
          },
        ],
      });
    assert.equal(push1.status, 200);
    assert.equal(push1.body.data.results[0].status, 'APPLIED');

    // Replaying exact same operationId must be ignored idempotently
    const pushReplay = await request(app)
      .post('/api/v1/sync/push')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        operations: [
          {
            operationId: opId,
            entityType: 'product',
            action: 'CREATE',
            entityId: prodId,
            payload: { name: 'Offline Item', sellingPricePaise: 10000, gstRateBps: 500 },
          },
        ],
      });
    assert.equal(pushReplay.status, 200);
    assert.equal(pushReplay.body.data.results[0].status, 'DUPLICATE_IGNORED');

    // Bump server version via PUT, then push stale baseVersion=1 -> CONFLICT
    await request(app)
      .put(`/api/v1/products/${prodId}`)
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ name: 'Server Updated' });

    const conflictPush = await request(app)
      .post('/api/v1/sync/push')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        operations: [
          {
            operationId: '33333333-3333-4333-8333-333333333333',
            entityType: 'product',
            action: 'UPDATE',
            entityId: prodId,
            baseVersion: 1,
            payload: { name: 'Stale Offline Edit' },
          },
        ],
      });
    assert.equal(conflictPush.status, 200);
    assert.equal(conflictPush.body.data.results[0].status, 'CONFLICT');
  });
});
