const express = require('express');
const db = require('../../config/db');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const { PERMISSIONS } = require('../../shared/permissions');

const router = express.Router();
router.use(authJwt, tenantGuard);

router.get('/', requirePermission(PERMISSIONS.PRODUCTS_READ), async (req, res, next) => {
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
      })),
    });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
