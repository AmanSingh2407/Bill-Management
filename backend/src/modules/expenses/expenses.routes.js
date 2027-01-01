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

const expenseSchema = z.object({
  id: z.string().uuid().optional(),
  categoryId: z.string().uuid().nullable().optional(),
  vendorId: z.string().uuid().nullable().optional(),
  title: z.string().min(1).max(200),
  amountPaise: z.number().int().positive(),
  paymentMode: z.enum(['CASH', 'UPI', 'BANK_TRANSFER', 'CARD', 'CHEQUE', 'OTHER']).default('CASH'),
  expenseDate: z.string().min(10).max(10),
  notes: z.string().max(1500).nullable().optional(),
});

const router = express.Router();
router.use(authJwt, tenantGuard);

router.get('/categories', requirePermission(PERMISSIONS.EXPENSES_READ), async (req, res, next) => {
  try {
    const rows = await db.query(
      'SELECT * FROM expense_categories WHERE (business_id IS NULL OR business_id = ?) AND is_active = 1 ORDER BY is_system DESC, name ASC',
      [req.tenant.businessId]
    );
    res.json({ success: true, data: rows });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/categories',
  requirePermission(PERMISSIONS.EXPENSES_WRITE),
  validate(z.object({ name: z.string().min(1).max(120) })),
  async (req, res, next) => {
    try {
      const id = uuidv4();
      await db.query(
        'INSERT INTO expense_categories (id, business_id, name, is_system) VALUES (?, ?, ?, 0)',
        [id, req.tenant.businessId, req.body.name.trim()]
      );
      res.status(201).json({ success: true, data: { id, name: req.body.name.trim() } });
    } catch (err) {
      next(err);
    }
  }
);

router.get('/vendors', requirePermission(PERMISSIONS.EXPENSES_READ), async (req, res, next) => {
  try {
    const rows = await db.query(
      'SELECT * FROM vendors WHERE business_id = ? AND is_active = 1 ORDER BY name ASC',
      [req.tenant.businessId]
    );
    res.json({ success: true, data: rows });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/vendors',
  requirePermission(PERMISSIONS.EXPENSES_WRITE),
  validate(
    z.object({
      name: z.string().min(1).max(200),
      phone: z.string().max(20).nullable().optional(),
      email: z.string().email().nullable().optional(),
      gstin: z.string().max(15).nullable().optional(),
      address: z.string().max(500).nullable().optional(),
    })
  ),
  async (req, res, next) => {
    try {
      const id = uuidv4();
      const b = req.body;
      await db.query(
        'INSERT INTO vendors (id, business_id, name, phone, email, gstin, address) VALUES (?, ?, ?, ?, ?, ?, ?)',
        [id, req.tenant.businessId, b.name.trim(), b.phone || null, b.email || null, b.gstin || null, b.address || null]
      );
      res.status(201).json({ success: true, data: { id, ...b } });
    } catch (err) {
      next(err);
    }
  }
);

router.get('/', requirePermission(PERMISSIONS.EXPENSES_READ), async (req, res, next) => {
  try {
    const { fromDate, toDate, categoryId } = req.query;
    let where = 'WHERE e.business_id = ? AND e.deleted_at IS NULL';
    const params = [req.tenant.businessId];
    if (fromDate) {
      where += ' AND e.expense_date >= ?';
      params.push(String(fromDate).slice(0, 10));
    }
    if (toDate) {
      where += ' AND e.expense_date <= ?';
      params.push(String(toDate).slice(0, 10));
    }
    if (categoryId) {
      where += ' AND e.category_id = ?';
      params.push(categoryId);
    }
    const rows = await db.query(
      `SELECT e.*, ec.name AS category_name, v.name AS vendor_name
       FROM expenses e
       LEFT JOIN expense_categories ec ON ec.id = e.category_id
       LEFT JOIN vendors v ON v.id = e.vendor_id
       ${where}
       ORDER BY e.expense_date DESC, e.created_at DESC LIMIT 200`,
      params
    );
    const totalPaise = rows.reduce((s, r) => s + Number(r.amount_paise || 0), 0);
    res.json({
      success: true,
      data: {
        totalPaise,
        items: rows.map((r) => ({
          id: r.id,
          businessId: r.business_id,
          categoryId: r.category_id,
          categoryName: r.category_name || 'Uncategorized',
          vendorId: r.vendor_id,
          vendorName: r.vendor_name || null,
          title: r.title,
          amountPaise: Number(r.amount_paise),
          paymentMode: r.payment_mode,
          expenseDate: r.expense_date,
          notes: r.notes,
          version: r.version,
          createdAt: r.created_at,
        })),
      },
    });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/',
  requirePermission(PERMISSIONS.EXPENSES_WRITE),
  validate(expenseSchema),
  async (req, res, next) => {
    try {
      const b = req.body;
      const id = b.id || uuidv4();
      await db.query(
        `INSERT INTO expenses (id, business_id, category_id, vendor_id, recorded_by, title, amount_paise, payment_mode, expense_date, notes)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
         ON DUPLICATE KEY UPDATE
           category_id = VALUES(category_id), vendor_id = VALUES(vendor_id), title = VALUES(title),
           amount_paise = VALUES(amount_paise), payment_mode = VALUES(payment_mode),
           expense_date = VALUES(expense_date), notes = VALUES(notes), version = version + 1`,
        [
          id,
          req.tenant.businessId,
          b.categoryId || null,
          b.vendorId || null,
          req.user.id,
          b.title.trim(),
          b.amountPaise,
          b.paymentMode,
          b.expenseDate,
          b.notes || null,
        ]
      );
      await writeAuditLog(null, {
        businessId: req.tenant.businessId,
        actorUserId: req.user.id,
        action: 'EXPENSE_RECORDED',
        entityType: 'expense',
        entityId: id,
        after: { amountPaise: b.amountPaise, title: b.title },
        ipAddress: req.ip,
      });
      res.status(201).json({ success: true, data: { id, ...b } });
    } catch (err) {
      next(err);
    }
  }
);

router.delete('/:id', requirePermission(PERMISSIONS.EXPENSES_WRITE), async (req, res, next) => {
  try {
    const resDb = await db.query(
      'UPDATE expenses SET deleted_at = NOW(3), version = version + 1 WHERE id = ? AND business_id = ? AND deleted_at IS NULL',
      [req.params.id, req.tenant.businessId]
    );
    if (!resDb.affectedRows) throw new NotFoundError('Expense not found');
    res.json({ success: true, data: { deleted: true, id: req.params.id } });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
