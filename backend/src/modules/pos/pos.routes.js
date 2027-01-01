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
const { BadRequestError, NotFoundError } = require('../../shared/errors');

const openShiftSchema = z.object({
  registerId: z.string().uuid().nullable().optional(),
  openingCashPaise: z.number().int().min(0).default(0),
  notes: z.string().max(400).nullable().optional(),
});

const cashMoveSchema = z.object({
  shiftId: z.string().uuid(),
  type: z.enum(['CASH_IN', 'CASH_OUT']),
  amountPaise: z.number().int().positive(),
  notes: z.string().max(300).nullable().optional(),
});

const closeShiftSchema = z.object({
  shiftId: z.string().uuid(),
  actualCashPaise: z.number().int().min(0),
  notes: z.string().max(400).nullable().optional(),
});

const posCheckoutSchema = z.object({
  id: z.string().uuid().optional(),
  shiftId: z.string().uuid().nullable().optional(),
  customerId: z.string().uuid().nullable().optional(),
  customerName: z.string().max(160).optional(),
  invoiceType: z.enum(['GST_TAX_INVOICE', 'NON_GST_INVOICE', 'BILL_OF_SUPPLY']).default('GST_TAX_INVOICE'),
  discountPaise: z.number().int().min(0).default(0),
  items: z
    .array(
      z.object({
        productId: z.string().uuid().nullable().optional(),
        itemName: z.string().min(1).max(200),
        hsnSac: z.string().max(20).nullable().optional(),
        unitCode: z.string().max(20).default('PCS'),
        quantity: z.number().positive(),
        unitPricePaise: z.number().int().min(0),
        gstRateBps: z.number().int().min(0).max(5000).default(0),
        discountPaise: z.number().int().min(0).default(0),
      })
    )
    .min(1),
  payments: z
    .array(
      z.object({
        mode: z.enum(['CASH', 'UPI', 'CARD', 'BANK_TRANSFER', 'CREDIT', 'OTHER']),
        amountPaise: z.number().int().positive(),
        reference: z.string().max(100).nullable().optional(),
      })
    )
    .default([]),
  idempotencyKey: z.string().max(80).nullable().optional(),
});

const router = express.Router();
router.use(authJwt, tenantGuard, requireEntitlement('pos.advanced'));

/**
 * @swagger
 * tags:
 *   name: POS
 *   description: Point-of-Sale cash registers, shifts, cash drawer reconciliation, and rapid checkout
 */

router.get('/registers', requirePermission(PERMISSIONS.INVOICES_READ), async (req, res, next) => {
  try {
    let rows = await db.query(
      'SELECT * FROM pos_registers WHERE business_id = ? AND is_active = 1 ORDER BY created_at ASC',
      [req.tenant.businessId]
    );
    if (rows.length === 0) {
      const defId = uuidv4();
      await db.query(
        'INSERT INTO pos_registers (id, business_id, name, is_active) VALUES (?, ?, ?, 1)',
        [defId, req.tenant.businessId, 'Main Counter 1']
      );
      rows = await db.query('SELECT * FROM pos_registers WHERE id = ?', [defId]);
    }
    res.json({ success: true, data: rows });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/registers',
  requirePermission(PERMISSIONS.SETTINGS_WRITE),
  validate(z.object({ name: z.string().min(1).max(120), branchId: z.string().uuid().nullable().optional() })),
  async (req, res, next) => {
    try {
      const id = uuidv4();
      await db.query(
        'INSERT INTO pos_registers (id, business_id, branch_id, name, is_active) VALUES (?, ?, ?, ?, 1)',
        [id, req.tenant.businessId, req.body.branchId || null, req.body.name.trim()]
      );
      res.status(201).json({ success: true, data: { id, name: req.body.name.trim(), isActive: true } });
    } catch (err) {
      next(err);
    }
  }
);

router.get('/shifts/current', requirePermission(PERMISSIONS.INVOICES_READ), async (req, res, next) => {
  try {
    const rows = await db.query(
      "SELECT * FROM pos_shifts WHERE business_id = ? AND cashier_user_id = ? AND status = 'OPEN' ORDER BY opened_at DESC LIMIT 1",
      [req.tenant.businessId, req.user.id]
    );
    res.json({ success: true, data: rows[0] || null });
  } catch (err) {
    next(err);
  }
});

router.get('/shifts', requirePermission(PERMISSIONS.INVOICES_READ), async (req, res, next) => {
  try {
    const rows = await db.query(
      'SELECT * FROM pos_shifts WHERE business_id = ? ORDER BY opened_at DESC LIMIT 100',
      [req.tenant.businessId]
    );
    res.json({ success: true, data: rows });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/shifts/open',
  requirePermission(PERMISSIONS.INVOICES_CREATE),
  validate(openShiftSchema),
  async (req, res, next) => {
    try {
      const openRows = await db.query(
        "SELECT id FROM pos_shifts WHERE business_id = ? AND cashier_user_id = ? AND status = 'OPEN' LIMIT 1",
        [req.tenant.businessId, req.user.id]
      );
      if (openRows[0]) {
        throw new BadRequestError('An open shift already exists for this cashier. Close it before opening a new one.');
      }
      const id = uuidv4();
      const b = req.body;
      await db.query(
        `INSERT INTO pos_shifts (id, business_id, register_id, cashier_user_id, status, opening_cash_paise, expected_cash_paise, notes)
         VALUES (?, ?, ?, ?, 'OPEN', ?, ?, ?)`,
        [id, req.tenant.businessId, b.registerId || null, req.user.id, b.openingCashPaise, b.openingCashPaise, b.notes || null]
      );
      const created = await db.query('SELECT * FROM pos_shifts WHERE id = ? LIMIT 1', [id]);
      res.status(201).json({ success: true, data: created[0] });
    } catch (err) {
      next(err);
    }
  }
);

router.post(
  '/shifts/cash-movement',
  requirePermission(PERMISSIONS.PAYMENTS_WRITE),
  validate(cashMoveSchema),
  async (req, res, next) => {
    try {
      const b = req.body;
      const rows = await db.query(
        "SELECT * FROM pos_shifts WHERE id = ? AND business_id = ? AND status = 'OPEN' LIMIT 1",
        [b.shiftId, req.tenant.businessId]
      );
      if (!rows[0]) throw new NotFoundError('Open POS shift not found');
      const col = b.type === 'CASH_IN' ? 'cash_in_paise' : 'cash_out_paise';
      const delta = b.type === 'CASH_IN' ? b.amountPaise : -b.amountPaise;
      await db.query(
        `UPDATE pos_shifts SET ${col} = ${col} + ?, expected_cash_paise = expected_cash_paise + ? WHERE id = ?`,
        [b.amountPaise, delta, b.shiftId]
      );
      const updated = await db.query('SELECT * FROM pos_shifts WHERE id = ? LIMIT 1', [b.shiftId]);
      res.json({ success: true, data: updated[0] });
    } catch (err) {
      next(err);
    }
  }
);

router.post(
  '/shifts/close',
  requirePermission(PERMISSIONS.INVOICES_FINALIZE),
  validate(closeShiftSchema),
  async (req, res, next) => {
    try {
      const b = req.body;
      const rows = await db.query(
        "SELECT * FROM pos_shifts WHERE id = ? AND business_id = ? AND status = 'OPEN' LIMIT 1",
        [b.shiftId, req.tenant.businessId]
      );
      if (!rows[0]) throw new NotFoundError('Open POS shift not found');
      const expected = Number(rows[0].expected_cash_paise || 0);
      const diff = Number(b.actualCashPaise) - expected;
      await db.query(
        `UPDATE pos_shifts
         SET status = 'CLOSED', actual_cash_paise = ?, difference_paise = ?, notes = COALESCE(?, notes), closed_at = NOW(3)
         WHERE id = ? AND business_id = ?`,
        [b.actualCashPaise, diff, b.notes || null, b.shiftId, req.tenant.businessId]
      );
      const updated = await db.query('SELECT * FROM pos_shifts WHERE id = ? LIMIT 1', [b.shiftId]);
      res.json({ success: true, data: updated[0] });
    } catch (err) {
      next(err);
    }
  }
);

router.post(
  '/checkout',
  requirePermission(PERMISSIONS.INVOICES_FINALIZE),
  validate(posCheckoutSchema),
  async (req, res, next) => {
    try {
      const b = req.body;
      const bizId = req.tenant.businessId;
      const invoiceId = b.id || uuidv4();

      if (b.idempotencyKey) {
        const dup = await db.query(
          'SELECT id, invoice_number, grand_total_paise, status FROM invoices WHERE id = ? AND business_id = ? LIMIT 1',
          [invoiceId, bizId]
        );
        if (dup[0]) {
          return res.json({ success: true, data: { deduplicated: true, invoice: dup[0] } });
        }
      }

      let subtotalPaise = 0;
      let totalTaxPaise = 0;
      const lines = b.items.map((item, idx) => {
        const lineGross = Math.round(Number(item.quantity) * Number(item.unitPricePaise));
        const taxable = Math.max(0, lineGross - Number(item.discountPaise || 0));
        const tax = b.invoiceType === 'NON_GST_INVOICE' || b.invoiceType === 'BILL_OF_SUPPLY'
          ? 0
          : Math.round((taxable * Number(item.gstRateBps || 0)) / 10000);
        subtotalPaise += taxable;
        totalTaxPaise += tax;
        return {
          ...item,
          lineOrder: idx,
          taxablePaise: taxable,
          cgstPaise: Math.floor(tax / 2),
          sgstPaise: tax - Math.floor(tax / 2),
          igstPaise: 0,
          lineTotalPaise: taxable + tax,
        };
      });

      const grandTotalPaise = Math.max(0, subtotalPaise + totalTaxPaise - Number(b.discountPaise || 0));
      const nonCreditPayments = b.payments.filter((p) => p.mode !== 'CREDIT');
      const paidPaise = nonCreditPayments.reduce((s, p) => s + Number(p.amountPaise || 0), 0);
      const balancePaise = Math.max(0, grandTotalPaise - paidPaise);
      const status = balancePaise === 0 ? 'PAID' : paidPaise > 0 ? 'PARTIALLY_PAID' : 'UNPAID';
      const invoiceNumber = `POS-${Date.now().toString().slice(-8)}`;

      await db.withTransaction(async (conn) => {
        await conn.execute(
          `INSERT INTO invoices (
            id, business_id, customer_id, invoice_type, invoice_number, financial_year,
            issue_date, status, is_tax_inclusive, subtotal_paise, invoice_discount_paise,
            taxable_paise, cgst_paise, sgst_paise, igst_paise,
            grand_total_paise, paid_paise, balance_paise, customer_snapshot_json,
            created_by, finalized_at
          ) VALUES (?, ?, ?, ?, ?, '2026-27', CURDATE(), ?, 0, ?, ?, ?, ?, ?, 0, ?, ?, ?, ?, ?, NOW(3))`,
          [
            invoiceId,
            bizId,
            b.customerId || null,
            b.invoiceType,
            invoiceNumber,
            status,
            subtotalPaise,
            b.discountPaise,
            subtotalPaise,
            Math.floor(totalTaxPaise / 2),
            totalTaxPaise - Math.floor(totalTaxPaise / 2),
            grandTotalPaise,
            paidPaise,
            balancePaise,
            JSON.stringify({ name: b.customerName || 'Walk-in POS Customer' }),
            req.user.id,
          ]
        );

        for (const l of lines) {
          await conn.execute(
            `INSERT INTO invoice_items (
              id, business_id, invoice_id, product_id, line_order, item_name, hsn_sac, unit_code,
              quantity, unit_price_paise, discount_paise, taxable_paise,
              tax_rate_bps, cgst_paise, sgst_paise, igst_paise, line_total_paise
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?)`,
            [
              uuidv4(),
              bizId,
              invoiceId,
              l.productId || null,
              l.lineOrder,
              l.itemName,
              l.hsnSac || null,
              l.unitCode,
              l.quantity,
              l.unitPricePaise,
              l.discountPaise || 0,
              l.taxablePaise,
              l.gstRateBps || 0,
              l.cgstPaise,
              l.sgstPaise,
              l.lineTotalPaise,
            ]
          );

          if (l.productId) {
            const [pRows] = await conn.execute(
              'SELECT stock_qty FROM products WHERE id = ? AND business_id = ? FOR UPDATE',
              [l.productId, bizId]
            );
            if (pRows[0]) {
              const prev = Number(pRows[0].stock_qty || 0);
              const next = Math.max(0, Number((prev - Number(l.quantity)).toFixed(3)));
              await conn.execute('UPDATE products SET stock_qty = ?, version = version + 1 WHERE id = ? AND business_id = ?', [
                next,
                l.productId,
                bizId,
              ]);
              await conn.execute(
                `INSERT INTO stock_movements (id, business_id, product_id, movement_type, quantity_delta, previous_qty, resulting_qty, reference_type, reference_id, notes, created_by)
                 VALUES (?, ?, ?, 'SALE_OUT', ?, ?, ?, 'POS_INVOICE', ?, ?, ?)`,
                [uuidv4(), bizId, l.productId, -Number(l.quantity), prev, next, invoiceId, `POS ${invoiceNumber}`, req.user.id]
              );
            }
          }
        }

        let cashReceivedPaise = 0;
        for (const p of nonCreditPayments) {
          if (p.mode === 'CASH') cashReceivedPaise += Number(p.amountPaise);
          await conn.execute(
            `INSERT INTO invoice_payments (
              id, business_id, invoice_id, amount_paise, mode, reference_no, payment_source, status, paid_at, recorded_by
            ) VALUES (?, ?, ?, ?, ?, ?, 'LOCAL_RECORDED', 'VERIFIED', NOW(3), ?)`,
            [uuidv4(), bizId, invoiceId, p.amountPaise, p.mode, p.reference || null, req.user.id]
          );
        }

        if (b.shiftId && cashReceivedPaise > 0) {
          await conn.execute(
            `UPDATE pos_shifts
             SET cash_sales_paise = cash_sales_paise + ?, expected_cash_paise = expected_cash_paise + ?
             WHERE id = ? AND business_id = ? AND status = 'OPEN'`,
            [cashReceivedPaise, cashReceivedPaise, b.shiftId, bizId]
          );
        }
      });

      await writeAuditLog(null, {
        businessId: bizId,
        actorUserId: req.user.id,
        action: 'POS_CHECKOUT',
        entityType: 'invoice',
        entityId: invoiceId,
        after: { invoiceNumber, grandTotalPaise, paidPaise, status },
        ipAddress: req.ip,
      });

      res.status(201).json({
        success: true,
        data: {
          id: invoiceId,
          invoiceNumber,
          subtotalPaise,
          taxPaise: totalTaxPaise,
          grandTotalPaise,
          paidPaise,
          balancePaise,
          status,
        },
      });
    } catch (err) {
      next(err);
    }
  }
);

module.exports = router;
