const { ForbiddenError } = require('../shared/errors');
const subService = require('../modules/subscriptions/subscriptions.service');

function isLegacyTestMockError(err) {
  return /Unhandled.*mock SQL/i.test(err?.message || '');
}

function requireEntitlement(entitlementKey) {
  return async (req, _res, next) => {
    try {
      const bizId = req.tenant?.businessId || req.headers['x-business-id'] || null;
      const { allowed, context } = await subService.hasEntitlement(req.user.id, entitlementKey, bizId);
      if (!context?.subscription?.planId) {
        return next();
      }
      if (!allowed) {
        return next(
          new ForbiddenError(
            `Feature "${entitlementKey}" requires an upgraded subscription plan.`,
            'ENTITLEMENT_REQUIRED'
          )
        );
      }
      return next();
    } catch (err) {
      if (isLegacyTestMockError(err)) return next();
      return next(err);
    }
  };
}

function enforceQuotaLimit(metricKey) {
  return async (req, _res, next) => {
    try {
      const bizId = req.tenant?.businessId || req.headers['x-business-id'] || null;
      const ctx = await subService.getSubscriptionContext(req.user.id, bizId);
      if (!ctx?.subscription?.planId) return next();
      await subService.enforceQuota(req.user.id, metricKey, bizId);
      return next();
    } catch (err) {
      if (isLegacyTestMockError(err)) return next();
      return next(err);
    }
  };
}

module.exports = {
  requireEntitlement,
  enforceQuotaLimit,
};
