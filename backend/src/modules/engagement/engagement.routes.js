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

const loyaltyRouter = express.Router();
loyaltyRouter.use(authJwt, tenantGuard, requireEntitlement('loyalty.crm'));

loyaltyRouter.get('/customer/:customerId', requirePermission(PERMISSIONS.CUSTOMERS_READ), async (req, res, next) => {
  try {
    const rows = await db.query(
      'SELECT * FROM loyalty_transactions WHERE business_id = ? AND customer_id = ? ORDER BY created_at DESC LIMIT 100',
      [req.tenant.businessId, req.params.customerId]
    );
    const balance = rows.reduce((s, r) => {
      if (r.tx_type === 'EARN' || r.tx_type === 'ADJUST') return s + Number(r.points);
      return s - Number(r.points);
    }, 0);
    res.json({ success: true, data: { balance, transactions: rows } });
  } catch (err) {
    next(err);
  }
});

loyaltyRouter.post(
  '/',
  requirePermission(PERMISSIONS.CUSTOMERS_WRITE),
  validate(
    z.object({
      customerId: z.string().uuid(),
      invoiceId: z.string().uuid().nullable().optional(),
      txType: z.enum(['EARN', 'REDEEM', 'EXPIRE', 'ADJUST']),
      points: z.number().int().positive(),
      notes: z.string().max(250).nullable().optional(),
    })
  ),
  async (req, res, next) => {
    try {
      const b = req.body;
      if (b.txType === 'REDEEM') {
        const rows = await db.query(
          'SELECT tx_type, points FROM loyalty_transactions WHERE business_id = ? AND customer_id = ?',
          [req.tenant.businessId, b.customerId]
        );
        const bal = rows.reduce((s, r) => (r.tx_type === 'EARN' || r.tx_type === 'ADJUST' ? s + Number(r.points) : s - Number(r.points)), 0);
        if (b.points > bal) throw new BadRequestError(`Insufficient loyalty balance (${bal} points)`);
      }
      const id = uuidv4();
      await db.query(
        'INSERT INTO loyalty_transactions (id, business_id, customer_id, invoice_id, tx_type, points, notes) VALUES (?, ?, ?, ?, ?, ?, ?)',
        [id, req.tenant.businessId, b.customerId, b.invoiceId || null, b.txType, b.points, b.notes || null]
      );
      res.status(201).json({ success: true, data: { id, ...b } });
    } catch (err) {
      next(err);
    }
  }
);

const notificationsRouter = express.Router();
notificationsRouter.use(authJwt, tenantGuard);

notificationsRouter.get('/', requirePermission(PERMISSIONS.BUSINESS_READ), async (req, res, next) => {
  try {
    const bizId = req.tenant.businessId;
    const [stored, lowStock, overdue] = await Promise.all([
      db.query(
        'SELECT * FROM notifications WHERE user_id = ? AND (business_id IS NULL OR business_id = ?) ORDER BY created_at DESC LIMIT 50',
        [req.user.id, bizId]
      ),
      db.query(
        "SELECT id, name, stock_qty, min_stock_alert FROM products WHERE business_id = ? AND deleted_at IS NULL AND item_type = 'PRODUCT' AND stock_qty <= min_stock_alert LIMIT 10",
        [bizId]
      ),
      db.query(
        "SELECT id, invoice_number, balance_paise, due_date FROM invoices WHERE business_id = ? AND status IN ('UNPAID', 'PARTIALLY_PAID') AND due_date IS NOT NULL AND due_date < CURDATE() LIMIT 10",
        [bizId]
      ),
    ]);

    const dynamicAlerts = [
      ...lowStock.map((p) => ({
        id: `low-stock-${p.id}`,
        title: `Low stock: ${p.name}`,
        body: `Only ${Number(p.stock_qty)} remaining (min ${Number(p.min_stock_alert)})`,
        type: 'LOW_STOCK',
        isRead: false,
      })),
      ...overdue.map((inv) => ({
        id: `overdue-${inv.id}`,
        title: `Overdue invoice ${inv.invoice_number}`,
        body: `Balance due: Rs ${(Number(inv.balance_paise) / 100).toFixed(2)}`,
        type: 'OVERDUE_INVOICE',
        isRead: false,
      })),
    ];

    res.json({
      success: true,
      data: {
        items: [
          ...dynamicAlerts,
          ...stored.map((n) => ({
            id: n.id,
            title: n.title,
            body: n.body,
            type: n.notification_type || 'GENERAL',
            isRead: Boolean(n.is_read),
            createdAt: n.created_at,
          })),
        ],
      },
    });
  } catch (err) {
    next(err);
  }
});

notificationsRouter.patch('/:id/read', async (req, res, next) => {
  try {
    await db.query('UPDATE notifications SET is_read = 1 WHERE id = ? AND user_id = ?', [req.params.id, req.user.id]);
    res.json({ success: true, data: { id: req.params.id, isRead: true } });
  } catch (err) {
    next(err);
  }
});

const supportRouter = express.Router();
supportRouter.use(authJwt);

supportRouter.get('/tickets', async (req, res, next) => {
  try {
    const rows = await db.query(
      'SELECT * FROM support_tickets WHERE user_id = ? ORDER BY created_at DESC LIMIT 100',
      [req.user.id]
    );
    res.json({ success: true, data: rows });
  } catch (err) {
    next(err);
  }
});

supportRouter.post(
  '/tickets',
  validate(
    z.object({
      businessId: z.string().uuid().nullable().optional(),
      category: z.string().max(60).default('GENERAL'),
      subject: z.string().min(3).max(200),
      description: z.string().min(5).max(3000),
      priority: z.enum(['LOW', 'MEDIUM', 'HIGH']).default('MEDIUM'),
    })
  ),
  async (req, res, next) => {
    try {
      const b = req.body;
      const id = uuidv4();
      await db.query(
        'INSERT INTO support_tickets (id, business_id, user_id, category, subject, description, priority) VALUES (?, ?, ?, ?, ?, ?, ?)',
        [id, b.businessId || null, req.user.id, b.category, b.subject.trim(), b.description.trim(), b.priority]
      );
      res.status(201).json({ success: true, data: { id, ...b, status: 'OPEN' } });
    } catch (err) {
      next(err);
    }
  }
);

module.exports = { loyaltyRouter, notificationsRouter, supportRouter };
