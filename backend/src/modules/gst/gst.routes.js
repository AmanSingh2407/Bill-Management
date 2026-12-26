const express = require('express');
const { z } = require('zod');
const db = require('../../config/db');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const validate = require('../../middleware/validate');
const { PERMISSIONS } = require('../../shared/permissions');
const { validateGstin } = require('../../shared/gstin');
const gstEngine = require('./gst.engine');

const validateGstinSchema = z.object({
  gstin: z.string().min(1),
});

const calculateSchema = z.object({
  invoiceType: z.string().optional(),
  isGstEnabled: z.boolean().optional(),
  registrationType: z.string().optional(),
  supplierStateCode: z.string().max(2).nullable().optional(),
  placeOfSupplyState: z.string().max(2).nullable().optional(),
  customerStateCode: z.string().max(2).nullable().optional(),
  isInterState: z.boolean().nullable().optional(),
  isTaxInclusive: z.boolean().optional(),
  isReverseCharge: z.boolean().optional(),
  invoiceDiscountType: z.enum(['AMOUNT', 'PERCENTAGE']).optional(),
  invoiceDiscountValue: z.number().int().min(0).optional(),
  invoiceDiscountPaise: z.number().int().min(0).optional(),
  shippingPaise: z.number().int().min(0).optional(),
  otherChargesPaise: z.number().int().min(0).optional(),
  enableRoundOff: z.boolean().optional(),
  items: z.array(z.record(z.any())).default([]),
});

const router = express.Router();
router.use(authJwt, tenantGuard);

/**
 * @swagger
 * tags:
 *   name: GST
 *   description: GST rates lookup, GSTIN validation, and server-authoritative tax calculation
 */

router.get('/rates', requirePermission(PERMISSIONS.PRODUCTS_READ), async (req, res, next) => {
  try {
    const rows = await db.query(
      `SELECT * FROM tax_rates
       WHERE (business_id IS NULL OR business_id = ?) AND is_active = 1
       ORDER BY rate_bps ASC, name ASC`,
      [req.tenant.businessId]
    );
    res.json({
      success: true,
      data: rows.map((r) => ({
        id: r.id,
        businessId: r.business_id,
        name: r.name,
        rateBps: Number(r.rate_bps),
        cgstBps: Number(r.cgst_bps),
        sgstBps: Number(r.sgst_bps),
        igstBps: Number(r.igst_bps),
        cessBps: Number(r.cess_bps),
        isExempt: Boolean(r.is_exempt),
        isNonGst: Boolean(r.is_non_gst),
        effectiveFrom: r.effective_from,
        effectiveTo: r.effective_to || null,
      })),
    });
  } catch (err) {
    next(err);
  }
});

router.get('/validate', requirePermission(PERMISSIONS.INVOICES_READ), async (req, res) => {
  const gstin = String(req.query.gstin || '');
  res.json({ success: true, data: validateGstin(gstin) });
});

router.post(
  '/validate',
  requirePermission(PERMISSIONS.INVOICES_READ),
  validate(validateGstinSchema),
  async (req, res) => {
    res.json({ success: true, data: validateGstin(req.body.gstin) });
  }
);

router.post(
  '/calculate',
  requirePermission(PERMISSIONS.INVOICES_READ),
  validate(calculateSchema),
  async (req, res, next) => {
    try {
      const bizRows = await db.query(
        `SELECT b.state_code, g.is_gst_enabled, g.registration_type, g.state_code AS gst_state,
                s.enable_round_off
         FROM businesses b
         LEFT JOIN business_gst_details g ON g.business_id = b.id
         LEFT JOIN business_settings s ON s.business_id = b.id
         WHERE b.id = ? LIMIT 1`,
        [req.tenant.businessId]
      );
      const biz = bizRows[0] || {};
      const result = gstEngine.calculateInvoice({
        ...req.body,
        supplierStateCode: req.body.supplierStateCode || biz.gst_state || biz.state_code || null,
        isGstEnabled:
          req.body.isGstEnabled !== undefined ? req.body.isGstEnabled : Boolean(biz.is_gst_enabled),
        registrationType: req.body.registrationType || biz.registration_type || 'REGULAR',
        enableRoundOff:
          req.body.enableRoundOff !== undefined ? req.body.enableRoundOff : biz.enable_round_off !== 0,
      });
      res.json({ success: true, data: result });
    } catch (err) {
      next(err);
    }
  }
);

module.exports = router;
