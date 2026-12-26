const express = require('express');
const { z } = require('zod');
const { v4: uuidv4 } = require('uuid');
const db = require('../../config/db');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const validate = require('../../middleware/validate');
const { PERMISSIONS } = require('../../shared/permissions');
const { ConflictError, NotFoundError } = require('../../shared/errors');

const categorySchema = z.object({
  id: z.string().uuid().optional(),
  name: z.string().trim().min(1).max(120),
  description: z.string().trim().max(255).nullable().optional(),
  parentId: z.string().uuid().nullable().optional(),
});

const router = express.Router();
router.use(authJwt, tenantGuard);

/**
 * @swagger
 * tags:
 *   name: Categories
 *   description: Business-specific product and service categories
 */

router.get('/', requirePermission(PERMISSIONS.PRODUCTS_READ), async (req, res, next) => {
  try {
    const search = (req.query.search || '').trim();
    const includeInactive = req.query.includeInactive === 'true';
    const where = ['c.business_id = ?'];
    const params = [req.tenant.businessId];
    if (!includeInactive) where.push('c.is_active = 1');
    if (search) {
      where.push('c.name LIKE ?');
      params.push(`%${search}%`);
    }
    const rows = await db.query(
      `SELECT c.*, COUNT(p.id) AS product_count
       FROM product_categories c
       LEFT JOIN products p ON p.category_id = c.id AND p.business_id = c.business_id AND p.is_active = 1
       WHERE ${where.join(' AND ')}
       GROUP BY c.id
       ORDER BY c.name ASC`,
      params
    );
    res.json({
      success: true,
      data: rows.map((r) => ({
        id: r.id,
        businessId: r.business_id,
        name: r.name,
        description: r.description,
        parentId: r.parent_id,
        isActive: Boolean(r.is_active),
        version: Number(r.version || 1),
        productCount: Number(r.product_count || 0),
        createdAt: r.created_at,
        updatedAt: r.updated_at,
      })),
    });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/',
  requirePermission(PERMISSIONS.PRODUCTS_WRITE),
  validate(categorySchema),
  async (req, res, next) => {
    try {
      const { id, name, description, parentId } = req.body;
      const existing = await db.query(
        'SELECT id FROM product_categories WHERE business_id = ? AND LOWER(name) = LOWER(?) LIMIT 1',
        [req.tenant.businessId, name]
      );
      if (existing.length > 0) {
        throw new ConflictError(`Category "${name}" already exists`);
      }
      const catId = id || uuidv4();
      await db.query(
        `INSERT INTO product_categories (id, business_id, name, description, parent_id)
         VALUES (?, ?, ?, ?, ?)`,
        [catId, req.tenant.businessId, name, description || null, parentId || null]
      );
      const rows = await db.query('SELECT * FROM product_categories WHERE id = ?', [catId]);
      const r = rows[0];
      res.status(201).json({
        success: true,
        data: {
          id: r.id,
          businessId: r.business_id,
          name: r.name,
          description: r.description,
          parentId: r.parent_id,
          isActive: Boolean(r.is_active),
          version: Number(r.version || 1),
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
  validate(categorySchema.partial()),
  async (req, res, next) => {
    try {
      const rows = await db.query(
        'SELECT * FROM product_categories WHERE id = ? AND business_id = ? LIMIT 1',
        [req.params.id, req.tenant.businessId]
      );
      if (!rows[0]) throw new NotFoundError('Category not found');

      const fields = [];
      const params = [];
      if (req.body.name !== undefined) {
        fields.push('name = ?');
        params.push(req.body.name);
      }
      if (req.body.description !== undefined) {
        fields.push('description = ?');
        params.push(req.body.description);
      }
      if (req.body.parentId !== undefined) {
        fields.push('parent_id = ?');
        params.push(req.body.parentId);
      }
      fields.push('version = version + 1');
      params.push(req.params.id, req.tenant.businessId);

      await db.query(
        `UPDATE product_categories SET ${fields.join(', ')} WHERE id = ? AND business_id = ?`,
        params
      );
      const updated = await db.query('SELECT * FROM product_categories WHERE id = ?', [req.params.id]);
      const r = updated[0];
      res.json({
        success: true,
        data: {
          id: r.id,
          businessId: r.business_id,
          name: r.name,
          description: r.description,
          parentId: r.parent_id,
          isActive: Boolean(r.is_active),
          version: Number(r.version || 1),
        },
      });
    } catch (err) {
      next(err);
    }
  }
);

router.delete('/:id', requirePermission(PERMISSIONS.PRODUCTS_WRITE), async (req, res, next) => {
  try {
    const rows = await db.query(
      'SELECT id FROM product_categories WHERE id = ? AND business_id = ? LIMIT 1',
      [req.params.id, req.tenant.businessId]
    );
    if (!rows[0]) throw new NotFoundError('Category not found');

    await db.query(
      'UPDATE product_categories SET is_active = 0, deleted_at = NOW(3), version = version + 1 WHERE id = ? AND business_id = ?',
      [req.params.id, req.tenant.businessId]
    );
    res.json({ success: true, data: { deactivated: true, id: req.params.id } });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
