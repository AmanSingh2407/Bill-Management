const { describe, it, beforeEach } = require('node:test');
const assert = require('node:assert/strict');
const request = require('supertest');
const jwt = require('jsonwebtoken');
const createApp = require('../../src/app');
const db = require('../../src/config/db');
const env = require('../../src/config/env');

function createPhase4MockPool() {
  const state = {
    businesses: [
      {
        id: 'biz-a',
        name: 'Aman Electronics Pvt Ltd',
        is_active: 1,
        state_code: '27',
        city: 'Mumbai',
        address_line1: '101 Tech Park',
      },
    ],
    business_gst_details: [
      {
        business_id: 'biz-a',
        is_gst_enabled: 1,
        gstin: '27AABCU9603R1ZM',
        state_code: '27',
        registration_type: 'REGULAR',
      },
    ],
    business_settings: [
      {
        business_id: 'biz-a',
        invoice_prefix: 'INV',
        quotation_prefix: 'QTN',
        proforma_prefix: 'PRF',
        credit_note_prefix: 'CN',
        debit_note_prefix: 'DN',
        challan_prefix: 'DC',
        receipt_prefix: 'RCPT',
        enable_round_off: 1,
      },
    ],
    business_members: [
      { id: 'm1', business_id: 'biz-a', user_id: 'user-a', role: 'OWNER', permissions_json: '[]', status: 'ACTIVE' },
    ],
    customers: [
      {
        id: '11111111-1111-4111-8111-111111111111',
        business_id: 'biz-a',
        name: 'Kiran Retail',
        phone: '9876543210',
        gstin: '27AAACA1234A1Z5',
        current_balance_paise: 0,
      },
    ],
    products: [
      {
        id: '22222222-2222-4222-8222-222222222222',
        business_id: 'biz-a',
        name: 'POS Thermal Printer',
        stock_qty: 20,
        track_inventory: 1,
      },
    ],
    invoice_sequences: [],
    invoices: [],
    invoice_items: [],
    invoice_taxes: [],
    invoice_payments: [],
    credit_notes: [],
    credit_note_items: [],
    debit_notes: [],
    debit_note_items: [],
    quotations: [],
    quotation_items: [],
    customer_ledger: [],
    invoice_audit_logs: [],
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
    if (norm.startsWith('INSERT INTO invoice_audit_logs')) {
      state.invoice_audit_logs.push({ id: params[0], invoice_id: params[2], action: params[4] });
      return [{ affectedRows: 1 }];
    }

    if (norm.includes('FROM businesses b LEFT JOIN business_gst_details g')) {
      const b = state.businesses.find((r) => r.id === params[0]);
      if (!b) return [[]];
      const g = state.business_gst_details.find((r) => r.business_id === b.id) || {};
      const s = state.business_settings.find((r) => r.business_id === b.id) || {};
      return [[{ ...b, ...g, gst_state: g.state_code, ...s }]];
    }

    if (norm.includes('FROM business_settings s WHERE s.business_id = ?')) {
      const s = state.business_settings.find((r) => r.business_id === params[0]);
      return [s ? [s] : []];
    }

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
    if (norm.startsWith('UPDATE invoice_sequences SET next_number = ? WHERE id = ?')) {
      const seq = state.invoice_sequences.find((s) => s.id === params[1]);
      if (seq) seq.next_number = params[0];
      return [{ affectedRows: 1 }];
    }

    if (norm.startsWith('SELECT id, name, phone, email, gstin FROM customers WHERE id = ?')) {
      return [state.customers.filter((c) => c.id === params[0] && c.business_id === params[1])];
    }
    if (norm.startsWith('UPDATE customers SET current_balance_paise = current_balance_paise + ?')) {
      const c = state.customers.find((r) => r.id === params[1] && r.business_id === params[2]);
      if (c) c.current_balance_paise += Number(params[0]);
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE customers SET current_balance_paise = current_balance_paise - ?')) {
      const c = state.customers.find((r) => r.id === params[1] && r.business_id === params[2]);
      if (c) c.current_balance_paise -= Number(params[0]);
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT current_balance_paise FROM customers WHERE id = ?')) {
      return [state.customers.filter((c) => c.id === params[0] && c.business_id === params[1])];
    }
    if (norm.startsWith('INSERT INTO customer_ledger')) {
      state.customer_ledger.push({ id: params[0], invoice_id: params[4] });
      return [{ affectedRows: 1 }];
    }

    if (norm.startsWith('UPDATE products SET stock_qty = stock_qty - ?')) {
      const p = state.products.find((r) => r.id === params[1] && r.business_id === params[2]);
      if (p) p.stock_qty -= Number(params[0]);
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE products SET stock_qty = stock_qty + ?')) {
      const p = state.products.find((r) => r.id === params[1] && r.business_id === params[2]);
      if (p) p.stock_qty += Number(params[0]);
      return [{ affectedRows: 1 }];
    }

    if (norm.startsWith('SELECT * FROM invoices WHERE id = ? AND business_id = ?')) {
      return [state.invoices.filter((i) => i.id === params[0] && i.business_id === params[1] && !i.deleted_at)];
    }
    if (norm.startsWith('SELECT * FROM invoices WHERE business_id = ?')) {
      return [state.invoices.filter((i) => i.business_id === params[0] && !i.deleted_at)];
    }
    if (norm.startsWith('INSERT INTO invoices')) {
      const isNote = norm.includes("'UNPAID'");
      state.invoices.push({
        id: params[0],
        business_id: params[1],
        customer_id: params[2],
        created_by: params[3],
        device_id: isNote ? null : params[4],
        invoice_type: isNote ? params[4] : params[5],
        invoice_number: isNote ? params[5] : null,
        temp_local_number: isNote ? params[6] : params[6],
        financial_year: params[7],
        status: isNote ? 'UNPAID' : 'DRAFT',
        issue_date: params[8],
        due_date: isNote ? null : params[9],
        place_of_supply_state: isNote ? params[9] : params[10],
        is_inter_state: isNote ? params[10] : params[11],
        is_reverse_charge: isNote ? 0 : params[12],
        is_tax_inclusive: isNote ? 0 : params[13],
        subtotal_paise: isNote ? params[11] : params[14],
        item_discount_paise: isNote ? params[12] : params[15],
        invoice_discount_paise: isNote ? params[13] : params[16],
        taxable_paise: isNote ? params[14] : params[17],
        cgst_paise: isNote ? params[15] : params[18],
        sgst_paise: isNote ? params[16] : params[19],
        igst_paise: isNote ? params[17] : params[20],
        shipping_paise: isNote ? 0 : params[21],
        other_charges_paise: isNote ? 0 : params[22],
        round_off_paise: isNote ? params[18] : params[23],
        grand_total_paise: isNote ? params[19] : params[24],
        paid_paise: 0,
        balance_paise: isNote ? params[20] : params[25],
        notes: isNote ? params[21] : params[26],
        terms: isNote ? params[22] : params[27],
        customer_snapshot_json: isNote ? params[23] : params[28],
        business_snapshot_json: isNote ? params[24] : params[29],
        version: 1,
        created_at: new Date(),
        updated_at: new Date(),
        deleted_at: null,
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE invoices SET invoice_number = ?, status = ?')) {
      const invId = params[params.length - 2];
      const bizId = params[params.length - 1];
      const inv = state.invoices.find((i) => i.id === invId && i.business_id === bizId);
      if (inv) {
        inv.invoice_number = params[0];
        inv.status = params[1];
        inv.place_of_supply_state = params[2];
        inv.is_inter_state = params[3];
        inv.subtotal_paise = params[4];
        inv.item_discount_paise = params[5];
        inv.invoice_discount_paise = params[6];
        inv.taxable_paise = params[7];
        inv.cgst_paise = params[8];
        inv.sgst_paise = params[9];
        inv.igst_paise = params[10];
        inv.cess_paise = params[11];
        inv.shipping_paise = params[12];
        inv.other_charges_paise = params[13];
        inv.round_off_paise = params[14];
        inv.grand_total_paise = params[15];
        inv.paid_paise = params[16];
        inv.balance_paise = params[17];
        inv.business_snapshot_json = params[18];
        inv.customer_snapshot_json = params[19];
        inv.template_snapshot_json = params[20];
        inv.finalized_at = new Date();
        inv.version += 1;
      }
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith("UPDATE invoices SET status = 'CANCELLED'")) {
      const inv = state.invoices.find((i) => i.id === params[1] && i.business_id === params[2]);
      if (inv) {
        inv.status = 'CANCELLED';
        inv.cancel_reason = params[0];
        inv.balance_paise = 0;
        inv.cancelled_at = new Date();
      }
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE invoices SET reference_invoice_id = ?')) {
      const inv = state.invoices.find((i) => i.id === params[2]);
      if (inv) {
        inv.reference_invoice_id = params[0];
        inv.credit_debit_reason = params[1];
      }
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE invoices SET invoice_number = ?, validity_date = ?')) {
      const inv = state.invoices.find((i) => i.id === params[2]);
      if (inv) {
        inv.invoice_number = params[0];
        inv.validity_date = params[1];
      }
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE invoices SET converted_from_id = ?')) {
      const inv = state.invoices.find((i) => i.id === params[1]);
      if (inv) inv.converted_from_id = params[0];
      return [{ affectedRows: 1 }];
    }

    if (norm.startsWith('DELETE FROM invoice_items')) {
      state.invoice_items = state.invoice_items.filter((it) => it.invoice_id !== params[0]);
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
        description: params[6],
        sku: params[7],
        hsn_sac: params[8],
        unit_code: params[9],
        quantity: params[10],
        unit_price_paise: params[11],
        discount_paise: params[12],
        is_tax_inclusive: params[13],
        tax_rate_bps: params[14],
        taxable_paise: params[15],
        cgst_paise: params[16],
        sgst_paise: params[17],
        igst_paise: params[18],
        line_total_paise: params[19],
        is_custom_item: params[20],
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT * FROM invoice_items') || norm.startsWith('SELECT product_id, quantity FROM invoice_items')) {
      const invIds = new Set(params.slice(1));
      return [state.invoice_items.filter((it) => it.business_id === params[0] && (invIds.size === 0 || invIds.has(it.invoice_id)))];
    }

    if (norm.startsWith('DELETE FROM invoice_taxes')) {
      state.invoice_taxes = state.invoice_taxes.filter((t) => t.invoice_id !== params[0]);
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO invoice_taxes')) {
      state.invoice_taxes.push({
        id: params[0],
        business_id: params[1],
        invoice_id: params[2],
        hsn_sac: params[3],
        tax_rate_bps: params[4],
        taxable_paise: params[5],
        cgst_paise: params[6],
        sgst_paise: params[7],
        igst_paise: params[8],
        cess_paise: params[9],
        total_tax_paise: params[10],
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT * FROM invoice_taxes')) {
      const invIds = new Set(params.slice(1));
      return [state.invoice_taxes.filter((t) => t.business_id === params[0] && (invIds.size === 0 || invIds.has(t.invoice_id)))];
    }

    if (norm.includes('FROM invoice_payments') && norm.includes('AS net_paid')) {
      return [[{ net_paid: 0 }]];
    }
    if (norm.startsWith('SELECT * FROM invoice_payments')) {
      return [state.invoice_payments.filter((p) => p.business_id === params[0])];
    }

    if (norm.startsWith('INSERT INTO credit_notes')) {
      state.credit_notes.push({ id: params[0], note_number: params[4] });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO credit_note_items')) {
      state.credit_note_items.push({ id: params[0] });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO debit_notes')) {
      state.debit_notes.push({ id: params[0], note_number: params[4] });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO debit_note_items')) {
      state.debit_note_items.push({ id: params[0] });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO quotations')) {
      state.quotations.push({ id: params[0], invoice_record_id: params[2], status: 'OPEN' });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO quotation_items')) {
      state.quotation_items.push({ id: params[0] });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith("UPDATE quotations SET status = 'CONVERTED'")) {
      const q = state.quotations.find((r) => r.invoice_record_id === params[1]);
      if (q) q.status = 'CONVERTED';
      return [{ affectedRows: 1 }];
    }

    throw new Error(`Unhandled Phase 4 mock SQL: ${norm}`);
  }

  const fakeConn = { execute: (sql, params) => execute(sql, params) };
  return {
    pool: { execute },
    query: async (sql, params) => (await execute(sql, params))[0],
    withTransaction: async (fn) => fn(fakeConn),
    state,
  };
}

describe('Phase 4 Invoices, GST, Sequential Numbering, Notes, Quotations & PDF API', () => {
  let mockDb;
  let app;
  let token;

  beforeEach(() => {
    mockDb = createPhase4MockPool();
    db.query = mockDb.query;
    db.withTransaction = mockDb.withTransaction;
    db.getPool = () => mockDb.pool;
    app = createApp();
    token = jwt.sign({ sub: 'user-a', type: 'access' }, env.jwt.accessSecret, { expiresIn: '15m' });
  });

  it('finalizes consecutive invoices with unique sequential numbers, deducts stock, and prevents double-finalize', async () => {
    const d1 = await request(app)
      .post('/api/v1/invoices')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        customerId: '11111111-1111-4111-8111-111111111111',
        invoiceType: 'GST_TAX_INVOICE',
        placeOfSupplyState: '27',
        items: [
          {
            productId: '22222222-2222-4222-8222-222222222222',
            itemName: 'POS Thermal Printer',
            hsnSac: '8443',
            quantity: 2,
            unitPricePaise: 500000,
            gstRateBps: 1800,
          },
        ],
      })
      .expect(201);

    const inv1Id = d1.body.data.id;
    const fin1 = await request(app)
      .post(`/api/v1/invoices/${inv1Id}/finalize`)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Business-Id', 'biz-a')
      .expect(200);

    assert.match(fin1.body.data.invoiceNumber, /^INV\/\d{2}-\d{2}\/0001$/);
    assert.equal(fin1.body.data.status, 'UNPAID');
    assert.equal(fin1.body.data.taxablePaise, 1000000);
    assert.equal(fin1.body.data.cgstPaise, 90000);
    assert.equal(fin1.body.data.sgstPaise, 90000);
    assert.equal(fin1.body.data.grandTotalPaise, 1180000);
    assert.equal(mockDb.state.products[0].stock_qty, 18);

    // Double finalize blocked with 409
    await request(app)
      .post(`/api/v1/invoices/${inv1Id}/finalize`)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Business-Id', 'biz-a')
      .expect(409);

    // Second invoice gets 0002
    const d2 = await request(app)
      .post('/api/v1/invoices')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        invoiceType: 'GST_TAX_INVOICE',
        placeOfSupplyState: '27',
        items: [{ itemName: 'USB Cable', quantity: 1, unitPricePaise: 10000, gstRateBps: 1800 }],
      })
      .expect(201);

    const fin2 = await request(app)
      .post(`/api/v1/invoices/${d2.body.data.id}/finalize`)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Business-Id', 'biz-a')
      .expect(200);
    assert.match(fin2.body.data.invoiceNumber, /^INV\/\d{2}-\d{2}\/0002$/);

    // PDF download returns valid PDF binary
    const pdfRes = await request(app)
      .get(`/api/v1/invoices/${inv1Id}/pdf`)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Business-Id', 'biz-a')
      .expect(200);
    assert.match(pdfRes.headers['content-type'], /application\/pdf/);
    assert.ok(pdfRes.body.toString('utf8').startsWith('%PDF-1.4'));
  });

  it('issues Credit Note & Debit Note linked to original invoice, then cancels invoice restoring stock', async () => {
    const d1 = await request(app)
      .post('/api/v1/invoices')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        customerId: '11111111-1111-4111-8111-111111111111',
        invoiceType: 'GST_TAX_INVOICE',
        placeOfSupplyState: '27',
        items: [
          {
            productId: '22222222-2222-4222-8222-222222222222',
            itemName: 'POS Thermal Printer',
            quantity: 3,
            unitPricePaise: 400000,
            gstRateBps: 1800,
          },
        ],
      })
      .expect(201);

    const invId = d1.body.data.id;
    await request(app)
      .post(`/api/v1/invoices/${invId}/finalize`)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Business-Id', 'biz-a')
      .expect(200);

    const cn = await request(app)
      .post(`/api/v1/invoices/${invId}/credit-notes`)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        reason: 'Damaged printer unit returned',
        items: [{ itemName: 'POS Thermal Printer', quantity: 1, unitPricePaise: 400000, gstRateBps: 1800 }],
      })
      .expect(201);
    assert.equal(cn.body.data.invoiceType, 'CREDIT_NOTE');
    assert.match(cn.body.data.invoiceNumber, /^CN\//);

    const dn = await request(app)
      .post(`/api/v1/invoices/${invId}/debit-notes`)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        reason: 'Freight surcharge',
        items: [{ itemName: 'Freight Difference', quantity: 1, unitPricePaise: 50000, gstRateBps: 1800 }],
      })
      .expect(201);
    assert.equal(dn.body.data.invoiceType, 'DEBIT_NOTE');
    assert.match(dn.body.data.invoiceNumber, /^DN\//);

    const cancel = await request(app)
      .post(`/api/v1/invoices/${invId}/cancel`)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Business-Id', 'biz-a')
      .send({ reason: 'Order voided' })
      .expect(200);
    assert.equal(cancel.body.data.status, 'CANCELLED');
    assert.equal(mockDb.state.products[0].stock_qty, 20);
  });

  it('creates a quotation and converts it into a GST Tax Invoice', async () => {
    const q = await request(app)
      .post('/api/v1/quotations')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        customerId: '11111111-1111-4111-8111-111111111111',
        validityDate: '2026-06-30',
        items: [{ itemName: 'Annual AMC Contract', quantity: 1, unitPricePaise: 2500000, gstRateBps: 1800 }],
      })
      .expect(201);
    assert.equal(q.body.data.invoiceType, 'QUOTATION');
    assert.match(q.body.data.invoiceNumber, /^QTN\//);

    const conv = await request(app)
      .post(`/api/v1/quotations/${q.body.data.id}/convert`)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Business-Id', 'biz-a')
      .send({ finalizeImmediately: true })
      .expect(201);
    assert.equal(conv.body.data.invoiceType, 'GST_TAX_INVOICE');
    assert.match(conv.body.data.invoiceNumber, /^INV\//);
    assert.equal(conv.body.data.grandTotalPaise, 2950000);
  });

  it('calculates GST via /gst/calculate and validates GSTIN via /gst/validate', async () => {
    const calc = await request(app)
      .post('/api/v1/gst/calculate')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        supplierStateCode: '27',
        placeOfSupplyState: '29',
        items: [{ itemName: 'Cloud License', quantity: 1, unitPricePaise: 100000, gstRateBps: 1800 }],
      })
      .expect(200);
    assert.equal(calc.body.data.isInterState, true);
    assert.equal(calc.body.data.igstPaise, 18000);
    assert.equal(calc.body.data.grandTotalPaise, 118000);

    const val = await request(app)
      .get('/api/v1/gst/validate?gstin=27AAPFU0939F1ZV')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Business-Id', 'biz-a')
      .expect(200);
    assert.equal(val.body.data.valid, true);
    assert.equal(val.body.data.stateCode, '27');
  });
});
