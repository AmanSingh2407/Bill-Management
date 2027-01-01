const express = require('express');
const { v4: uuidv4 } = require('uuid');
const { z } = require('zod');
const db = require('../../config/db');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const validate = require('../../middleware/validate');
const { PERMISSIONS } = require('../../shared/permissions');
const { getSubscriptionContext } = require('../subscriptions/subscriptions.service');
const { BadRequestError } = require('../../shared/errors');

function parseJsonSafe(v, fallback) {
  if (v == null) return fallback;
  if (typeof v === 'object') return v;
  try {
    return JSON.parse(v);
  } catch (_) {
    return fallback;
  }
}

const categoriesRouter = express.Router();

/**
 * @swagger
 * tags:
 *   name: BusinessCategories
 *   description: Backend-driven universal industry categories and dynamic module engine
 */
categoriesRouter.get('/', async (_req, res, next) => {
  try {
    const rows = await db.query(
      'SELECT * FROM business_categories WHERE is_active = 1 ORDER BY sort_order ASC, name ASC'
    );
    res.json({
      success: true,
      data: rows.map((r) => ({
        id: r.id,
        code: r.code,
        name: r.name,
        industryGroup: r.industry_group,
        description: r.description,
        iconName: r.icon_name,
        defaultModules: parseJsonSafe(r.default_modules_json, []),
        defaultUnits: parseJsonSafe(r.default_units_json, []),
      })),
    });
  } catch (err) {
    next(err);
  }
});

const modulesRouter = express.Router();
modulesRouter.use(authJwt, tenantGuard);

modulesRouter.get('/', requirePermission(PERMISSIONS.BUSINESS_READ), async (req, res, next) => {
  try {
    const [bizRows, overrideRows, subCtx] = await Promise.all([
      db.query('SELECT category FROM businesses WHERE id = ? LIMIT 1', [req.tenant.businessId]),
      db.query('SELECT module_key, is_enabled, config_json FROM business_enabled_modules WHERE business_id = ?', [
        req.tenant.businessId,
      ]),
      getSubscriptionContext(req.user.id, req.tenant.businessId),
    ]);

    const categoryCode = bizRows[0]?.category || 'RETAIL';
    const catRows = await db.query(
      'SELECT default_modules_json FROM business_categories WHERE code = ? OR industry_group = ? LIMIT 1',
      [categoryCode, categoryCode]
    );
    const categoryDefaults = new Set(parseJsonSafe(catRows[0]?.default_modules_json, ['billing', 'pos', 'inventory', 'expenses', 'reports']));
    const overrideMap = new Map();
    for (const o of overrideRows) {
      overrideMap.set(o.module_key, { enabled: Boolean(o.is_enabled), config: parseJsonSafe(o.config_json, {}) });
    }

    const ALL_MODULES = [
      { key: 'billing', label: 'GST & Non-GST Billing', entitlement: 'billing.basic' },
      { key: 'pos', label: 'POS Counter & Cash Register', entitlement: 'pos.advanced' },
      { key: 'inventory', label: 'Inventory & Stock Ledger', entitlement: 'inventory.basic' },
      { key: 'batches', label: 'Batch & Expiry (FEFO)', entitlement: 'inventory.batch_tracking' },
      { key: 'serials', label: 'Serial & IMEI Tracking', entitlement: 'inventory.serial_tracking' },
      { key: 'variants', label: 'Product Size/Colour Variants', entitlement: 'inventory.basic' },
      { key: 'purchases', label: 'Purchases & Suppliers', entitlement: 'billing.basic' },
      { key: 'suppliers', label: 'Supplier Management', entitlement: 'billing.basic' },
      { key: 'expenses', label: 'Expenses & Vendors', entitlement: 'billing.basic' },
      { key: 'reports', label: 'Reports & GST Analytics', entitlement: 'reports.advanced' },
      { key: 'accounting', label: 'Accounting & Ledger', entitlement: 'accounting.basic' },
      { key: 'quotations', label: 'Quotations & Proforma', entitlement: 'billing.basic' },
      { key: 'staff', label: 'Staff & Shift Management', entitlement: 'staff.management' },
      { key: 'branches', label: 'Multi-Branch Management', entitlement: 'branches.management' },
      { key: 'warehouses', label: 'Multi-Warehouse Stock', entitlement: 'warehouses.management' },
      { key: 'loyalty', label: 'Customer Loyalty & CRM', entitlement: 'loyalty.crm' },
      { key: 'industry_pharmacy', label: 'Pharmacy / Rx Compliance', entitlement: 'industry.pharmacy' },
      { key: 'industry_restaurant', label: 'Restaurant Tables & KOT', entitlement: 'industry.restaurant' },
      { key: 'industry_jewellery', label: 'Jewellery Weight & Purity', entitlement: 'industry.jewellery' },
      { key: 'industry_auto', label: 'Auto Service & Job Cards', entitlement: 'industry.repair' },
      { key: 'industry_electronics', label: 'Electronics IMEI & Warranty', entitlement: 'inventory.serial_tracking' },
      { key: 'industry_grocery', label: 'Grocery Loose Weight & PLU', entitlement: 'inventory.basic' },
    ];

    const resolved = ALL_MODULES.map((m) => {
      const ov = overrideMap.get(m.key);
      const entitled = Boolean(subCtx.entitlements[m.entitlement] ?? true);
      const configuredEnabled = ov ? ov.enabled : categoryDefaults.has(m.key);
      return {
        key: m.key,
        label: m.label,
        entitlementKey: m.entitlement,
        entitled,
        configuredEnabled,
        effectiveEnabled: entitled && configuredEnabled,
      };
    });

    res.json({
      success: true,
      data: {
        categoryCode,
        subscription: subCtx.subscription,
        modules: resolved,
      },
    });
  } catch (err) {
    next(err);
  }
});

const toggleModuleSchema = z.object({
  isEnabled: z.boolean(),
  config: z.record(z.any()).optional(),
});

modulesRouter.put(
  '/:moduleKey',
  requirePermission(PERMISSIONS.SETTINGS_WRITE),
  validate(toggleModuleSchema),
  async (req, res, next) => {
    try {
      const key = String(req.params.moduleKey).trim();
      if (!/^[a-z0-9_]{2,60}$/.test(key)) {
        throw new BadRequestError('Invalid module key format');
      }
      await db.query(
        `INSERT INTO business_enabled_modules (id, business_id, module_key, is_enabled, config_json)
         VALUES (?, ?, ?, ?, ?)
         ON DUPLICATE KEY UPDATE is_enabled = VALUES(is_enabled), config_json = VALUES(config_json)`,
        [
          uuidv4(),
          req.tenant.businessId,
          key,
          req.body.isEnabled ? 1 : 0,
          req.body.config ? JSON.stringify(req.body.config) : null,
        ]
      );
      res.json({ success: true, data: { moduleKey: key, isEnabled: req.body.isEnabled } });
    } catch (err) {
      next(err);
    }
  }
);

module.exports = {
  categoriesRouter,
  modulesRouter,
};
