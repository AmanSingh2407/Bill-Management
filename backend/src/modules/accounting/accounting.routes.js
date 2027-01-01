const express = require('express');
const { v4: uuidv4 } = require('uuid');
const { z } = require('zod');
const db = require('../../config/db');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const { requireEntitlement } = require('../../middleware/entitlementGuard');
const validate = require('../../middleware/validate');
const { PERMISSIONS } = require('../../shared/permissions');
const { BadRequestError } = require('../../shared/errors');

const DEFAULT_COA = [
  ['1001', 'Cash in Hand', 'ASSET'],
  ['1010', 'Bank Account', 'ASSET'],
  ['1100', 'Accounts Receivable', 'ASSET'],
  ['1200', 'Inventory Asset', 'ASSET'],
  ['2001', 'Accounts Payable', 'LIABILITY'],
  ['2100', 'GST Output Payable', 'LIABILITY'],
  ['3001', 'Owner Equity', 'EQUITY'],
  ['4001', 'Sales Revenue', 'INCOME'],
  ['5001', 'Cost of Goods Sold', 'EXPENSE'],
  ['5100', 'Operating Expenses', 'EXPENSE'],
];

async function ensureDefaultCoa(businessId) {
  const existing = await db.query('SELECT * FROM accounts WHERE business_id = ? ORDER BY code ASC', [businessId]);
  if (existing.length > 0) return existing;
  for (const [code, name, type] of DEFAULT_COA) {
    await db.query(
      'INSERT IGNORE INTO accounts (id, business_id, code, name, account_type, balance_paise, is_system) VALUES (?, ?, ?, ?, ?, 0, 1)',
      [uuidv4(), businessId, code, name, type]
    );
  }
  return db.query('SELECT * FROM accounts WHERE business_id = ? ORDER BY code ASC', [businessId]);
}

const journalSchema = z.object({
  entryDate: z.string().min(10).max(10),
  narration: z.string().min(1).max(300),
  referenceType: z.string().max(40).nullable().optional(),
  referenceId: z.string().uuid().nullable().optional(),
  lines: z
    .array(
      z.object({
        accountId: z.string().uuid(),
        debitPaise: z.number().int().min(0).default(0),
        creditPaise: z.number().int().min(0).default(0),
      })
    )
    .min(2),
});

const router = express.Router();
router.use(authJwt, tenantGuard, requireEntitlement('accounting.basic'));

/**
 * @swagger
 * tags:
 *   name: Accounting
 *   description: Chart of accounts, double-entry journal vouchers, trial balance & P&L
 */

router.get('/accounts', requirePermission(PERMISSIONS.REPORTS_FINANCIAL), async (req, res, next) => {
  try {
    const accounts = await ensureDefaultCoa(req.tenant.businessId);
    res.json({
      success: true,
      data: accounts.map((a) => ({
        id: a.id,
        code: a.code,
        name: a.name,
        accountType: a.account_type,
        balancePaise: Number(a.balance_paise || 0),
        isSystem: Boolean(a.is_system),
      })),
    });
  } catch (err) {
    next(err);
  }
});

router.get('/journal-entries', requirePermission(PERMISSIONS.REPORTS_FINANCIAL), async (req, res, next) => {
  try {
    const entries = await db.query(
      'SELECT * FROM journal_entries WHERE business_id = ? ORDER BY entry_date DESC, created_at DESC LIMIT 100',
      [req.tenant.businessId]
    );
    res.json({ success: true, data: entries });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/journal-entries',
  requirePermission(PERMISSIONS.EXPENSES_WRITE),
  validate(journalSchema),
  async (req, res, next) => {
    try {
      const b = req.body;
      const totalDebit = b.lines.reduce((s, l) => s + Number(l.debitPaise || 0), 0);
      const totalCredit = b.lines.reduce((s, l) => s + Number(l.creditPaise || 0), 0);
      if (totalDebit <= 0 || totalDebit !== totalCredit) {
        throw new BadRequestError(`Unbalanced journal entry: debit (${totalDebit}) must equal credit (${totalCredit})`);
      }

      const entryId = uuidv4();
      await db.withTransaction(async (conn) => {
        await conn.execute(
          `INSERT INTO journal_entries (id, business_id, entry_date, reference_type, reference_id, narration, created_by)
           VALUES (?, ?, ?, ?, ?, ?, ?)`,
          [entryId, req.tenant.businessId, b.entryDate, b.referenceType || 'MANUAL_VOUCHER', b.referenceId || null, b.narration.trim(), req.user.id]
        );

        for (const l of b.lines) {
          const [accRows] = await conn.execute(
            'SELECT account_type FROM accounts WHERE id = ? AND business_id = ? FOR UPDATE',
            [l.accountId, req.tenant.businessId]
          );
          if (!accRows[0]) {
            throw new BadRequestError(`Invalid accountId: ${l.accountId}`);
          }
          await conn.execute(
            'INSERT INTO journal_entry_lines (id, journal_entry_id, account_id, debit_paise, credit_paise) VALUES (?, ?, ?, ?, ?)',
            [uuidv4(), entryId, l.accountId, l.debitPaise, l.creditPaise]
          );
          const isDebitNormal = ['ASSET', 'EXPENSE'].includes(accRows[0].account_type);
          const delta = isDebitNormal ? l.debitPaise - l.creditPaise : l.creditPaise - l.debitPaise;
          await conn.execute('UPDATE accounts SET balance_paise = balance_paise + ? WHERE id = ?', [delta, l.accountId]);
        }
      });

      res.status(201).json({
        success: true,
        data: { id: entryId, totalDebitPaise: totalDebit, totalCreditPaise: totalCredit },
      });
    } catch (err) {
      next(err);
    }
  }
);

router.get('/trial-balance', requirePermission(PERMISSIONS.REPORTS_FINANCIAL), async (req, res, next) => {
  try {
    const accounts = await ensureDefaultCoa(req.tenant.businessId);
    const lines = accounts.map((a) => {
      const bal = Number(a.balance_paise || 0);
      const isDebitNormal = ['ASSET', 'EXPENSE'].includes(a.account_type);
      const debitPaise = isDebitNormal ? Math.max(0, bal) : Math.max(0, -bal);
      const creditPaise = !isDebitNormal ? Math.max(0, bal) : Math.max(0, -bal);
      return {
        id: a.id,
        code: a.code,
        name: a.name,
        accountType: a.account_type,
        debitPaise,
        creditPaise,
      };
    });
    res.json({
      success: true,
      data: {
        lines,
        totalDebitPaise: lines.reduce((s, l) => s + l.debitPaise, 0),
        totalCreditPaise: lines.reduce((s, l) => s + l.creditPaise, 0),
      },
    });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
