const { z } = require('zod');

const BUSINESS_CATEGORIES = [
  'RETAIL',
  'WHOLESALE',
  'DISTRIBUTOR',
  'MANUFACTURER',
  'SERVICE_PROVIDER',
  'FREELANCER',
  'RESTAURANT',
  'SMB',
  'OTHER',
];

const createBusinessSchema = z.object({
  name: z.string().trim().min(2).max(200),
  legalName: z.string().trim().max(200).optional(),
  category: z.string().trim().min(2).max(80).default('RETAIL'),
  email: z.string().trim().email().optional(),
  phone: z.string().trim().max(20).optional(),
  website: z.string().trim().max(255).optional(),
  addressLine1: z.string().trim().max(255).optional(),
  addressLine2: z.string().trim().max(255).optional(),
  city: z.string().trim().max(100).optional(),
  stateName: z.string().trim().max(100).optional(),
  stateCode: z.string().trim().regex(/^[0-9]{2}$/, 'State code must be 2 digits').optional(),
  pincode: z.string().trim().max(20).optional(),
  country: z.string().trim().max(80).default('India'),
  currencyCode: z.string().trim().length(3).default('INR'),
  financialYearStartMonth: z.number().int().min(1).max(12).default(4),
  isGstEnabled: z.boolean().default(false),
  gstin: z.string().trim().max(15).optional(),
  registrationType: z.enum(['UNREGISTERED', 'REGULAR', 'COMPOSITION', 'SEZ']).default('UNREGISTERED'),
  invoicePrefix: z.string().trim().min(1).max(20).default('INV'),
  bankName: z.string().trim().max(150).optional(),
  bankAccountNumber: z.string().trim().max(50).optional(),
  bankIfsc: z.string().trim().max(20).optional(),
  bankBranch: z.string().trim().max(150).optional(),
  upiId: z.string().trim().max(150).optional(),
});

const updateBusinessSchema = z.object({
  name: z.string().trim().min(2).max(200).optional(),
  legalName: z.string().trim().max(200).nullable().optional(),
  category: z.string().trim().min(2).max(80).optional(),
  email: z.string().trim().email().nullable().optional(),
  phone: z.string().trim().max(20).nullable().optional(),
  website: z.string().trim().max(255).nullable().optional(),
  addressLine1: z.string().trim().max(255).nullable().optional(),
  addressLine2: z.string().trim().max(255).nullable().optional(),
  city: z.string().trim().max(100).nullable().optional(),
  stateName: z.string().trim().max(100).nullable().optional(),
  stateCode: z.string().trim().regex(/^[0-9]{2}$/).nullable().optional(),
  pincode: z.string().trim().max(20).nullable().optional(),
  financialYearStartMonth: z.number().int().min(1).max(12).optional(),
  gst: z
    .object({
      isGstEnabled: z.boolean().optional(),
      gstin: z.string().trim().max(15).nullable().optional(),
      stateCode: z.string().trim().regex(/^[0-9]{2}$/).nullable().optional(),
      registrationType: z.enum(['UNREGISTERED', 'REGULAR', 'COMPOSITION', 'SEZ']).optional(),
      defaultReverseCharge: z.boolean().optional(),
      defaultTaxInclusive: z.boolean().optional(),
    })
    .optional(),
  settings: z
    .object({
      defaultTemplateId: z.string().uuid().nullable().optional(),
      invoicePrefix: z.string().trim().min(1).max(20).optional(),
      quotationPrefix: z.string().trim().min(1).max(20).optional(),
      proformaPrefix: z.string().trim().min(1).max(20).optional(),
      creditNotePrefix: z.string().trim().min(1).max(20).optional(),
      debitNotePrefix: z.string().trim().min(1).max(20).optional(),
      challanPrefix: z.string().trim().min(1).max(20).optional(),
      receiptPrefix: z.string().trim().min(1).max(20).optional(),
      defaultDueDays: z.number().int().min(0).max(365).optional(),
      enableRoundOff: z.boolean().optional(),
      bankName: z.string().trim().max(150).nullable().optional(),
      bankAccountNumber: z.string().trim().max(50).nullable().optional(),
      bankIfsc: z.string().trim().max(20).nullable().optional(),
      bankBranch: z.string().trim().max(150).nullable().optional(),
      upiId: z.string().trim().max(150).nullable().optional(),
      defaultTerms: z.string().max(4000).nullable().optional(),
      defaultNotes: z.string().max(4000).nullable().optional(),
      categoryConfig: z.record(z.any()).nullable().optional(),
    })
    .optional(),
});

const addMemberSchema = z.object({
  identifier: z.string().trim().min(3).max(255),
  role: z.enum(['ADMIN', 'ACCOUNTANT', 'SALESPERSON', 'VIEWER']),
  permissions: z.array(z.string()).optional(),
});

const updateMemberSchema = z.object({
  role: z.enum(['OWNER', 'ADMIN', 'ACCOUNTANT', 'SALESPERSON', 'VIEWER']).optional(),
  permissions: z.array(z.string()).optional(),
  status: z.enum(['ACTIVE', 'SUSPENDED']).optional(),
});

module.exports = {
  BUSINESS_CATEGORIES,
  createBusinessSchema,
  updateBusinessSchema,
  addMemberSchema,
  updateMemberSchema,
};
