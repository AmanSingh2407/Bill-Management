const { describe, it, beforeEach } = require('node:test');
const assert = require('node:assert/strict');
const request = require('supertest');
const createApp = require('../../src/app');
const db = require('../../src/config/db');

function createInMemoryPool() {
  const state = {
    users: [],
    sessions: [],
    devices: [],
    otps: [],
    subscriptions: [],
    subscription_plans: [{ id: 'plan-free', code: 'FREE' }],
    businesses: [],
    business_members: [],
    business_gst_details: [],
    business_settings: [],
    invoice_sequences: [],
    audit_logs: [],
  };

  async function execute(sql, params = []) {
    const norm = sql.replace(/\s+/g, ' ').trim();

    if (norm.startsWith('SELECT id FROM users WHERE email = ?')) {
      const found = state.users.filter((u) => u.email === params[0]);
      return [found];
    }
    if (norm.startsWith('SELECT id FROM users WHERE phone = ?')) {
      const found = state.users.filter((u) => u.phone === params[0]);
      return [found];
    }
    if (norm.startsWith('INSERT INTO users')) {
      state.users.push({
        id: params[0],
        full_name: params[1],
        email: params[2],
        phone: params[3],
        password_hash: params[4],
        is_email_verified: 0,
        is_phone_verified: 0,
        avatar_url: null,
        is_active: 1,
        last_login_at: new Date(),
        created_at: new Date(),
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith("SELECT id FROM subscription_plans WHERE code = 'FREE'")) {
      return [state.subscription_plans];
    }
    if (norm.startsWith('INSERT INTO subscriptions')) {
      state.subscriptions.push({ id: params[0], user_id: params[1], plan_id: params[2] });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT * FROM users WHERE id = ?')) {
      return [state.users.filter((u) => u.id === params[0])];
    }
    if (norm.startsWith('SELECT * FROM users WHERE (email = ? OR phone = ?)')) {
      return [state.users.filter((u) => u.email === params[0] || u.phone === params[1])];
    }
    if (norm.startsWith('UPDATE users SET last_login_at')) {
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO user_sessions')) {
      state.sessions.push({
        id: params[0],
        user_id: params[1],
        device_id: params[2],
        token_family_id: params[3],
        refresh_token_hash: params[4],
        ip_address: params[5],
        user_agent: params[6],
        expires_at: params[7],
        revoked_at: null,
        revoked_reason: null,
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('SELECT * FROM user_sessions WHERE id = ?')) {
      return [state.sessions.filter((s) => s.id === params[0])];
    }
    if (norm.startsWith("UPDATE user_sessions SET revoked_at = NOW(3), revoked_reason = 'ROTATED'")) {
      const s = state.sessions.find((row) => row.id === params[0]);
      if (s) {
        s.revoked_at = new Date();
        s.revoked_reason = 'ROTATED';
      }
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith("UPDATE user_sessions SET revoked_at = NOW(3), revoked_reason = 'TOKEN_REUSE_DETECTED'")) {
      for (const s of state.sessions) {
        if (s.token_family_id === params[0] && !s.revoked_at) {
          s.revoked_at = new Date();
          s.revoked_reason = 'TOKEN_REUSE_DETECTED';
        }
      }
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO businesses')) {
      state.businesses.push({
        id: params[0],
        owner_id: params[1],
        name: params[2],
        legal_name: params[3],
        category: params[4],
        email: params[5],
        phone: params[6],
        website: params[7],
        address_line1: params[8],
        address_line2: params[9],
        city: params[10],
        state_name: params[11],
        state_code: params[12],
        pincode: params[13],
        country: params[14],
        currency_code: params[15],
        financial_year_start_month: params[16],
        is_active: 1,
        version: 1,
        created_at: new Date(),
        updated_at: new Date(),
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO business_members')) {
      state.business_members.push({
        id: params[0],
        business_id: params[1],
        user_id: params[2],
        role: params[3],
        permissions_json: params[4],
        status: 'ACTIVE',
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO business_gst_details')) {
      state.business_gst_details.push({
        id: params[0],
        business_id: params[1],
        is_gst_enabled: params[2],
        gstin: params[3],
        pan: params[4],
        state_code: params[5],
        registration_type: params[6],
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO business_settings')) {
      state.business_settings.push({
        id: params[0],
        business_id: params[1],
        invoice_prefix: params[2],
        bank_name: params[3],
        bank_account_number: params[4],
        bank_ifsc: params[5],
        bank_branch: params[6],
        upi_id: params[7],
      });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO invoice_sequences')) {
      state.invoice_sequences.push({ id: params[0], business_id: params[1] });
      return [{ affectedRows: 1 }];
    }
    if (norm.startsWith('INSERT INTO audit_logs')) {
      state.audit_logs.push({ id: params[0], business_id: params[1], action: params[3] });
      return [{ affectedRows: 1 }];
    }
    if (norm.includes('FROM business_members bm INNER JOIN businesses b ON b.id = bm.business_id WHERE bm.business_id = ? AND bm.user_id = ?')) {
      const m = state.business_members.find((row) => row.business_id === params[0] && row.user_id === params[1]);
      if (!m) return [[]];
      const b = state.businesses.find((row) => row.id === m.business_id);
      return [[{ ...m, business_active: b ? b.is_active : 0 }]];
    }
    if (norm.includes('FROM business_members bm INNER JOIN businesses b ON b.id = bm.business_id') && norm.includes('WHERE bm.user_id = ?')) {
      const rows = state.business_members
        .filter((m) => m.user_id === params[0] && m.status === 'ACTIVE')
        .map((m) => {
          const b = state.businesses.find((row) => row.id === m.business_id);
          const g = state.business_gst_details.find((row) => row.business_id === m.business_id) || {};
          const s = state.business_settings.find((row) => row.business_id === m.business_id) || {};
          return { ...b, role: m.role, permissions_json: m.permissions_json, is_gst_enabled: g.is_gst_enabled, gstin: g.gstin, invoice_prefix: s.invoice_prefix };
        });
      return [rows];
    }
    if (norm.includes('FROM businesses b LEFT JOIN business_gst_details g')) {
      const b = state.businesses.find((row) => row.id === params[0]);
      if (!b) return [[]];
      const g = state.business_gst_details.find((row) => row.business_id === b.id) || {};
      const s = state.business_settings.find((row) => row.business_id === b.id) || {};
      return [[{ ...b, ...g, ...s, id: b.id, gst_state_code: g.state_code }]];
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

describe('Auth & Multi-Business API integration', () => {
  let app;

  beforeEach(() => {
    db.setPool(createInMemoryPool());
    app = createApp();
  });

  it('responds ok on health and sync reachability endpoints', async () => {
    const h = await request(app).get('/api/v1/health');
    assert.equal(h.status, 200);
    assert.equal(h.body.data.status, 'ok');

    const sh = await request(app).get('/api/v1/sync/health');
    assert.equal(sh.status, 200);
    assert.equal(sh.body.data.reachable, true);
  });

  it('registers, rotates refresh tokens, and revokes family on token reuse', async () => {
    const reg = await request(app).post('/api/v1/auth/register').send({
      fullName: 'Aarav Sharma',
      email: 'aarav@example.com',
      password: 'Password123!',
    });
    assert.equal(reg.status, 201);
    const firstRefresh = reg.body.data.tokens.refreshToken;
    assert.ok(reg.body.data.tokens.accessToken);

    const rotated = await request(app).post('/api/v1/auth/refresh').send({
      refreshToken: firstRefresh,
    });
    assert.equal(rotated.status, 200);
    const secondRefresh = rotated.body.data.tokens.refreshToken;
    assert.notEqual(secondRefresh, firstRefresh);

    // Replaying the already-rotated first refresh token must trigger family revocation.
    const replay = await request(app).post('/api/v1/auth/refresh').send({
      refreshToken: firstRefresh,
    });
    assert.equal(replay.status, 401);
    assert.equal(replay.body.error.code, 'TOKEN_REUSE_DETECTED');

    // Subsequent use of secondRefresh from the compromised family must also fail.
    const afterRevoke = await request(app).post('/api/v1/auth/refresh').send({
      refreshToken: secondRefresh,
    });
    assert.equal(afterRevoke.status, 401);
  });

  it('enforces multi-business tenant isolation between separate users', async () => {
    const userA = await request(app).post('/api/v1/auth/register').send({
      fullName: 'Owner A',
      email: 'ownera@example.com',
      password: 'Password123!',
    });
    const tokenA = userA.body.data.tokens.accessToken;

    const userB = await request(app).post('/api/v1/auth/register').send({
      fullName: 'Owner B',
      email: 'ownerb@example.com',
      password: 'Password123!',
    });
    const tokenB = userB.body.data.tokens.accessToken;

    const createdBiz = await request(app)
      .post('/api/v1/businesses')
      .set('Authorization', `Bearer ${tokenA}`)
      .send({
        name: 'Alpha Retail Mart',
        category: 'RETAIL',
        isGstEnabled: true,
        gstin: '27AAPFU0939F1ZV',
        registrationType: 'REGULAR',
      });
    assert.equal(createdBiz.status, 201);
    const bizId = createdBiz.body.data.id;
    assert.equal(createdBiz.body.data.gst.stateCode, '27');

    // User A can list and switch to their business.
    const listA = await request(app)
      .get('/api/v1/businesses')
      .set('Authorization', `Bearer ${tokenA}`);
    assert.equal(listA.status, 200);
    assert.equal(listA.body.data.length, 1);

    // User B cannot access User A's business even with the exact business UUID.
    const forbiddenB = await request(app)
      .get(`/api/v1/businesses/${bizId}`)
      .set('Authorization', `Bearer ${tokenB}`);
    assert.equal(forbiddenB.status, 403);
    assert.equal(forbiddenB.body.error.code, 'TENANT_ACCESS_DENIED');
  });
});
