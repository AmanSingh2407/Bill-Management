const express = require('express');
const { z } = require('zod');
const authJwt = require('../../middleware/authJwt');
const validate = require('../../middleware/validate');
const service = require('./subscriptions.service');

const changePlanSchema = z.object({
  planCode: z.string().min(2).max(50),
  billingCycle: z.enum(['MONTHLY', 'YEARLY', 'LIFETIME']).default('MONTHLY'),
  couponCode: z.string().max(40).nullable().optional(),
  startTrial: z.boolean().optional(),
});

const plansRouter = express.Router();
/**
 * @swagger
 * tags:
 *   name: Subscriptions
 *   description: Backend-driven SaaS plans, entitlements, quotas, and subscription lifecycle
 */
plansRouter.get('/', async (_req, res, next) => {
  try {
    const plans = await service.listPlans();
    res.json({ success: true, data: plans });
  } catch (err) {
    next(err);
  }
});

const subscriptionsRouter = express.Router();
subscriptionsRouter.use(authJwt);

subscriptionsRouter.get('/current', async (req, res, next) => {
  try {
    const ctx = await service.getSubscriptionContext(req.user.id, req.headers['x-business-id'] || null);
    res.json({ success: true, data: ctx });
  } catch (err) {
    next(err);
  }
});

subscriptionsRouter.post('/subscribe', validate(changePlanSchema), async (req, res, next) => {
  try {
    const updated = await service.changeSubscriptionPlan(req.user.id, req.body);
    res.status(201).json({ success: true, data: updated });
  } catch (err) {
    next(err);
  }
});

subscriptionsRouter.post('/cancel', async (req, res, next) => {
  try {
    const updated = await service.cancelSubscription(req.user.id);
    res.json({ success: true, data: updated });
  } catch (err) {
    next(err);
  }
});

subscriptionsRouter.get('/history', async (req, res, next) => {
  try {
    const data = await service.listSubscriptionHistory(req.user.id);
    res.json({ success: true, data });
  } catch (err) {
    next(err);
  }
});

const entitlementsRouter = express.Router();
entitlementsRouter.use(authJwt);

entitlementsRouter.get('/', async (req, res, next) => {
  try {
    const ctx = await service.getSubscriptionContext(
      req.user.id,
      req.query.businessId || req.headers['x-business-id'] || null
    );
    res.json({ success: true, data: ctx });
  } catch (err) {
    next(err);
  }
});

const usageRouter = express.Router();
usageRouter.use(authJwt);

usageRouter.get('/', async (req, res, next) => {
  try {
    const ctx = await service.getSubscriptionContext(
      req.user.id,
      req.query.businessId || req.headers['x-business-id'] || null
    );
    res.json({ success: true, data: { usage: ctx.usage, limits: ctx.limits } });
  } catch (err) {
    next(err);
  }
});

module.exports = {
  plansRouter,
  subscriptionsRouter,
  entitlementsRouter,
  usageRouter,
};
