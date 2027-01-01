const { describe, it, beforeEach } = require('node:test');
const assert = require('node:assert/strict');
const request = require('supertest');
const jwt = require('jsonwebtoken');
const createApp = require('../../src/app');
const db = require('../../src/config/db');
const env = require('../../src/config/env');

function createPhase3MockPool() {
  const state = {
    businesses: [
      { id: 'biz-a', is_active: 1 },
      { id: 'biz-b', is_active: 1 },
    ],
    business_members: [
      { id: 'm1', business_id: 'biz-a', user_id: 'user-a', role: 'OWNER', permissions_json: '[]', status: 'ACTIVE' },
      { id: 'm2', business_id: 'biz-a', user_id: 'user-sales', role: 'SALESPERSON', permissions_json: '[]', status: 'ACTIVE' },
      { id: 'm3', business_id: 'biz-b', user_id: 'user-b', role: 'OWNER', permissions_json: '[]', status: 'ACTIVE' },
    ],
    business_settings: [
      { business_id: 'biz-a', invoice_prefix: 'INV', updated_at: new Date() },
    ],
    business_devices: [],
    invoice_sequences: [],
    customers: [],
    customer_addresses: [],
    products: [],
    product_barcodes: [],
    categories: [],
    units: [],
    tax_rates: [],
    invoices: [],
    invoice_items: [],
    invoice_payments: [],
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

    // Invoice sequences
    if (norm.startsWith('SELECT * FROM invoice_sequences WHERE business_id = ?')) {
      return [
        state.invoice_sequences.filter(
          (s) => s.business_id === params[0] && s.invoice_type === params[1] && s.financial_year === params[2]
        ),
      ];
    }
    if (norm.startsWith('INSERT INTO invoice_sequences')) {
      state.invoice_sequences.push({
        id: params[0],
        business_id: params[1],
        invoice_type: params[2],
        financial_year: params[3],
        prefix: params[4],
        next_number: 1,
        reserved_ranges_json: params[5],
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT * FROM invoice_sequences WHERE id = ?')) {
      return [state.invoice_sequences.filter((s) => s.id === params[0])];
    }
    if (norm.startsWith('UPDATE invoice_sequences SET next_number = ?')) {
      const seq = state.invoice_sequences.find((s) => s.id === params[2]);
      if (seq) {
        seq.next_number = params[0];
        seq.reserved_ranges_json = params[1];
      }
      return [{ affectedRows: 1 }];
    }

    // Invoices
    if (norm.startsWith('SELECT * FROM invoices WHERE id = ? AND business_id = ?')) {
      return [state.invoices.filter((i) => i.id === params[0] && i.business_id === params[1] && !i.deleted_at)];
    }
    if (norm.startsWith('INSERT INTO invoices')) {
      state.invoices.push({
        id: params[0],
        business_id: params[1],
        customer_id: params[2],
        created_by: params[3],
        device_id: params[4],
        invoice_type: params[5],
        invoice_number: null,
        temp_local_number: params[6],
        financial_year: params[7],
        status: 'DRAFT',
        issue_date: params[8],
        due_date: params[9],
        place_of_supply_state: params[10],
        is_inter_state: params[11],
        is_reverse_charge: params[12],
        is_tax_inclusive: params[13],
        subtotal_paise: params[14],
        item_discount_paise: params[15],
        invoice_discount_paise: params[16],
        taxable_paise: params[17],
        cgst_paise: params[18],
        sgst_paise: params[19],
        igst_paise: params[20],
        shipping_paise: params[21],
        other_charges_paise: params[22],
        round_off_paise: params[23],
        grand_total_paise: params[24],
        paid_paise: 0,
        balance_paise: params[25],
        notes: params[26],
        terms: params[27],
        customer_snapshot_json: params[28],
        business_snapshot_json: params[29],
        version: 1,
        created_at: new Date(),
        updated_at: new Date(),
        deleted_at: null,
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE invoices SET customer_id = ?')) {
      const invId = params[params.length - 2];
      const bizId = params[params.length - 1];
      const inv = state.invoices.find((i) => i.id === invId && i.business_id === bizId);
      if (inv) {
        inv.grand_total_paise = params[21];
        inv.balance_paise = params[22];
        inv.version += 1;
        inv.updated_at = new Date();
      }
      return [{ affectedRows: inv ? 1 : 0 }];
    }
    if (norm.startsWith('DELETE FROM invoice_items')) {
      state.invoice_items = state.invoice_items.filter(
        (it) => !(it.invoice_id === params[0] && it.business_id === params[1])
      );
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO invoice_items')) {
      state.invoice_items.push({
        id: params[0],
        business_id: params[1],
        invoice_id: params[2],
        product_id: params[3],
        line_order: params[4],
        item_name: params[5],
        quantity: params[10],
        unit_price_paise: params[11],
        tax_rate_bps: params[14],
        taxable_paise: params[15],
        line_total_paise: params[19],
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT * FROM invoice_items WHERE business_id = ? AND invoice_id = ?')) {
      return [state.invoice_items.filter((it) => it.business_id === params[0] && it.invoice_id === params[1])];
    }
    if (norm.startsWith('SELECT * FROM invoice_items WHERE business_id = ? AND invoice_id IN')) {
      const ids = params.slice(1);
      return [state.invoice_items.filter((it) => it.business_id === params[0] && ids.includes(it.invoice_id))];
    }

    // Payments
    if (norm.startsWith('SELECT * FROM invoice_payments WHERE business_id = ? AND (id = ? OR idempotency_key = ?)')) {
      return [
        state.invoice_payments.filter(
          (p) => p.business_id === params[0] && (p.id === params[1] || p.idempotency_key === params[2])
        ),
      ];
    }
    if (norm.startsWith('INSERT INTO invoice_payments')) {
      state.invoice_payments.push({
        id: params[0],
        business_id: params[1],
        invoice_id: params[2],
        customer_id: params[3],
        recorded_by: params[4],
        mode: params[5],
        amount_paise: params[6],
        is_refund: params[7],
        status: params[8],
        payment_source: params[9],
        reference_no: params[10],
        idempotency_key: params[11],
        notes: params[12],
        paid_at: params[13],
        version: 1,
        created_at: new Date(),
        updated_at: new Date(),
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.includes('SUM(CASE WHEN is_refund = 1 THEN -amount_paise')) {
      const pays = state.invoice_payments.filter(
        (p) => p.business_id === params[0] && p.invoice_id === params[1] && p.status === 'VERIFIED'
      );
      const net = pays.reduce((sum, p) => sum + (p.is_refund ? -p.amount_paise : p.amount_paise), 0);
      return [[{ net_paid: net }]];
    }
    if (norm.startsWith('UPDATE invoices SET paid_paise = ?')) {
      const inv = state.invoices.find((i) => i.id === params[3] && i.business_id === params[4]);
      if (inv) {
        inv.paid_paise = params[0];
        inv.balance_paise = params[1];
        inv.status = params[2];
        inv.version += 1;
      }
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT * FROM invoice_payments WHERE id = ?')) {
      return [state.invoice_payments.filter((p) => p.id === params[0])];
    }
    if (norm.startsWith('SELECT * FROM invoice_payments WHERE business_id = ? AND invoice_id = ?')) {
      return [state.invoice_payments.filter((p) => p.business_id === params[0] && p.invoice_id === params[1])];
    }
    if (norm.startsWith('SELECT * FROM invoice_taxes WHERE business_id = ?')) {
      return [[]];
    }

    // Sync logs & pull queries
    if (norm.startsWith('SELECT status FROM sync_logs WHERE business_id = ? AND operation_id = ?')) {
      return [state.sync_logs.filter((l) => l.business_id === params[0] && l.operation_id === params[1])];
    }
    if (norm.startsWith('INSERT IGNORE INTO sync_logs')) {
      if (!state.sync_logs.some((l) => l.business_id === params[1] && l.operation_id === params[4])) {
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
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith("UPDATE sync_logs SET status = 'APPLIED'") && norm.includes('WHERE id = ?')) {
      const log = state.sync_logs.find((l) => l.id === params[1] && l.business_id === params[2]);
      if (log) {
        log.status = 'APPLIED';
        log.error_message = params[0];
      }
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith("SELECT * FROM sync_logs WHERE (id = ? OR operation_id = ?) AND business_id = ? AND status = 'CONFLICT'")) {
      return [
        state.sync_logs.filter(
          (l) => (l.id === params[0] || l.operation_id === params[1]) && l.business_id === params[2] && l.status === 'CONFLICT'
        ),
      ];
    }
    if (norm.startsWith("SELECT * FROM sync_logs WHERE business_id = ? AND status = 'CONFLICT'")) {
      return [state.sync_logs.filter((l) => l.business_id === params[0] && l.status === 'CONFLICT')];
    }
    if (norm.includes("FROM sync_logs WHERE business_id = ? AND status = 'FAILED'")) {
      return [state.sync_logs.filter((l) => l.business_id === params[0] && l.status === 'FAILED')];
    }
    if (norm.startsWith('SELECT MAX(CASE WHEN status')) {
      const logs = state.sync_logs.filter((l) => l.business_id === params[0]);
      return [[
        {
          last_sync_at: new Date(),
          applied_count: logs.filter((l) => l.status === 'APPLIED').length,
          failed_count: logs.filter((l) => l.status === 'FAILED').length,
          conflict_count: logs.filter((l) => l.status === 'CONFLICT').length,
        },
      ]];
    }
    if (norm.startsWith("SELECT MAX(created_at) AS last_sync_at FROM sync_logs")) {
      return [[{ last_sync_at: new Date() }]];
    }
    if (norm.startsWith('DELETE FROM sync_logs WHERE business_id = ?')) {
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE business_devices SET last_sync_at')) {
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT * FROM customers WHERE business_id = ? AND updated_at > ?')) {
      return [state.customers.filter((c) => c.business_id === params[0])];
    }
    if (norm.startsWith('SELECT * FROM customer_addresses WHERE business_id = ?')) {
      return [state.customer_addresses.filter((a) => a.business_id === params[0])];
    }
    if (norm.startsWith('SELECT * FROM products WHERE business_id = ? AND updated_at > ?')) {
      return [state.products.filter((p) => p.business_id === params[0])];
    }
    if (norm.startsWith('SELECT * FROM product_barcodes WHERE business_id = ?')) {
      return [state.product_barcodes.filter((b) => b.business_id === params[0])];
    }
    if (norm.startsWith('SELECT * FROM product_categories WHERE business_id = ?')) {
      return [state.categories.filter((c) => c.business_id === params[0])];
    }
    if (norm.startsWith('SELECT * FROM units WHERE')) {
      return [state.units];
    }
    if (norm.startsWith('SELECT * FROM invoice_templates WHERE')) {
      return [[]];
    }
    if (norm.startsWith('SELECT * FROM template_versions WHERE')) {
      return [[]];
    }
    if (norm.startsWith('SELECT * FROM tax_rates WHERE')) {
      return [state.tax_rates];
    }
    if (norm.startsWith('SELECT * FROM business_settings WHERE business_id = ?')) {
      return [state.business_settings.filter((s) => s.business_id === params[0])];
    }
    if (norm.startsWith('SELECT * FROM invoices WHERE business_id = ? AND updated_at > ?')) {
      return [state.invoices.filter((i) => i.business_id === params[0])];
    }
    if (norm.startsWith('SELECT * FROM invoice_payments WHERE business_id = ? AND updated_at > ?')) {
      return [state.invoice_payments.filter((p) => p.business_id === params[0])];
    }
    if (norm.startsWith('SELECT * FROM expenses WHERE business_id = ?') || norm.includes('FROM suppliers WHERE business_id = ?')) {
      return [[]];
    }

    throw new Error(`Unhandled Phase 3 mock SQL: ${norm}`);
  }

  return {
    execute,
    async getConnection() {
      return {
        beginTransaction: async () => {},
        execute,
        commit: async () => {},
        rollback: async () => {},
        release: () => {},
      };
    },
  };
}

function makeToken(userId) {
  return jwt.sign({ sub: userId, type: 'access' }, env.jwt.accessSecret, { expiresIn: '15m' });
}

describe('Phase 3 Offline Sync, Sequence Reservation, Draft Invoices & Payments API', () => {
  let app;
  let tokenA;
  let tokenSales;
  let tokenB;

  beforeEach(() => {
    db.setPool(createPhase3MockPool());
    app = createApp();
    tokenA = makeToken('user-a');
    tokenSales = makeToken('user-sales');
    tokenB = makeToken('user-b');
  });

  it('allocates non-overlapping sequence blocks per device and enforces tenant isolation', async () => {
    const devA = await request(app)
      .post('/api/v1/invoices/reserve-sequence')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ deviceId: '11111111-1111-4111-8111-111111111111', blockSize: 10 })
      .expect(200);

    assert.equal(devA.body.data.start, 1);
    assert.equal(devA.body.data.end, 10);

    const devB = await request(app)
      .post('/api/v1/invoices/reserve-sequence')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ deviceId: '22222222-2222-4222-8222-222222222222', blockSize: 10 })
      .expect(200);

    assert.equal(devB.body.data.start, 11);
    assert.equal(devB.body.data.end, 20);

    // Cross-tenant access must be blocked
    await request(app)
      .post('/api/v1/invoices/reserve-sequence')
      .set('Authorization', `Bearer ${tokenB}`)
      .set('X-Business-Id', 'biz-a')
      .send({ deviceId: '33333333-3333-4333-8333-333333333333' })
      .expect(403);
  });

  it('syncs offline invoice drafts & local payments idempotently, detects conflicts, and pulls changes', async () => {
    const invId = '44444444-4444-4444-8444-444444444444';
    const opInvCreate = '55555555-5555-4555-8555-555555555551';
    const opPayCreate = '55555555-5555-4555-8555-555555555552';
    const payId = '66666666-6666-4666-8666-666666666666';

    const push1 = await request(app)
      .post('/api/v1/sync/push')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        operations: [
          {
            operationId: opInvCreate,
            entityType: 'invoice',
            action: 'CREATE',
            entityId: invId,
            payload: {
              invoiceType: 'GST_TAX_INVOICE',
              tempLocalNumber: 'DRAFT-INV-0001',
              isInterState: false,
              items: [
                { itemName: 'Widget X', quantity: 2, unitPricePaise: 10000, gstRateBps: 1800 },
              ],
            },
          },
          {
            operationId: opPayCreate,
            entityType: 'payment',
            action: 'CREATE',
            entityId: payId,
            payload: {
              invoiceId: invId,
              mode: 'UPI',
              amountPaise: 10000,
              paymentSource: 'LOCAL_RECORDED',
              referenceNo: 'UPI-MANUAL-1',
            },
          },
        ],
      })
      .expect(200);

    assert.equal(
      push1.body.data.results[0].status,
      'APPLIED',
      JSON.stringify(push1.body.data.results)
    );
    assert.equal(push1.body.data.results[0].entity.grandTotalPaise, 23600);
    assert.equal(push1.body.data.results[1].status, 'APPLIED');
    assert.equal(push1.body.data.results[1].entity.payment_source, 'LOCAL_RECORDED');

    // Duplicate push must be safely ignored
    const dupPush = await request(app)
      .post('/api/v1/sync/push')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        operations: [
          {
            operationId: opInvCreate,
            entityType: 'invoice',
            action: 'CREATE',
            entityId: invId,
            payload: { items: [] },
          },
        ],
      })
      .expect(200);
    assert.equal(dupPush.body.data.results[0].status, 'DUPLICATE_IGNORED');

    // Stale baseVersion triggers CONFLICT, then resolve with USE_CLOUD
    const conflictPush = await request(app)
      .post('/api/v1/sync/push')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        operations: [
          {
            operationId: '55555555-5555-4555-8555-555555555553',
            entityType: 'invoice',
            action: 'UPDATE',
            entityId: invId,
            baseVersion: 1, // Server version is now 2 after payment update
            payload: {
              invoiceType: 'GST_TAX_INVOICE',
              items: [{ itemName: 'Widget X', quantity: 1, unitPricePaise: 10000, gstRateBps: 1800 }],
            },
          },
        ],
      })
      .expect(200);
    assert.equal(conflictPush.body.data.results[0].status, 'CONFLICT');

    const conflictsRes = await request(app)
      .get('/api/v1/sync/conflicts')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .expect(200);
    assert.equal(conflictsRes.body.data.length, 1);

    await request(app)
      .post(`/api/v1/sync/conflicts/${conflictsRes.body.data[0].id}/resolve`)
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ resolution: 'USE_CLOUD' })
      .expect(200);

    // SALESPERSON cannot push business_settings
    const rbacPush = await request(app)
      .post('/api/v1/sync/push')
      .set('Authorization', `Bearer ${tokenSales}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        operations: [
          {
            operationId: '55555555-5555-4555-8555-555555555554',
            entityType: 'business_settings',
            action: 'UPDATE',
            entityId: '77777777-7777-4777-8777-777777777777',
            payload: { invoicePrefix: 'HACK' },
          },
        ],
      })
      .expect(200);
    assert.equal(rbacPush.body.data.results[0].status, 'FAILED');
    assert.equal(rbacPush.body.data.results[0].code, 'FORBIDDEN');

    // Pull, changes, heartbeat, status & retry endpoints all respond cleanly
    const pullRes = await request(app)
      .post('/api/v1/sync/pull')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ limit: 100 })
      .expect(200);
    assert.equal(pullRes.body.data.invoices.length, 1);
    assert.equal(pullRes.body.data.invoicePayments.length, 1);

    await request(app)
      .get('/api/v1/sync/changes')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .expect(200);

    await request(app)
      .post('/api/v1/sync/heartbeat')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ deviceId: '11111111-1111-4111-8111-111111111111' })
      .expect(200);

    const statusRes = await request(app)
      .get('/api/v1/sync/status')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .expect(200);
    assert.equal(statusRes.body.data.failedCount, 1);

    await request(app)
      .post('/api/v1/sync/retry')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({})
      .expect(200);
  });
});
