const express = require('express');
const { v4: uuidv4 } = require('uuid');
const { z } = require('zod');
const db = require('../../config/db');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const { requireEntitlement } = require('../../middleware/entitlementGuard');
const validate = require('../../middleware/validate');
const { PERMISSIONS } = require('../../shared/permissions');
const { writeAuditLog } = require('../../shared/audit');
const { NotFoundError, BadRequestError, ConflictError } = require('../../shared/errors');

const adjustSchema = z.object({
  productId: z.string().uuid(),
  variantId: z.string().uuid().nullable().optional(),
  batchId: z.string().uuid().nullable().optional(),
  warehouseId: z.string().uuid().nullable().optional(),
  branchId: z.string().uuid().nullable().optional(),
  movementType: z.enum([
    'OPENING',
    'PURCHASE_IN',
    'SALE_OUT',
    'RETURN_IN',
    'RETURN_OUT',
    'ADJUSTMENT_IN',
    'ADJUSTMENT_OUT',
    'DAMAGED',
    'EXPIRED',
    'LOST',
    'AUDIT',
  ]),
  quantity: z.number().positive(),
  idempotencyKey: z.string().max(80).nullable().optional(),
  notes: z.string().max(400).nullable().optional(),
});

const batchSchema = z.object({
  productId: z.string().uuid(),
  warehouseId: z.string().uuid().nullable().optional(),
  batchNumber: z.string().min(1).max(80),
  mfgDate: z.string().max(10).nullable().optional(),
  expiryDate: z.string().max(10).nullable().optional(),
  quantity: z.number().nonnegative(),
  purchasePricePaise: z.number().int().min(0).default(0),
  sellingPricePaise: z.number().int().min(0).default(0),
  mrpPaise: z.number().int().min(0).nullable().optional(),
});

const serialSchema = z.object({
  productId: z.string().uuid(),
  serialCode: z.string().min(1).max(120),
  imeiCode: z.string().max(60).nullable().optional(),
  warrantyMonths: z.number().int().min(0).max(120).default(12),
});

const variantSchema = z.object({
  productId: z.string().uuid(),
  sku: z.string().max(80).nullable().optional(),
  barcode: z.string().max(128).nullable().optional(),
  sizeLabel: z.string().max(40).nullable().optional(),
  colorLabel: z.string().max(40).nullable().optional(),
  materialLabel: z.string().max(60).nullable().optional(),
  purchasePricePaise: z.number().int().min(0).default(0),
  sellingPricePaise: z.number().int().min(0).default(0),
  mrpPaise: z.number().int().min(0).nullable().optional(),
  stockQty: z.number().nonnegative().default(0),
});

const transferSchema = z.object({
  productId: z.string().uuid(),
  fromWarehouseId: z.string().uuid(),
  toWarehouseId: z.string().uuid(),
  quantity: z.number().positive(),
  notes: z.string().max(300).nullable().optional(),
});

const OUT_TYPES = new Set(['SALE_OUT', 'RETURN_OUT', 'ADJUSTMENT_OUT', 'TRANSFER_OUT', 'DAMAGED', 'EXPIRED', 'LOST']);

const router = express.Router();
router.use(authJwt, tenantGuard);

/**
 * @swagger
 * tags:
 *   name: Inventory
 *   description: Stock movements ledger, batches (FEFO), serial/IMEI tracking, and variants
 */

router.get('/summary', requirePermission(PERMISSIONS.PRODUCTS_READ), async (req, res, next) => {
  try {
    const [totals] = await db.query(
      `SELECT
         COUNT(*) AS total_products,
         SUM(CASE WHEN stock_qty <= min_stock_alert AND stock_qty > 0 THEN 1 ELSE 0 END) AS low_stock_count,
         SUM(CASE WHEN stock_qty <= 0 THEN 1 ELSE 0 END) AS out_of_stock_count,
         COALESCE(SUM(stock_qty * purchase_price_paise), 0) AS valuation_cost_paise,
         COALESCE(SUM(stock_qty * selling_price_paise), 0) AS valuation_retail_paise
       FROM products
       WHERE business_id = ? AND deleted_at IS NULL AND is_active = 1 AND item_type = 'PRODUCT'`,
      [req.tenant.businessId]
    );
    const [expiring] = await db.query(
      `SELECT COUNT(*) AS expiring_soon
       FROM stock_batches
       WHERE business_id = ? AND quantity > 0 AND expiry_date IS NOT NULL
         AND expiry_date <= DATE_ADD(CURDATE(), INTERVAL 30 DAY)`,
      [req.tenant.businessId]
    );
    res.json({
      success: true,
      data: {
        totalProducts: Number(totals?.total_products || 0),
        lowStockCount: Number(totals?.low_stock_count || 0),
        outOfStockCount: Number(totals?.out_of_stock_count || 0),
        expiringSoonCount: Number(expiring?.expiring_soon || 0),
        valuationCostPaise: Number(totals?.valuation_cost_paise || 0),
        valuationRetailPaise: Number(totals?.valuation_retail_paise || 0),
      },
    });
  } catch (err) {
    next(err);
  }
});

router.get('/low-stock', requirePermission(PERMISSIONS.PRODUCTS_READ), async (req, res, next) => {
  try {
    const rows = await db.query(
      `SELECT id, name, sku, stock_qty, min_stock_alert, selling_price_paise, purchase_price_paise
       FROM products
       WHERE business_id = ? AND deleted_at IS NULL AND is_active = 1 AND item_type = 'PRODUCT'
         AND stock_qty <= min_stock_alert
       ORDER BY stock_qty ASC LIMIT 200`,
      [req.tenant.businessId]
    );
    res.json({
      success: true,
      data: rows.map((r) => ({
        id: r.id,
        name: r.name,
        sku: r.sku,
        stockQuantity: Number(r.stock_qty || 0),
        minimumStock: Number(r.min_stock_alert || 0),
        sellingPricePaise: Number(r.selling_price_paise || 0),
        purchasePricePaise: Number(r.purchase_price_paise || 0),
      })),
    });
  } catch (err) {
    next(err);
  }
});

router.get('/movements', requirePermission(PERMISSIONS.PRODUCTS_READ), async (req, res, next) => {
  try {
    const { productId } = req.query;
    let where = 'WHERE sm.business_id = ?';
    const params = [req.tenant.businessId];
    if (productId) {
      where += ' AND sm.product_id = ?';
      params.push(productId);
    }
    const rows = await db.query(
      `SELECT sm.*, p.name AS product_name, p.sku
       FROM stock_movements sm
       JOIN products p ON p.id = sm.product_id
       ${where}
       ORDER BY sm.created_at DESC LIMIT 200`,
      params
    );
    res.json({
      success: true,
      data: rows.map((r) => ({
        id: r.id,
        productId: r.product_id,
        productName: r.product_name,
        sku: r.sku,
        variantId: r.variant_id,
        batchId: r.batch_id,
        warehouseId: r.warehouse_id,
        movementType: r.movement_type,
        quantityDelta: Number(r.quantity_delta),
        previousQty: Number(r.previous_qty),
        resultingQty: Number(r.resulting_qty),
        notes: r.notes,
        createdAt: r.created_at,
      })),
    });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/adjust',
  requirePermission(PERMISSIONS.PRODUCTS_WRITE),
  validate(adjustSchema),
  async (req, res, next) => {
    try {
      const b = req.body;
      const bizId = req.tenant.businessId;

      if (b.idempotencyKey) {
        const dup = await db.query(
          'SELECT * FROM stock_movements WHERE business_id = ? AND idempotency_key = ? LIMIT 1',
          [bizId, b.idempotencyKey]
        );
        if (dup[0]) {
          return res.json({ success: true, data: { deduplicated: true, movement: dup[0] } });
        }
      }

      const delta = OUT_TYPES.has(b.movementType) ? -Number(b.quantity) : Number(b.quantity);
      const movementId = uuidv4();

      const result = await db.withTransaction(async (conn) => {
        const [prodRows] = await conn.execute(
          'SELECT id, name, stock_qty FROM products WHERE id = ? AND business_id = ? AND deleted_at IS NULL FOR UPDATE',
          [b.productId, bizId]
        );
        if (!prodRows[0]) throw new NotFoundError('Product not found in active business');
        const prevQty = Number(prodRows[0].stock_qty || 0);
        const nextQty = Number((prevQty + delta).toFixed(3));
        if (nextQty < 0 && OUT_TYPES.has(b.movementType)) {
          throw new BadRequestError(`Insufficient stock for "${prodRows[0].name}" (available: ${prevQty})`);
        }

        await conn.execute(
          'UPDATE products SET stock_qty = ?, version = version + 1 WHERE id = ? AND business_id = ?',
          [nextQty, b.productId, bizId]
        );

        if (b.batchId) {
          await conn.execute(
            'UPDATE stock_batches SET quantity = GREATEST(0, quantity + ?) WHERE id = ? AND business_id = ?',
            [delta, b.batchId, bizId]
          );
        }
        if (b.variantId) {
          await conn.execute(
            'UPDATE product_variants SET stock_qty = GREATEST(0, stock_qty + ?) WHERE id = ? AND business_id = ?',
            [delta, b.variantId, bizId]
          );
        }

        await conn.execute(
          `INSERT INTO stock_movements (
            id, business_id, product_id, variant_id, batch_id, branch_id, warehouse_id,
            movement_type, quantity_delta, previous_qty, resulting_qty,
            reference_type, idempotency_key, notes, created_by
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'MANUAL_ADJUSTMENT', ?, ?, ?)`,
          [
            movementId,
            bizId,
            b.productId,
            b.variantId || null,
            b.batchId || null,
            b.branchId || null,
            b.warehouseId || null,
            b.movementType,
            delta,
            prevQty,
            nextQty,
            b.idempotencyKey || null,
            b.notes || null,
            req.user.id,
          ]
        );
        return { id: movementId, productId: b.productId, previousQty: prevQty, resultingQty: nextQty, quantityDelta: delta };
      });

      await writeAuditLog(null, {
        businessId: bizId,
        actorUserId: req.user.id,
        action: 'STOCK_ADJUSTED',
        entityType: 'stock_movement',
        entityId: movementId,
        after: result,
        ipAddress: req.ip,
      });

      res.status(201).json({ success: true, data: result });
    } catch (err) {
      next(err);
    }
  }
);

router.post(
  '/transfer',
  requirePermission(PERMISSIONS.PRODUCTS_WRITE),
  requireEntitlement('warehouses.management'),
  validate(transferSchema),
  async (req, res, next) => {
    try {
      const b = req.body;
      if (b.fromWarehouseId === b.toWarehouseId) {
        throw new BadRequestError('Source and destination warehouse must differ');
      }
      const bizId = req.tenant.businessId;
      const outId = uuidv4();
      const inId = uuidv4();

      await db.withTransaction(async (conn) => {
        const [prodRows] = await conn.execute(
          'SELECT id, stock_qty FROM products WHERE id = ? AND business_id = ? LIMIT 1',
          [b.productId, bizId]
        );
        if (!prodRows[0]) throw new NotFoundError('Product not found');
        const stock = Number(prodRows[0].stock_qty || 0);
        await conn.execute(
          `INSERT INTO stock_movements (id, business_id, product_id, warehouse_id, movement_type, quantity_delta, previous_qty, resulting_qty, reference_type, notes, created_by)
           VALUES (?, ?, ?, ?, 'TRANSFER_OUT', ?, ?, ?, 'STOCK_TRANSFER', ?, ?)`,
          [outId, bizId, b.productId, b.fromWarehouseId, -b.quantity, stock, stock, b.notes || 'Warehouse transfer out', req.user.id]
        );
        await conn.execute(
          `INSERT INTO stock_movements (id, business_id, product_id, warehouse_id, movement_type, quantity_delta, previous_qty, resulting_qty, reference_type, notes, created_by)
           VALUES (?, ?, ?, ?, 'TRANSFER_IN', ?, ?, ?, 'STOCK_TRANSFER', ?, ?)`,
          [inId, bizId, b.productId, b.toWarehouseId, b.quantity, stock, stock, b.notes || 'Warehouse transfer in', req.user.id]
        );
      });
      res.status(201).json({ success: true, data: { transferOutId: outId, transferInId: inId } });
    } catch (err) {
      next(err);
    }
  }
);

// Batches (FEFO ordered by expiry_date ASC NULLS LAST)
router.get('/batches', requirePermission(PERMISSIONS.PRODUCTS_READ), async (req, res, next) => {
  try {
    const { productId, expiringOnly } = req.query;
    let where = 'WHERE sb.business_id = ?';
    const params = [req.tenant.businessId];
    if (productId) {
      where += ' AND sb.product_id = ?';
      params.push(productId);
    }
    if (expiringOnly === 'true') {
      where += ' AND sb.expiry_date IS NOT NULL AND sb.expiry_date <= DATE_ADD(CURDATE(), INTERVAL 45 DAY)';
    }
    const rows = await db.query(
      `SELECT sb.*, p.name AS product_name
       FROM stock_batches sb
       JOIN products p ON p.id = sb.product_id
       ${where}
       ORDER BY (sb.expiry_date IS NULL) ASC, sb.expiry_date ASC, sb.created_at ASC LIMIT 200`,
      params
    );
    res.json({
      success: true,
      data: rows.map((r) => ({
        id: r.id,
        productId: r.product_id,
        productName: r.product_name,
        warehouseId: r.warehouse_id,
        batchNumber: r.batch_number,
        mfgDate: r.mfg_date,
        expiryDate: r.expiry_date,
        quantity: Number(r.quantity),
        purchasePricePaise: Number(r.purchase_price_paise || 0),
        sellingPricePaise: Number(r.selling_price_paise || 0),
        mrpPaise: r.mrp_paise != null ? Number(r.mrp_paise) : null,
      })),
    });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/batches',
  requirePermission(PERMISSIONS.PRODUCTS_WRITE),
  requireEntitlement('inventory.batches'),
  validate(batchSchema),
  async (req, res, next) => {
    try {
      const b = req.body;
      const id = uuidv4();
      await db.query(
        `INSERT INTO stock_batches (id, business_id, product_id, warehouse_id, batch_number, mfg_date, expiry_date, quantity, purchase_price_paise, selling_price_paise, mrp_paise)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          id,
          req.tenant.businessId,
          b.productId,
          b.warehouseId || null,
          b.batchNumber.trim(),
          b.mfgDate || null,
          b.expiryDate || null,
          b.quantity,
          b.purchasePricePaise,
          b.sellingPricePaise,
          b.mrpPaise ?? null,
        ]
      );
      res.status(201).json({ success: true, data: { id, ...b } });
    } catch (err) {
      next(err);
    }
  }
);

// Serial / IMEI Tracking
router.get('/serials', requirePermission(PERMISSIONS.PRODUCTS_READ), async (req, res, next) => {
  try {
    const { productId, status } = req.query;
    let where = 'WHERE sn.business_id = ?';
    const params = [req.tenant.businessId];
    if (productId) {
      where += ' AND sn.product_id = ?';
      params.push(productId);
    }
    if (status) {
      where += ' AND sn.status = ?';
      params.push(status);
    }
    const rows = await db.query(
      `SELECT sn.*, p.name AS product_name
       FROM serial_numbers sn
       JOIN products p ON p.id = sn.product_id
       ${where}
       ORDER BY sn.created_at DESC LIMIT 200`,
      params
    );
    res.json({ success: true, data: rows });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/serials',
  requirePermission(PERMISSIONS.PRODUCTS_WRITE),
  requireEntitlement('inventory.serials'),
  validate(serialSchema),
  async (req, res, next) => {
    try {
      const b = req.body;
      const existing = await db.query(
        'SELECT id FROM serial_numbers WHERE business_id = ? AND serial_code = ? LIMIT 1',
        [req.tenant.businessId, b.serialCode.trim()]
      );
      if (existing.length > 0) {
        throw new ConflictError('Serial number already exists in this business');
      }
      const id = uuidv4();
      await db.query(
        `INSERT INTO serial_numbers (id, business_id, product_id, serial_code, imei_code, warranty_months)
         VALUES (?, ?, ?, ?, ?, ?)`,
        [id, req.tenant.businessId, b.productId, b.serialCode.trim(), b.imeiCode || null, b.warrantyMonths]
      );
      res.status(201).json({ success: true, data: { id, ...b, status: 'IN_STOCK' } });
    } catch (err) {
      next(err);
    }
  }
);

// Product Variants
router.get('/variants', requirePermission(PERMISSIONS.PRODUCTS_READ), async (req, res, next) => {
  try {
    const { productId } = req.query;
    let where = 'WHERE business_id = ? AND is_active = 1';
    const params = [req.tenant.businessId];
    if (productId) {
      where += ' AND product_id = ?';
      params.push(productId);
    }
    const rows = await db.query(`SELECT * FROM product_variants ${where} ORDER BY created_at DESC LIMIT 200`, params);
    res.json({ success: true, data: rows });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/variants',
  requirePermission(PERMISSIONS.PRODUCTS_WRITE),
  validate(variantSchema),
  async (req, res, next) => {
    try {
      const b = req.body;
      const id = uuidv4();
      await db.query(
        `INSERT INTO product_variants (id, business_id, product_id, sku, barcode, size_label, color_label, material_label, purchase_price_paise, selling_price_paise, mrp_paise, stock_qty)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          id,
          req.tenant.businessId,
          b.productId,
          b.sku || null,
          b.barcode || null,
          b.sizeLabel || null,
          b.colorLabel || null,
          b.materialLabel || null,
          b.purchasePricePaise,
          b.sellingPricePaise,
          b.mrpPaise ?? null,
          b.stockQty,
        ]
      );
      res.status(201).json({ success: true, data: { id, ...b } });
    } catch (err) {
      next(err);
    }
  }
);

module.exports = router;
