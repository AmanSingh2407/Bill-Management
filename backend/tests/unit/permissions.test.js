const { describe, it } = require('node:test');
const assert = require('node:assert/strict');
const { PERMISSIONS, getDefaultPermissionsForRole } = require('../../src/shared/permissions');
const { createTenantGuard, requirePermission } = require('../../src/middleware/tenantGuard');

describe('RBAC and multi-tenant isolation guards', () => {
  it('restricts SALESPERSON from financial reports and settings write', () => {
    const perms = getDefaultPermissionsForRole('SALESPERSON');
    assert.ok(perms.includes(PERMISSIONS.INVOICES_CREATE));
    assert.equal(perms.includes(PERMISSIONS.REPORTS_FINANCIAL), false);
    assert.equal(perms.includes(PERMISSIONS.SETTINGS_WRITE), false);
    assert.equal(perms.includes(PERMISSIONS.MEMBERS_MANAGE), false);
  });

  it('rejects access when user is not an active member of the requested business', async () => {
    const guard = createTenantGuard(async () => null);
    const req = { baseUrl: '/api/v1/businesses', params: { id: 'biz-999' }, headers: {}, user: { id: 'user-1' } };
    let capturedErr = null;
    await guard(req, {}, (err) => {
      capturedErr = err;
    });
    assert.ok(capturedErr);
    assert.equal(capturedErr.statusCode, 403);
    assert.equal(capturedErr.code, 'TENANT_ACCESS_DENIED');
  });

  it('blocks SALESPERSON on requirePermission(SETTINGS_WRITE)', async () => {
    const guard = createTenantGuard(async (businessId, userId) => ({
      id: 'mem-1',
      business_id: businessId,
      user_id: userId,
      role: 'SALESPERSON',
      permissions_json: null,
      status: 'ACTIVE',
      business_active: 1,
    }));

    const req = { baseUrl: '/api/v1/businesses', params: { id: 'biz-1' }, headers: {}, user: { id: 'user-2' } };
    await guard(req, {}, () => {});

    let permErr = null;
    requirePermission(PERMISSIONS.SETTINGS_WRITE)(req, {}, (err) => {
      permErr = err;
    });
    assert.ok(permErr);
    assert.equal(permErr.statusCode, 403);
    assert.equal(permErr.code, 'INSUFFICIENT_PERMISSIONS');
  });
});
