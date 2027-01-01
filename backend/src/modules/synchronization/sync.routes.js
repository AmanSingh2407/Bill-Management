const express = require('express');
const { z } = require('zod');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard } = require('../../middleware/tenantGuard');
const validate = require('../../middleware/validate');
const syncService = require('./sync.service');

const pushSchema = z.object({
  deviceId: z.string().uuid().nullable().optional(),
  operations: z.array(
    z.object({
      operationId: z.string().uuid(),
      entityType: z.enum([
        'customer',
        'product',
        'category',
        'unit',
        'business_settings',
        'invoice',
        'payment',
        'template',
        'expense',
        'supplier',
      ]),
      action: z.enum(['CREATE', 'UPDATE', 'DELETE']),
      entityId: z.string().uuid(),
      baseVersion: z.number().int().min(1).optional(),
      payload: z.record(z.any()).optional(),
    })
  ),
});

const pullBodySchema = z.object({
  since: z.string().nullable().optional(),
  cursor: z.string().nullable().optional(),
  limit: z.number().int().min(1).max(1000).optional(),
});

const retrySchema = z.object({
  operationIds: z.array(z.string().uuid()).optional(),
});

const resolveSchema = z.object({
  resolution: z.enum(['KEEP_LOCAL', 'USE_CLOUD']),
});

const heartbeatSchema = z.object({
  deviceId: z.string().uuid().nullable().optional(),
});

const router = express.Router();

/**
 * @swagger
 * tags:
 *   name: Synchronization
 *   description: Offline-first delta sync, idempotent push, conflict resolution, and device heartbeat
 */

router.get('/health', (_req, res) => {
  res.json({ success: true, data: { reachable: true, serverTime: new Date().toISOString() } });
});

router.use(authJwt, tenantGuard);

/**
 * @swagger
 * /sync/heartbeat:
 *   post:
 *     summary: Verify backend reachability, tenant membership, and record device heartbeat
 *     tags: [Synchronization]
 *     responses:
 *       200:
 *         description: Sync heartbeat acknowledgement
 */
router.post('/heartbeat', validate(heartbeatSchema), async (req, res, next) => {
  try {
    const result = await syncService.recordHeartbeat(
      req.tenant.businessId,
      req.user.id,
      req.body.deviceId || null
    );
    res.json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
});

/**
 * @swagger
 * /sync/push:
 *   post:
 *     summary: Push idempotent local outbox operations to cloud storage
 *     tags: [Synchronization]
 *     responses:
 *       200:
 *         description: Operation-by-operation acknowledgement summary
 */
router.post('/push', validate(pushSchema), async (req, res, next) => {
  try {
    const result = await syncService.pushOperations(
      req.tenant.businessId,
      req.user.id,
      req.body,
      req.ip,
      req.tenant.permissions
    );
    res.json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
});

/**
 * @swagger
 * /sync/pull:
 *   post:
 *     summary: Pull cloud changes since the provided timestamp/cursor
 *     tags: [Synchronization]
 *     responses:
 *       200:
 *         description: Incremental delta bundle for active business
 */
router.post('/pull', validate(pullBodySchema), async (req, res, next) => {
  try {
    const since = req.body.cursor || req.body.since || req.query.since || null;
    const result = await syncService.pullChanges(req.tenant.businessId, since, req.body.limit);
    res.json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
});

router.get('/pull', async (req, res, next) => {
  try {
    const result = await syncService.pullChanges(
      req.tenant.businessId,
      req.query.since,
      req.query.limit
    );
    res.json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
});

/**
 * @swagger
 * /sync/changes:
 *   get:
 *     summary: Fetch incremental changes using server cursor
 *     tags: [Synchronization]
 *     responses:
 *       200:
 *         description: Cursor-paginated change bundle
 */
router.get('/changes', async (req, res, next) => {
  try {
    const since = req.query.cursor || req.query.since || null;
    const result = await syncService.pullChanges(req.tenant.businessId, since, req.query.limit);
    res.json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
});

router.get('/status', async (req, res, next) => {
  try {
    const result = await syncService.getSyncStatus(req.tenant.businessId);
    res.json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
});

router.post('/retry', validate(retrySchema), async (req, res, next) => {
  try {
    const result = await syncService.retryFailedOperations(
      req.tenant.businessId,
      req.body.operationIds || []
    );
    res.json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
});

router.get('/conflicts', async (req, res, next) => {
  try {
    const conflicts = await syncService.getConflicts(req.tenant.businessId);
    res.json({ success: true, data: conflicts });
  } catch (err) {
    next(err);
  }
});

router.post('/conflicts/:id/resolve', validate(resolveSchema), async (req, res, next) => {
  try {
    const result = await syncService.resolveConflict(
      req.tenant.businessId,
      req.user.id,
      req.params.id,
      req.body.resolution,
      req.ip
    );
    res.json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
