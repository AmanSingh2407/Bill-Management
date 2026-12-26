const express = require('express');
const { z } = require('zod');
const { v4: uuidv4 } = require('uuid');
const db = require('../../config/db');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const validate = require('../../middleware/validate');
const { PERMISSIONS } = require('../../shared/permissions');
const { ConflictError, ForbiddenError, NotFoundError } = require('../../shared/errors');

const unitSchema = z.object({
  id: z.string().uuid().optional(),
  code: z.string().trim().min(1).max(20),
  name: z.string().trim().min(1).max(80),
});

const router = express.Router();
router.use(authJwt, tenantGuard);

/**
 * @swagger
 * tags:
 *   name: Units
 *   description: System and business-specific measurement units
 */

router.get('/', requirePermission(PERMISSIONS.PRODUCTS_READ), async (req, res, next) => {
  try {
    const rows = await db.query(
      `SELECT * FROM units
       WHERE (business_id IS NULL OR business_id = ?) AND is_active = 1
       ORDER BY is_system DESC, code ASC`,
      [req.tenant.businessId]
    );
    res.json({
      success: true,
      data: rows.map((r) => ({
        id: r.id,
        businessId: r.business_id,
        code: r.code,
        name: r.name,
        isSystem: Boolean(r.is_system),
        isActive: Boolean(r.is_active),
        version: Number(r.version || 1),
      })),
    });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/',
  requirePermission(PERMISSIONS.PRODUCTS_WRITE),
  validate(unitSchema),
  async (req, res, next) => {
    try {
      const code = req.body.code.toUpperCase();
      const dup = await db.query(
        'SELECT id FROM units WHERE (business_id = ? OR business_id IS NULL) AND UPPER(code) = ? AND is_active = 1 LIMIT 1',
        [req.tenant.businessId, code]
      );
      if (dup.length > 0) {
        throw new ConflictError(`Unit code "${code}" already exists`);
      }

      const unitId = req.body.id || uuidv4();
      await db.query(
        'INSERT INTO units (id, business_id, code, name, is_system) VALUES (?, ?, ?, ?, 0)',
        [unitId, req.tenant.businessId, code, req.body.name]
      );
      res.status(201).json({
        success: true,
        data: {
          id: unitId,
          businessId: req.tenant.businessId,
          code,
          name: req.body.name,
          isSystem: false,
          isActive: true,
          version: 1,
        },
      });
    } catch (err) {
      next(err);
    }
  }
);

router.put(
  '/:id',
  requirePermission(PERMISSIONS.PRODUCTS_WRITE),
  validate(unitSchema.partial()),
  async (req, res, next) => {
    try {
      const rows = await db.query('SELECT * FROM units WHERE id = ? LIMIT 1', [req.params.id]);
      const unit = rows[0];
      if (!unit) throw new NotFoundError('Unit not found');
      if (unit.is_system || unit.business_id !== req.tenant.businessId) {
        throw new ForbiddenError('System or other-business units cannot be modified');
      }

      const code = req.body.code ? req.body.code.toUpperCase() : unit.code;
      const name = req.body.name || unit.name;
      await db.query(
        'UPDATE units SET code = ?, name = ?, version = version + 1 WHERE id = ? AND business_id = ?',
        [code, name, req.params.id, req.tenant.businessId]
      );
      res.json({
        success: true,
        data: {
          id: req.params.id,
          businessId: req.tenant.businessId,
          code,
          name,
          isSystem: false,
          isActive: true,
          version: Number(unit.version || 1) + 1,
        },
      });
    } catch (err) {
      next(err);
    }
  }
);

router.delete('/:id', requirePermission(PERMISSIONS.PRODUCTS_WRITE), async (req, res, next) => {
  try {
    const rows = await db.query('SELECT * FROM units WHERE id = ? LIMIT 1', [req.params.id]);
    const unit = rows[0];
    if (!unit) throw new NotFoundError('Unit not found');
    if (unit.is_system || unit.business_id !== req.tenant.businessId) {
      throw new ForbiddenError('System units cannot be deleted');
    }

    await db.query(
      'UPDATE units SET is_active = 0, deleted_at = NOW(3), version = version + 1 WHERE id = ? AND business_id = ?',
      [req.params.id, req.tenant.businessId]
    );
    res.json({ success: true, data: { deactivated: true, id: req.params.id } });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
