const express = require('express');
const { v4: uuidv4 } = require('uuid');
const { z } = require('zod');
const db = require('../../config/db');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const validate = require('../../middleware/validate');
const { PERMISSIONS } = require('../../shared/permissions');
const { writeAuditLog } = require('../../shared/audit');
const { NotFoundError } = require('../../shared/errors');

const purchaseItemSchema = z.object({
  productId: z.string().uuid().nullable().optional(),
  itemName: z.string().min(1).max(200),
  batchNumber: z.string().max(80).nullable().optional(),
  expiryDate: z.string().max(10).nullable().optional(),
  quantity: z.number().positive(),
  unitCostPaise: z.number().int().min(0),
  gstRateBps: z.number().int().min(0).max(5000).default(0),
});

const purchaseSchema = z.object({
  id: z.string().uuid().optional(),
  supplierId: z.string().uuid().nullable().optional(),
  branchId: z.string().uuid().nullable().optional(),
  warehouseId: z.string().uuid().nullable().optional(),
  docType: z.enum(['PURCHASE_ORDER', 'PURCHASE_INVOICE', 'PURCHASE_RETURN']).default('PURCHASE_INVOICE'),
  billNumber: z.string().min(1).max(60),
  billDate: z.string().min(10).max(10),
  discountPaise: z.number().int().min(0).default(0),
  paidPaise: z.number().int().min(0).default(0),
  notes: z.string().max(1500).nullable().optional(),
  idempotencyKey: z.string().max(80).nullable().optional(),
  items: z.array(purchaseItemSchema).min(1),
});

const router = express.Router();
router.use(authJwt, tenantGuard);

/**
 * @swagger
 * tags:
 *   name: Purchases
 *   description: Purchase Orders, Purchase Invoices, Purchase Returns, Stock & AP Ledger updates
 */

router.get('/', requirePermission(PERMISSIONS.EXPENSES_READ), async (req, res, next) => {
  try {
    const { docType, supplierId } = req.query;
    let where = 'WHERE p.business_id = ?';
    const params = [req.tenant.businessId];
    if (docType) {
      where += ' AND p.doc_type = ?';
      params.push(docType);
    }
    if (supplierId) {
      where += ' AND p.supplier_id = ?';
      params.push(supplierId);
    }
    const rows = await db.query(
      `SELECT p.*, s.name AS supplier_name
       FROM purchase_invoices p
       LEFT JOIN suppliers s ON s.id = p.supplier_id
       ${where}
       ORDER BY p.bill_date DESC, p.created_at DESC LIMIT 200`,
      params
    );
    res.json({
      success: true,
      data: rows.map((r) => ({
        id: r.id,
        supplierId: r.supplier_id,
        supplierName: r.supplier_name || 'Direct Vendor',
        docType: r.doc_type,
        billNumber: r.bill_number,
        billDate: r.bill_date,
        status: r.status,
        subtotalPaise: Number(r.subtotal_paise || 0),
        taxPaise: Number(r.tax_paise || 0),
        discountPaise: Number(r.discount_paise || 0),
        grandTotalPaise: Number(r.grand_total_paise || 0),
        paidPaise: Number(r.paid_paise || 0),
        balancePaise: Number(r.balance_paise || 0),
        createdAt: r.created_at,
      })),
    });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/',
  requirePermission(PERMISSIONS.EXPENSES_WRITE),
  validate(purchaseSchema),
  async (req, res, next) => {
    try {
      const b = req.body;
      const bizId = req.tenant.businessId;

      if (b.idempotencyKey) {
        const dup = await db.query(
          'SELECT * FROM purchase_invoices WHERE business_id = ? AND idempotency_key = ? LIMIT 1',
          [bizId, b.idempotencyKey]
        );
        if (dup[0]) {
          return res.json({ success: true, data: { deduplicated: true, id: dup[0].id } });
        }
      }

      let subtotalPaise = 0;
      let taxPaise = 0;
      const computedItems = b.items.map((item) => {
        const lineSub = Math.round(Number(item.quantity) * Number(item.unitCostPaise));
        const lineTax = Math.round((lineSub * Number(item.gstRateBps || 0)) / 10000);
        subtotalPaise += lineSub;
        taxPaise += lineTax;
        return { ...item, taxPaise: lineTax, lineTotalPaise: lineSub + lineTax };
      });

      const grandTotalPaise = Math.max(0, subtotalPaise + taxPaise - Number(b.discountPaise || 0));
      const paidPaise = Math.min(grandTotalPaise, Number(b.paidPaise || 0));
      const balancePaise = Math.max(0, grandTotalPaise - paidPaise);
      const status = b.docType === 'PURCHASE_ORDER'
        ? 'ORDERED'
        : balancePaise === 0
          ? 'PAID'
          : paidPaise > 0
            ? 'PARTIALLY_PAID'
            : 'RECEIVED';

      const purchaseId = b.id || uuidv4();

      await db.withTransaction(async (conn) => {
        await conn.execute(
          `INSERT INTO purchase_invoices (
            id, business_id, supplier_id, branch_id, warehouse_id, doc_type, bill_number, bill_date,
            status, subtotal_paise, tax_paise, discount_paise, grand_total_paise, paid_paise, balance_paise,
            notes, idempotency_key, created_by
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
          [
            purchaseId,
            bizId,
            b.supplierId || null,
            b.branchId || null,
            b.warehouseId || null,
            b.docType,
            b.billNumber.trim(),
            b.billDate,
            status,
            subtotalPaise,
            taxPaise,
            b.discountPaise,
            grandTotalPaise,
            paidPaise,
            balancePaise,
            b.notes || null,
            b.idempotencyKey || null,
            req.user.id,
          ]
        );

        for (const item of computedItems) {
          await conn.execute(
            `INSERT INTO purchase_items (
              id, business_id, purchase_id, product_id, item_name, batch_number, expiry_date,
              quantity, unit_cost_paise, gst_rate_bps, tax_paise, line_total_paise
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
            [
              uuidv4(),
              bizId,
              purchaseId,
              item.productId || null,
              item.itemName,
              item.batchNumber || null,
              item.expiryDate || null,
              item.quantity,
              item.unitCostPaise,
              item.gstRateBps || 0,
              item.taxPaise,
              item.lineTotalPaise,
            ]
          );

          if (item.productId && b.docType !== 'PURCHASE_ORDER') {
            const [pRows] = await conn.execute(
              'SELECT stock_qty FROM products WHERE id = ? AND business_id = ? FOR UPDATE',
              [item.productId, bizId]
            );
            if (pRows[0]) {
              const prevQty = Number(pRows[0].stock_qty || 0);
              const isReturn = b.docType === 'PURCHASE_RETURN';
              const delta = isReturn ? -Number(item.quantity) : Number(item.quantity);
              const nextQty = Math.max(0, Number((prevQty + delta).toFixed(3)));
              await conn.execute(
                'UPDATE products SET stock_qty = ?, purchase_price_paise = ?, version = version + 1 WHERE id = ? AND business_id = ?',
                [nextQty, item.unitCostPaise, item.productId, bizId]
              );

              let batchId = null;
              if (!isReturn && item.batchNumber) {
                batchId = uuidv4();
                await conn.execute(
                  `INSERT INTO stock_batches (id, business_id, product_id, warehouse_id, batch_number, expiry_date, quantity, purchase_price_paise)
                   VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
                  [batchId, bizId, item.productId, b.warehouseId || null, item.batchNumber, item.expiryDate || null, item.quantity, item.unitCostPaise]
                );
              }

              await conn.execute(
                `INSERT INTO stock_movements (
                  id, business_id, product_id, batch_id, branch_id, warehouse_id, movement_type,
                  quantity_delta, previous_qty, resulting_qty, reference_type, reference_id, notes, created_by
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
                [
                  uuidv4(),
                  bizId,
                  item.productId,
                  batchId,
                  b.branchId || null,
                  b.warehouseId || null,
                  isReturn ? 'RETURN_OUT' : 'PURCHASE_IN',
                  delta,
                  prevQty,
                  nextQty,
                  b.docType,
                  purchaseId,
                  `${b.docType} ${b.billNumber}`,
                  req.user.id,
                ]
              );
            }
          }
        }

        if (b.supplierId && b.docType !== 'PURCHASE_ORDER') {
          const apDelta = b.docType === 'PURCHASE_RETURN' ? -balancePaise : balancePaise;
          await conn.execute(
            'UPDATE suppliers SET current_balance_paise = current_balance_paise + ?, version = version + 1 WHERE id = ? AND business_id = ?',
            [apDelta, b.supplierId, bizId]
          );
        }
      });

      await writeAuditLog(null, {
        businessId: bizId,
        actorUserId: req.user.id,
        action: 'PURCHASE_RECORDED',
        entityType: 'purchase',
        entityId: purchaseId,
        after: { billNumber: b.billNumber, docType: b.docType, grandTotalPaise },
        ipAddress: req.ip,
      });

      res.status(201).json({
        success: true,
        data: { id: purchaseId, billNumber: b.billNumber, status, subtotalPaise, taxPaise, grandTotalPaise, paidPaise, balancePaise },
      });
    } catch (err) {
      next(err);
    }
  }
);

router.get('/:id', requirePermission(PERMISSIONS.EXPENSES_READ), async (req, res, next) => {
  try {
    const rows = await db.query(
      'SELECT * FROM purchase_invoices WHERE id = ? AND business_id = ? LIMIT 1',
      [req.params.id, req.tenant.businessId]
    );
    if (!rows[0]) throw new NotFoundError('Purchase document not found');
    const items = await db.query(
      'SELECT * FROM purchase_items WHERE purchase_id = ? AND business_id = ?',
      [req.params.id, req.tenant.businessId]
    );
    res.json({ success: true, data: { ...rows[0], items } });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
