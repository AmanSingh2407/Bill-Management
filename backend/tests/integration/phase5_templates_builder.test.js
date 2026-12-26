const { describe, it, beforeEach } = require('node:test');
const assert = require('node:assert/strict');
const request = require('supertest');
const jwt = require('jsonwebtoken');
const createApp = require('../../src/app');
const db = require('../../src/config/db');
const env = require('../../src/config/env');

function createPhase5MockPool() {
  const state = {
    businesses: [
      { id: 'biz-a', name: 'Biz A', is_active: 1 },
      { id: 'biz-b', name: 'Biz B', is_active: 1 },
    ],
    business_members: [
      { id: 'm1', business_id: 'biz-a', user_id: 'user-a', role: 'OWNER', permissions_json: '[]', status: 'ACTIVE' },
      { id: 'm2', business_id: 'biz-b', user_id: 'user-b', role: 'OWNER', permissions_json: '[]', status: 'ACTIVE' },
    ],
    invoice_templates: [],
    template_versions: [],
    template_elements: [],
    business_template_settings: [],
    template_assets: [],
    invoices: [],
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

    if (norm.startsWith('SELECT * FROM invoice_templates WHERE business_id = ? AND deleted_at IS NULL AND is_active = 1')) {
      return [state.invoice_templates.filter((t) => t.business_id === params[0] && !t.deleted_at && t.is_active === 1)];
    }
    if (norm.startsWith('SELECT * FROM invoice_templates WHERE id = ? AND business_id = ? AND deleted_at IS NULL')) {
      return [state.invoice_templates.filter((t) => t.id === params[0] && t.business_id === params[1] && !t.deleted_at)];
    }
    if (norm.startsWith('SELECT * FROM invoice_templates WHERE id = ? AND business_id = ?')) {
      return [state.invoice_templates.filter((t) => t.id === params[0] && t.business_id === params[1])];
    }
    if (norm.startsWith('UPDATE invoice_templates SET is_default = 0 WHERE business_id = ?')) {
      for (const t of state.invoice_templates) {
        if (t.business_id === params[0]) t.is_default = 0;
      }
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE invoice_templates SET is_default = 1')) {
      const t = state.invoice_templates.find((r) => r.id === params[0] && r.business_id === params[1]);
      if (t) {
        t.is_default = 1;
        t.version += 1;
      }
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO invoice_templates')) {
      state.invoice_templates.push({
        id: params[0],
        business_id: params[1],
        name: params[2],
        description: params[3],
        preset_key: params[4],
        supported_doc_types_json: params[5],
        page_size: params[6],
        orientation: params[7],
        custom_width_mm: params[8],
        custom_height_mm: params[9],
        is_default: params[10],
        active_version_id: params[11],
        is_active: 1,
        version: 1,
        created_at: new Date(),
        updated_at: new Date(),
        deleted_at: null,
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE invoice_templates SET name = ?')) {
      const t = state.invoice_templates.find((r) => r.id === params[9] && r.business_id === params[10]);
      if (t) {
        t.name = params[0];
        t.description = params[1];
        t.preset_key = params[2];
        t.supported_doc_types_json = params[3];
        t.page_size = params[4];
        t.orientation = params[5];
        t.custom_width_mm = params[6];
        t.custom_height_mm = params[7];
        t.active_version_id = params[8];
        t.version += 1;
        t.updated_at = new Date();
      }
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE invoice_templates SET is_active = 0, deleted_at = NOW(3)')) {
      const t = state.invoice_templates.find((r) => r.id === params[0] && r.business_id === params[1]);
      if (t) {
        t.is_active = 0;
        t.deleted_at = new Date();
      }
      return [{ affectedRows: 1 }];
    }

    if (norm.startsWith('INSERT INTO template_versions')) {
      const hardcodedV1 = norm.includes('VALUES (?, ?, ?, 1, ?, ?)');
      state.template_versions.push({
        id: params[0],
        business_id: params[1],
        template_id: params[2],
        version_number: hardcodedV1 ? 1 : params[3],
        schema_json: hardcodedV1 ? params[3] : params[4],
        created_by: hardcodedV1 ? params[4] : params[5],
        created_at: new Date(),
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT * FROM template_versions WHERE business_id = ? AND id IN')) {
      const ids = new Set(params.slice(1));
      return [state.template_versions.filter((v) => v.business_id === params[0] && ids.has(v.id))];
    }
    if (norm.startsWith('SELECT * FROM template_versions WHERE id = ? AND business_id = ?')) {
      return [state.template_versions.filter((v) => v.id === params[0] && v.business_id === params[1])];
    }
    if (norm.startsWith('SELECT id, template_id, version_number')) {
      return [
        state.template_versions
          .filter((v) => v.business_id === params[0] && v.template_id === params[1])
          .sort((a, b) => b.version_number - a.version_number),
      ];
    }

    if (norm.startsWith('INSERT INTO template_elements')) {
      state.template_elements.push({ id: params[0], version_id: params[3] });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO business_template_settings')) {
      state.business_template_settings.push({ business_id: params[0], default_template_id: params[1] });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT COUNT(*) AS cnt FROM invoices i INNER JOIN template_versions tv')) {
      const linked = state.invoices.filter((i) => {
        const tv = state.template_versions.find((v) => v.id === i.template_version_id);
        return i.business_id === params[0] && tv && tv.template_id === params[1] && i.status !== 'DRAFT';
      });
      return [[{ cnt: linked.length }]];
    }

    if (norm.startsWith('INSERT INTO template_assets')) {
      state.template_assets.push({ id: params[0], asset_type: params[3], url: params[5] });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE businesses SET ')) {
      return [{ affectedRows: 1 }];
    }

    if (norm.includes('FROM sync_logs WHERE business_id = ? AND operation_id = ?')) {
      return [state.sync_logs.filter((l) => l.business_id === params[0] && l.operation_id === params[1])];
    }
    if (norm.startsWith('INSERT IGNORE INTO sync_logs')) {
      state.sync_logs.push({
        id: params[0],
        business_id: params[1],
        operation_id: params[4],
        entity_type: params[5],
        entity_id: params[6],
        status: params[8],
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE sync_logs SET status = ?')) {
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('UPDATE business_devices SET last_sync_at')) {
      return [{ affectedRows: 1 }];
    }

    throw new Error(`Unhandled Phase 5 mock SQL: ${norm}`);
  }

  const fakeConn = { execute: (sql, params) => execute(sql, params) };
  return {
    pool: { execute },
    query: async (sql, params) => (await execute(sql, params))[0],
    withTransaction: async (fn) => fn(fakeConn),
    state,
  };
}

describe('Phase 5 Visual Template Designer & Customization API', () => {
  let mockDb;
  let app;
  let tokenA;
  let tokenB;

  beforeEach(() => {
    mockDb = createPhase5MockPool();
    db.query = mockDb.query;
    db.withTransaction = mockDb.withTransaction;
    db.getPool = () => mockDb.pool;
    app = createApp();
    tokenA = jwt.sign({ sub: 'user-a', type: 'access' }, env.jwt.accessSecret, { expiresIn: '15m' });
    tokenB = jwt.sign({ sub: 'user-b', type: 'access' }, env.jwt.accessSecret, { expiresIn: '15m' });
  });

  it('lists 10 predefined presets, creates custom template, updates version, duplicates & isolates per business', async () => {
    const listRes = await request(app)
      .get('/api/v1/businesses/biz-a/templates')
      .set('Authorization', `Bearer ${tokenA}`)
      .expect(200);
    assert.equal(listRes.body.data.presets.length, 10);

    const created = await request(app)
      .post('/api/v1/templates')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        name: 'Retail Counter A5',
        pageSize: 'A5',
        orientation: 'PORTRAIT',
        primaryColorHex: '#1D4ED8',
        isDefault: true,
        footerText: 'Goods once sold will be exchanged within 7 days.',
      })
      .expect(201);

    const tplId = created.body.data.id;
    assert.equal(created.body.data.isDefault, true);
    assert.equal(created.body.data.activeVersionNumber, 1);

    // Tenant isolation: User B cannot view Biz A template
    await request(app)
      .get(`/api/v1/templates/${tplId}`)
      .set('Authorization', `Bearer ${tokenB}`)
      .set('X-Business-Id', 'biz-b')
      .expect(404);

    // Update produces version 2
    const updated = await request(app)
      .put(`/api/v1/templates/${tplId}`)
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        primaryColorHex: '#0F766E',
        fontFamily: 'Times',
        baseVersion: 1,
      })
      .expect(200);
    assert.equal(updated.body.data.activeVersionNumber, 2);
    assert.equal(updated.body.data.config.primaryColorHex, '#0F766E');

    const versions = await request(app)
      .get(`/api/v1/templates/${tplId}/versions`)
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .expect(200);
    assert.equal(versions.body.data.length, 2);

    // Duplicate & switch default so original can be deleted safely
    const dup = await request(app)
      .post(`/api/v1/templates/${tplId}/duplicate`)
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({ name: 'Retail A5 Branch 2' })
      .expect(201);
    assert.equal(dup.body.data.name, 'Retail A5 Branch 2');

    // Cannot delete active default directly
    await request(app)
      .delete(`/api/v1/templates/${tplId}`)
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .expect(400);

    await request(app)
      .post(`/api/v1/templates/${dup.body.data.id}/set-default`)
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .expect(200);

    await request(app)
      .delete(`/api/v1/templates/${tplId}`)
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .expect(200);
  });

  it('rejects unsafe script/HTML content in validate and renders live PDF preview buffer', async () => {
    await request(app)
      .post('/api/v1/templates/validate')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        name: 'Bad <script>alert(1)</script>',
        footerText: 'OK',
      })
      .expect(400);

    const preview = await request(app)
      .post('/api/v1/templates/preview')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        config: {
          name: '80mm Slip',
          pageSize: 'THERMAL_80MM',
          footerText: 'Visit again!',
        },
      })
      .expect(200);

    const pdfBuf = Buffer.from(preview.body.data.pdfBase64, 'base64');
    assert.ok(pdfBuf.toString('utf8').startsWith('%PDF-1.4'));
  });

  it('validates uploaded PNG assets and rejects spoofed non-image files', async () => {
    const validPng = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x00]);
    const okRes = await request(app)
      .post('/api/v1/templates/assets')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .field('assetType', 'LOGO')
      .attach('file', validPng, 'logo.png')
      .expect(201);
    assert.equal(okRes.body.data.mimeType, 'image/png');

    await request(app)
      .post('/api/v1/templates/assets')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .field('assetType', 'LOGO')
      .attach('file', Buffer.from('not-an-image'), 'fake.png')
      .expect(400);
  });

  it('pushes offline template edits via sync/push and detects concurrent version conflicts', async () => {
    const tplId = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
    const push1 = await request(app)
      .post('/api/v1/sync/push')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        operations: [
          {
            operationId: 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
            entityType: 'template',
            action: 'CREATE',
            entityId: tplId,
            payload: { name: 'Offline Template', pageSize: 'A4', primaryColorHex: '#0B2545' },
          },
        ],
      })
      .expect(200);
    assert.equal(push1.body.data.results[0].status, 'APPLIED');

    // Stale baseVersion=0 update conflicts
    const push2 = await request(app)
      .post('/api/v1/sync/push')
      .set('Authorization', `Bearer ${tokenA}`)
      .set('X-Business-Id', 'biz-a')
      .send({
        operations: [
          {
            operationId: 'cccccccc-cccc-4ccc-8ccc-cccccccccccc',
            entityType: 'template',
            action: 'UPDATE',
            entityId: tplId,
            baseVersion: 99,
            payload: { name: 'Conflicting Edit' },
          },
        ],
      })
      .expect(200);
    assert.equal(push2.body.data.results[0].status, 'CONFLICT');
  });
});
