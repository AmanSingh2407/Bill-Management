const express = require('express');
const { v4: uuidv4 } = require('uuid');
const { z } = require('zod');
const db = require('../../config/db');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const { requireEntitlement } = require('../../middleware/entitlementGuard');
const validate = require('../../middleware/validate');
const { PERMISSIONS } = require('../../shared/permissions');
const { NotFoundError } = require('../../shared/errors');

const branchSchema = z.object({
  code: z.string().min(1).max(30),
  name: z.string().min(1).max(150),
  phone: z.string().max(20).nullable().optional(),
  addressLine1: z.string().max(255).nullable().optional(),
  city: z.string().max(100).nullable().optional(),
  stateName: z.string().max(100).nullable().optional(),
  stateCode: z.string().max(2).nullable().optional(),
  isHeadOffice: z.boolean().default(false),
});

const warehouseSchema = z.object({
  branchId: z.string().uuid().nullable().optional(),
  code: z.string().min(1).max(30),
  name: z.string().min(1).max(150),
  address: z.string().max(300).nullable().optional(),
  isPrimary: z.boolean().default(false),
});

const branchesRouter = express.Router();
branchesRouter.use(authJwt, tenantGuard);

/**
 * @swagger
 * tags:
 *   name: Branches
 *   description: Multi-branch organization units
 */

branchesRouter.get('/', requirePermission(PERMISSIONS.BUSINESS_READ), async (req, res, next) => {
  try {
    const rows = await db.query(
      'SELECT * FROM branches WHERE business_id = ? AND is_active = 1 ORDER BY is_head_office DESC, name ASC',
      [req.tenant.businessId]
    );
    res.json({ success: true, data: rows });
  } catch (err) {
    next(err);
  }
});

branchesRouter.post(
  '/',
  requirePermission(PERMISSIONS.BUSINESS_WRITE),
  requireEntitlement('branches.management'),
  validate(branchSchema),
  async (req, res, next) => {
    try {
      const b = req.body;
      const id = uuidv4();
      await db.query(
        `INSERT INTO branches (id, business_id, code, name, phone, address_line1, city, state_name, state_code, is_head_office)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          id,
          req.tenant.businessId,
          b.code.trim().toUpperCase(),
          b.name.trim(),
          b.phone || null,
          b.addressLine1 || null,
          b.city || null,
          b.stateName || null,
          b.stateCode || null,
          b.isHeadOffice ? 1 : 0,
        ]
      );
      res.status(201).json({ success: true, data: { id, ...b } });
    } catch (err) {
      next(err);
    }
  }
);

branchesRouter.delete('/:id', requirePermission(PERMISSIONS.BUSINESS_WRITE), async (req, res, next) => {
  try {
    const resDb = await db.query(
      'UPDATE branches SET is_active = 0 WHERE id = ? AND business_id = ?',
      [req.params.id, req.tenant.businessId]
    );
    if (!resDb.affectedRows) throw new NotFoundError('Branch not found');
    res.json({ success: true, data: { deleted: true, id: req.params.id } });
  } catch (err) {
    next(err);
  }
});

const warehousesRouter = express.Router();
warehousesRouter.use(authJwt, tenantGuard);

/**
 * @swagger
 * tags:
 *   name: Warehouses
 *   description: Multi-warehouse inventory locations
 */

warehousesRouter.get('/', requirePermission(PERMISSIONS.PRODUCTS_READ), async (req, res, next) => {
  try {
    const rows = await db.query(
      'SELECT * FROM warehouses WHERE business_id = ? AND is_active = 1 ORDER BY is_primary DESC, name ASC',
      [req.tenant.businessId]
    );
    res.json({ success: true, data: rows });
  } catch (err) {
    next(err);
  }
});

warehousesRouter.post(
  '/',
  requirePermission(PERMISSIONS.PRODUCTS_WRITE),
  requireEntitlement('warehouses.management'),
  validate(warehouseSchema),
  async (req, res, next) => {
    try {
      const b = req.body;
      const id = uuidv4();
      await db.query(
        'INSERT INTO warehouses (id, business_id, branch_id, code, name, address, is_primary) VALUES (?, ?, ?, ?, ?, ?, ?)',
        [id, req.tenant.businessId, b.branchId || null, b.code.trim().toUpperCase(), b.name.trim(), b.address || null, b.isPrimary ? 1 : 0]
      );
      res.status(201).json({ success: true, data: { id, ...b } });
    } catch (err) {
      next(err);
    }
  }
);

warehousesRouter.delete('/:id', requirePermission(PERMISSIONS.PRODUCTS_WRITE), async (req, res, next) => {
  try {
    const resDb = await db.query(
      'UPDATE warehouses SET is_active = 0 WHERE id = ? AND business_id = ?',
      [req.params.id, req.tenant.businessId]
    );
    if (!resDb.affectedRows) throw new NotFoundError('Warehouse not found');
    res.json({ success: true, data: { deleted: true, id: req.params.id } });
  } catch (err) {
    next(err);
  }
});

module.exports = { branchesRouter, warehousesRouter };
