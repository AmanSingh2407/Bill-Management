const express = require('express');
const { z } = require('zod');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const { enforceQuotaLimit } = require('../../middleware/entitlementGuard');
const validate = require('../../middleware/validate');
const { PERMISSIONS } = require('../../shared/permissions');
const invoicesService = require('./invoices.service');

const invoiceItemSchema = z.object({
  id: z.string().uuid().optional(),
  productId: z.string().uuid().nullable().optional(),
  lineOrder: z.number().int().min(0).optional(),
  itemName: z.string().min(1).max(200),
  description: z.string().max(500).nullable().optional(),
  sku: z.string().max(80).nullable().optional(),
  hsnSac: z.string().max(20).nullable().optional(),
  unitCode: z.string().max(20).nullable().optional(),
  quantity: z.number().positive(),
  unitPricePaise: z.number().int().min(0),
  discountPaise: z.number().int().min(0).optional(),
  discountType: z.enum(['AMOUNT', 'PERCENTAGE']).optional(),
  discountValue: z.number().int().min(0).optional(),
  isTaxInclusive: z.boolean().optional(),
  gstRateBps: z.number().int().min(0).max(10000).optional(),
  isCustomItem: z.boolean().optional(),
});

const upsertDraftSchema = z.object({
  id: z.string().uuid().optional(),
  customerId: z.string().uuid().nullable().optional(),
  deviceId: z.string().uuid().nullable().optional(),
  invoiceType: z
    .enum([
      'GST_TAX_INVOICE',
      'BILL_OF_SUPPLY',
      'NON_GST_INVOICE',
      'QUOTATION',
      'PROFORMA_INVOICE',
      'CREDIT_NOTE',
      'DEBIT_NOTE',
      'DELIVERY_CHALLAN',
      'PAYMENT_RECEIPT',
    ])
    .optional(),
  tempLocalNumber: z.string().max(80).nullable().optional(),
  financialYear: z.string().max(15).optional(),
  issueDate: z.string().optional(),
  dueDate: z.string().nullable().optional(),
  placeOfSupplyState: z.string().max(2).nullable().optional(),
  isInterState: z.boolean().optional(),
  isReverseCharge: z.boolean().optional(),
  isTaxInclusive: z.boolean().optional(),
  invoiceDiscountType: z.enum(['AMOUNT', 'PERCENTAGE']).optional(),
  invoiceDiscountValue: z.number().int().min(0).optional(),
  invoiceDiscountPaise: z.number().int().min(0).optional(),
  shippingPaise: z.number().int().min(0).optional(),
  otherChargesPaise: z.number().int().min(0).optional(),
  notes: z.string().max(2000).nullable().optional(),
  terms: z.string().max(2000).nullable().optional(),
  customerSnapshot: z.record(z.any()).nullable().optional(),
  businessSnapshot: z.record(z.any()).nullable().optional(),
  baseVersion: z.number().int().min(1).optional(),
  items: z.array(invoiceItemSchema).default([]),
});

const paymentSchema = z.object({
  id: z.string().uuid().optional(),
  invoiceId: z.string().uuid().optional(),
  customerId: z.string().uuid().nullable().optional(),
  mode: z.enum(['CASH', 'UPI', 'BANK_TRANSFER', 'CARD', 'CHEQUE', 'OTHER']),
  amountPaise: z.number().int().positive(),
  isRefund: z.boolean().optional(),
  status: z.enum(['VERIFIED', 'PENDING', 'FAILED']).optional(),
  paymentSource: z.enum(['LOCAL_RECORDED', 'SERVER_RECORDED', 'GATEWAY_VERIFIED']).optional(),
  gatewayVerified: z.boolean().optional(),
  referenceNo: z.string().max(120).nullable().optional(),
  idempotencyKey: z.string().uuid().optional(),
  notes: z.string().max(500).nullable().optional(),
  paidAt: z.string().optional(),
});

const reserveSeqSchema = z.object({
  deviceId: z.string().uuid().nullable().optional(),
  invoiceType: z.string().max(30).optional(),
  blockSize: z.number().int().min(1).max(200).optional(),
});

const cancelSchema = z.object({
  reason: z.string().min(2).max(255).optional(),
});

const noteSchema = z.object({
  reason: z.string().min(2).max(255),
  issueDate: z.string().optional(),
  notes: z.string().max(2000).nullable().optional(),
  items: z.array(invoiceItemSchema).optional(),
});

const finalizeSchema = z.object({
  templateSnapshot: z.record(z.any()).optional(),
});

const router = express.Router();
router.use(authJwt, tenantGuard);

/**
 * @swagger
 * tags:
 *   name: Invoices
 *   description: Invoice lifecycle, GST calculation verification, finalization numbering, Credit/Debit notes, and PDF export
 */

router.get('/', requirePermission(PERMISSIONS.INVOICES_READ), async (req, res, next) => {
  try {
    const data = await invoicesService.listInvoices(req.tenant.businessId, req.query);
    res.json({ success: true, data });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/calculate',
  requirePermission(PERMISSIONS.INVOICES_READ),
  validate(upsertDraftSchema),
  async (req, res, next) => {
    try {
      const calc = invoicesService.calculatePreliminaryTotals(req.body.items || [], req.body);
      res.json({ success: true, data: calc });
    } catch (err) {
      next(err);
    }
  }
);

router.post(
  '/reserve-sequence',
  requirePermission(PERMISSIONS.INVOICES_CREATE),
  validate(reserveSeqSchema),
  async (req, res, next) => {
    try {
      const range = await invoicesService.reserveSequenceRange(
        req.tenant.businessId,
        req.body.deviceId || null,
        req.body
      );
      res.json({ success: true, data: range });
    } catch (err) {
      next(err);
    }
  }
);

router.post(
  '/',
  requirePermission(PERMISSIONS.INVOICES_CREATE),
  enforceQuotaLimit('monthlyInvoices'),
  validate(upsertDraftSchema),
  async (req, res, next) => {
    try {
      const invoice = await invoicesService.upsertDraftInvoice(
        req.tenant.businessId,
        req.user.id,
        req.body,
        req.ip
      );
      res.status(201).json({ success: true, data: invoice });
    } catch (err) {
      next(err);
    }
  }
);

router.get('/:id', requirePermission(PERMISSIONS.INVOICES_READ), async (req, res, next) => {
  try {
    const invoice = await invoicesService.getInvoiceById(req.tenant.businessId, req.params.id);
    res.json({ success: true, data: invoice });
  } catch (err) {
    next(err);
  }
});

router.put(
  '/:id',
  requirePermission(PERMISSIONS.INVOICES_CREATE),
  validate(upsertDraftSchema),
  async (req, res, next) => {
    try {
      const invoice = await invoicesService.upsertDraftInvoice(
        req.tenant.businessId,
        req.user.id,
        { ...req.body, id: req.params.id },
        req.ip
      );
      res.json({ success: true, data: invoice });
    } catch (err) {
      next(err);
    }
  }
);

router.post(
  '/:id/finalize',
  requirePermission(PERMISSIONS.INVOICES_FINALIZE),
  validate(finalizeSchema),
  async (req, res, next) => {
    try {
      const finalized = await invoicesService.finalizeInvoice(
        req.tenant.businessId,
        req.params.id,
        req.user.id,
        req.body,
        req.ip
      );
      res.json({ success: true, data: finalized });
    } catch (err) {
      next(err);
    }
  }
);

router.post(
  '/:id/cancel',
  requirePermission(PERMISSIONS.INVOICES_CANCEL),
  validate(cancelSchema),
  async (req, res, next) => {
    try {
      const cancelled = await invoicesService.cancelInvoice(
        req.tenant.businessId,
        req.params.id,
        req.user.id,
        req.body.reason || 'Cancelled',
        req.ip
      );
      res.json({ success: true, data: cancelled });
    } catch (err) {
      next(err);
    }
  }
);

router.get('/:id/pdf', requirePermission(PERMISSIONS.INVOICES_READ), async (req, res, next) => {
  try {
    const { filename, buffer } = await invoicesService.generateInvoicePdfBuffer(
      req.tenant.businessId,
      req.params.id
    );
    res.setHeader('Content-Type', 'application/pdf');
    res.setHeader('Content-Disposition', `inline; filename="${filename}"`);
    res.send(buffer);
  } catch (err) {
    next(err);
  }
});

router.post(
  '/:id/credit-notes',
  requirePermission(PERMISSIONS.INVOICES_CREATE),
  validate(noteSchema),
  async (req, res, next) => {
    try {
      const note = await invoicesService.createLinkedNote(
        req.tenant.businessId,
        req.params.id,
        req.user.id,
        'CREDIT_NOTE',
        req.body,
        req.ip
      );
      res.status(201).json({ success: true, data: note });
    } catch (err) {
      next(err);
    }
  }
);

router.post(
  '/:id/debit-notes',
  requirePermission(PERMISSIONS.INVOICES_CREATE),
  validate(noteSchema),
  async (req, res, next) => {
    try {
      const note = await invoicesService.createLinkedNote(
        req.tenant.businessId,
        req.params.id,
        req.user.id,
        'DEBIT_NOTE',
        req.body,
        req.ip
      );
      res.status(201).json({ success: true, data: note });
    } catch (err) {
      next(err);
    }
  }
);

router.delete('/:id', requirePermission(PERMISSIONS.INVOICES_CREATE), async (req, res, next) => {
  try {
    const result = await invoicesService.deleteDraftInvoice(
      req.tenant.businessId,
      req.params.id,
      req.user.id,
      req.ip
    );
    res.json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
});

router.get('/:id/payments', requirePermission(PERMISSIONS.PAYMENTS_READ), async (req, res, next) => {
  try {
    const payments = await invoicesService.listInvoicePayments(req.tenant.businessId, req.params.id);
    res.json({ success: true, data: payments });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/:id/payments',
  requirePermission(PERMISSIONS.PAYMENTS_WRITE),
  validate(paymentSchema),
  async (req, res, next) => {
    try {
      const payment = await invoicesService.recordPayment(
        req.tenant.businessId,
        req.user.id,
        { ...req.body, invoiceId: req.params.id },
        req.ip
      );
      res.status(201).json({ success: true, data: payment });
    } catch (err) {
      next(err);
    }
  }
);

module.exports = router;
