const express = require('express');
const { z } = require('zod');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const validate = require('../../middleware/validate');
const { PERMISSIONS } = require('../../shared/permissions');
const invoicesService = require('../invoices/invoices.service');

const createQuotationSchema = z.object({
  id: z.string().uuid().optional(),
  invoiceType: z.enum(['QUOTATION', 'PROFORMA_INVOICE']).optional(),
  customerId: z.string().uuid().nullable().optional(),
  issueDate: z.string().optional(),
  validityDate: z.string().nullable().optional(),
  placeOfSupplyState: z.string().max(2).nullable().optional(),
  isInterState: z.boolean().optional(),
  invoiceDiscountType: z.enum(['AMOUNT', 'PERCENTAGE']).optional(),
  invoiceDiscountValue: z.number().int().min(0).optional(),
  invoiceDiscountPaise: z.number().int().min(0).optional(),
  shippingPaise: z.number().int().min(0).optional(),
  otherChargesPaise: z.number().int().min(0).optional(),
  notes: z.string().max(2000).nullable().optional(),
  terms: z.string().max(2000).nullable().optional(),
  customerSnapshot: z.record(z.any()).nullable().optional(),
  businessSnapshot: z.record(z.any()).nullable().optional(),
  items: z.array(z.record(z.any())).min(1),
});

const convertSchema = z.object({
  targetInvoiceType: z.enum(['GST_TAX_INVOICE', 'BILL_OF_SUPPLY', 'NON_GST_INVOICE']).optional(),
  finalizeImmediately: z.boolean().optional(),
});

const router = express.Router();
router.use(authJwt, tenantGuard);

/**
 * @swagger
 * tags:
 *   name: Quotations
 *   description: Quotations, Proforma invoices, and conversion to Tax Invoices
 */

router.get('/', requirePermission(PERMISSIONS.INVOICES_READ), async (req, res, next) => {
  try {
    const list = await invoicesService.listQuotations(req.tenant.businessId);
    res.json({ success: true, data: list });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/',
  requirePermission(PERMISSIONS.INVOICES_CREATE),
  validate(createQuotationSchema),
  async (req, res, next) => {
    try {
      const q = await invoicesService.createQuotation(
        req.tenant.businessId,
        req.user.id,
        req.body,
        req.ip
      );
      res.status(201).json({ success: true, data: q });
    } catch (err) {
      next(err);
    }
  }
);

router.get('/:id', requirePermission(PERMISSIONS.INVOICES_READ), async (req, res, next) => {
  try {
    const q = await invoicesService.getInvoiceById(req.tenant.businessId, req.params.id);
    res.json({ success: true, data: q });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/:id/convert',
  requirePermission(PERMISSIONS.INVOICES_CREATE),
  validate(convertSchema),
  async (req, res, next) => {
    try {
      const converted = await invoicesService.convertQuotationToInvoice(
        req.tenant.businessId,
        req.params.id,
        req.user.id,
        req.body,
        req.ip
      );
      res.status(201).json({ success: true, data: converted });
    } catch (err) {
      next(err);
    }
  }
);

module.exports = router;
