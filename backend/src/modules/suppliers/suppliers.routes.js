const express = require('express');
const { v4: uuidv4 } = require('uuid');
const { z } = require('zod');
const db = require('../../config/db');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const validate = require('../../middleware/validate');
const { PERMISSIONS } = require('../../shared/permissions');
const { writeAuditLog } = require('../../shared/audit');
const { NotFoundError, BadRequestError } = require('../../shared/errors');

const supplierSchema = z.object({
  id: z.string().uuid().optional(),
  name: z.string().min(1).max(200),
  companyName: z.string().max(200).nullable().optional(),
  phone: z.string().max(20).nullable().optional(),
  email: z.string().email().nullable().optional(),
  gstin: z.string().max(15).nullable().optional(),
  address: z.string().max(500).nullable().optional(),
  city: z.string().max(100).nullable().optional(),
  stateName: z.string().max(100).nullable().optional(),
  stateCode: z.string().max(2).nullable().optional(),
  bankName: z.string().max(120).nullable().optional(),
  bankAccountNumber: z.string().max(60).nullable().optional(),
  bankIfsc: z.string().max(20).nullable().optional(),
  creditDays: z.number().int().min(0).max(365).default(30),
  openingBalancePaise: z.number().int().default(0),
  notes: z.string().max(1500).nullable().optional(),
});

function maskBankNumber(accountNumber, role) {
  if (!accountNumber) return null;
  if (['OWNER', 'ADMIN', 'ACCOUNTANT'].includes(role)) return accountNumber;
  const s = String(accountNumber);
  return s.length <= 4 ? '****' : `${'*'.repeat(s.length - 4)}${s.slice(-4)}`;
}

function serializeSupplier(row, role) {
  return {
    id: row.id,
    businessId: row.business_id,
    name: row.name,
    companyName: row.company_name,
    phone: row.phone,
    email: row.email,
    gstin: row.gstin,
    address: row.address,
    city: row.city,
    stateName: row.state_name,
    stateCode: row.state_code,
    bankName: row.bank_name,
    bankAccountNumber: maskBankNumber(row.bank_account_number, role),
    bankIfsc: row.bank_ifsc,
    creditDays: Number(row.credit_days ?? 30),
    openingBalancePaise: Number(row.opening_balance_paise || 0),
    currentBalancePaise: Number(row.current_balance_paise || 0),
    notes: row.notes,
    isActive: Boolean(row.is_active),
    version: Number(row.version || 1),
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

const router = express.Router();
router.use(authJwt, tenantGuard);

/**
 * @swagger
 * tags:
 *   name: Suppliers
 *   description: Supplier directory, masked banking info, and AP ledger
 */

router.get('/', requirePermission(PERMISSIONS.EXPENSES_READ), async (req, res, next) => {
  try {
    const q = String(req.query.q || '').trim();
    const includeInactive = req.query.includeInactive === 'true';
    let where = 'WHERE business_id = ? AND deleted_at IS NULL';
    const params = [req.tenant.businessId];
    if (!includeInactive) {
      where += ' AND is_active = 1';
    }
    if (q) {
      where += ' AND (name LIKE ? OR company_name LIKE ? OR phone LIKE ? OR gstin LIKE ?)';
      const like = `%${q}%`;
      params.push(like, like, like, like);
    }
    const rows = await db.query(`SELECT * FROM suppliers ${where} ORDER BY name ASC LIMIT 300`, params);
    res.json({
      success: true,
      data: {
        items: rows.map((r) => serializeSupplier(r, req.tenant.role)),
      },
    });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/',
  requirePermission(PERMISSIONS.EXPENSES_WRITE),
  validate(supplierSchema),
  async (req, res, next) => {
    try {
      const b = req.body;
      const id = b.id || uuidv4();
      const existing = await db.query(
        'SELECT id FROM suppliers WHERE id = ? AND business_id = ? LIMIT 1',
        [id, req.tenant.businessId]
      );
      if (existing.length > 0) {
        throw new BadRequestError('Supplier ID already exists');
      }
      await db.query(
        `INSERT INTO suppliers (
          id, business_id, name, company_name, phone, email, gstin, address, city,
          state_name, state_code, bank_name, bank_account_number, bank_ifsc,
          credit_days, opening_balance_paise, current_balance_paise, notes
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          id,
          req.tenant.businessId,
          b.name.trim(),
          b.companyName || null,
          b.phone || null,
          b.email || null,
          b.gstin ? b.gstin.toUpperCase() : null,
          b.address || null,
          b.city || null,
          b.stateName || null,
          b.stateCode || null,
          b.bankName || null,
          b.bankAccountNumber || null,
          b.bankIfsc ? b.bankIfsc.toUpperCase() : null,
          b.creditDays,
          b.openingBalancePaise,
          b.openingBalancePaise,
          b.notes || null,
        ]
      );
      const rows = await db.query('SELECT * FROM suppliers WHERE id = ? LIMIT 1', [id]);
      await writeAuditLog(null, {
        businessId: req.tenant.businessId,
        actorUserId: req.user.id,
        action: 'SUPPLIER_CREATED',
        entityType: 'supplier',
        entityId: id,
        after: { name: b.name },
        ipAddress: req.ip,
      });
      res.status(201).json({ success: true, data: serializeSupplier(rows[0], req.tenant.role) });
    } catch (err) {
      next(err);
    }
  }
);

router.put(
  '/:id',
  requirePermission(PERMISSIONS.EXPENSES_WRITE),
  validate(supplierSchema.partial()),
  async (req, res, next) => {
    try {
      const existing = await db.query(
        'SELECT * FROM suppliers WHERE id = ? AND business_id = ? AND deleted_at IS NULL LIMIT 1',
        [req.params.id, req.tenant.businessId]
      );
      if (!existing[0]) throw new NotFoundError('Supplier not found');
      const cur = existing[0];
      const b = req.body;
      await db.query(
        `UPDATE suppliers
         SET name = ?, company_name = ?, phone = ?, email = ?, gstin = ?, address = ?, city = ?,
             state_name = ?, state_code = ?, bank_name = ?, bank_account_number = ?, bank_ifsc = ?,
             credit_days = ?, notes = ?, version = version + 1
         WHERE id = ? AND business_id = ?`,
        [
          b.name !== undefined ? b.name.trim() : cur.name,
          b.companyName !== undefined ? b.companyName : cur.company_name,
          b.phone !== undefined ? b.phone : cur.phone,
          b.email !== undefined ? b.email : cur.email,
          b.gstin !== undefined ? (b.gstin ? b.gstin.toUpperCase() : null) : cur.gstin,
          b.address !== undefined ? b.address : cur.address,
          b.city !== undefined ? b.city : cur.city,
          b.stateName !== undefined ? b.stateName : cur.state_name,
          b.stateCode !== undefined ? b.stateCode : cur.state_code,
          b.bankName !== undefined ? b.bankName : cur.bank_name,
          b.bankAccountNumber !== undefined ? b.bankAccountNumber : cur.bank_account_number,
          b.bankIfsc !== undefined ? (b.bankIfsc ? b.bankIfsc.toUpperCase() : null) : cur.bank_ifsc,
          b.creditDays !== undefined ? b.creditDays : cur.credit_days,
          b.notes !== undefined ? b.notes : cur.notes,
          req.params.id,
          req.tenant.businessId,
        ]
      );
      const updated = await db.query('SELECT * FROM suppliers WHERE id = ? LIMIT 1', [req.params.id]);
      res.json({ success: true, data: serializeSupplier(updated[0], req.tenant.role) });
    } catch (err) {
      next(err);
    }
  }
);

router.delete('/:id', requirePermission(PERMISSIONS.EXPENSES_WRITE), async (req, res, next) => {
  try {
    const resDb = await db.query(
      'UPDATE suppliers SET is_active = 0, deleted_at = NOW(3), version = version + 1 WHERE id = ? AND business_id = ? AND deleted_at IS NULL',
      [req.params.id, req.tenant.businessId]
    );
    if (!resDb.affectedRows) throw new NotFoundError('Supplier not found');
    res.json({ success: true, data: { deleted: true, id: req.params.id } });
  } catch (err) {
    next(err);
  }
});

router.get('/:id/ledger', requirePermission(PERMISSIONS.EXPENSES_READ), async (req, res, next) => {
  try {
    const supRows = await db.query(
      'SELECT * FROM suppliers WHERE id = ? AND business_id = ? AND deleted_at IS NULL LIMIT 1',
      [req.params.id, req.tenant.businessId]
    );
    if (!supRows[0]) throw new NotFoundError('Supplier not found');
    const purchases = await db.query(
      `SELECT id, doc_type, bill_number, bill_date, status, grand_total_paise, paid_paise, balance_paise, created_at
       FROM purchase_invoices
       WHERE business_id = ? AND supplier_id = ? AND status != 'CANCELLED'
       ORDER BY bill_date DESC, created_at DESC LIMIT 200`,
      [req.tenant.businessId, req.params.id]
    );
    res.json({
      success: true,
      data: {
        supplier: serializeSupplier(supRows[0], req.tenant.role),
        entries: purchases.map((p) => ({
          id: p.id,
          docType: p.doc_type,
          billNumber: p.bill_number,
          billDate: p.bill_date,
          status: p.status,
          grandTotalPaise: Number(p.grand_total_paise || 0),
          paidPaise: Number(p.paid_paise || 0),
          balancePaise: Number(p.balance_paise || 0),
        })),
      },
    });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
