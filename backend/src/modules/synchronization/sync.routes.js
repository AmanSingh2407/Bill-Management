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
      entityType: z.enum(['customer', 'product', 'category', 'unit']),
      action: z.enum(['CREATE', 'UPDATE', 'DELETE']),
      entityId: z.string().uuid(),
      baseVersion: z.number().int().min(1).optional(),
      payload: z.record(z.any()).optional(),
    })
  ),
});

const resolveSchema = z.object({
  resolution: z.enum(['KEEP_LOCAL', 'USE_CLOUD']),
});

const router = express.Router();

/**
 * @swagger
 * tags:
 *   name: Synchronization
 *   description: Offline-first delta sync, idempotent push, and conflict resolution
 */

router.get('/health', (_req, res) => {
  res.json({ success: true, data: { reachable: true, serverTime: new Date().toISOString() } });
});

router.use(authJwt, tenantGuard);

router.post('/push', validate(pushSchema), async (req, res, next) => {
  try {
    const result = await syncService.pushOperations(req.tenant.businessId, req.user.id, req.body, req.ip);
    res.json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
});

router.get('/pull', async (req, res, next) => {
  try {
    const result = await syncService.pullChanges(req.tenant.businessId, req.query.since);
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
