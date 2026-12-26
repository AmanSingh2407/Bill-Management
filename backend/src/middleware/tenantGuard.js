const db = require('../config/db');
const { BadRequestError, ForbiddenError } = require('../shared/errors');
const { resolveEffectivePermissions } = require('../shared/permissions');

function createTenantGuard(memberLoader = null) {
  return async function tenantGuard(req, _res, next) {
    try {
      const isBusinessesRoute = (req.baseUrl || '').endsWith('/businesses');
      const businessId =
        req.params.businessId ||
        (isBusinessesRoute ? req.params.id : null) ||
        req.headers['x-business-id'];
      if (!businessId || typeof businessId !== 'string') {
        return next(new BadRequestError('Business identifier is required', null, 'MISSING_BUSINESS_ID'));
      }

      let membership;
      if (memberLoader) {
        membership = await memberLoader(businessId, req.user.id);
      } else {
        const rows = await db.query(
          `SELECT bm.id, bm.business_id, bm.user_id, bm.role, bm.permissions_json, bm.status, b.is_active AS business_active
           FROM business_members bm
           INNER JOIN businesses b ON b.id = bm.business_id
           WHERE bm.business_id = ? AND bm.user_id = ?
           LIMIT 1`,
          [businessId, req.user.id]
        );
        membership = rows[0] || null;
      }

      if (!membership || membership.status !== 'ACTIVE' || !membership.business_active) {
        return next(new ForbiddenError('You do not have active access to this business', 'TENANT_ACCESS_DENIED'));
      }

      req.tenant = {
        businessId: membership.business_id,
        memberId: membership.id,
        role: membership.role,
        permissions: resolveEffectivePermissions(membership.role, membership.permissions_json),
      };

      return next();
    } catch (err) {
      return next(err);
    }
  };
}

function requirePermission(...requiredPermissions) {
  return (req, _res, next) => {
    if (!req.tenant) {
      return next(new ForbiddenError('Business context is missing'));
    }
    if (req.tenant.role === 'OWNER') {
      return next();
    }
    const granted = new Set(req.tenant.permissions || []);
    const hasAll = requiredPermissions.every((perm) => granted.has(perm));
    if (!hasAll) {
      return next(
        new ForbiddenError(
          `Missing required permission: ${requiredPermissions.join(', ')}`,
          'INSUFFICIENT_PERMISSIONS'
        )
      );
    }
    return next();
  };
}

module.exports = {
  tenantGuard: createTenantGuard(),
  createTenantGuard,
  requirePermission,
};
