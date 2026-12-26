const { z } = require('zod');

const addressSchema = z.object({
  line1: z.string().trim().min(1).max(255),
  line2: z.string().trim().max(255).nullable().optional(),
  city: z.string().trim().max(100).nullable().optional(),
  stateName: z.string().trim().max(100).nullable().optional(),
  stateCode: z.string().trim().regex(/^[0-9]{2}$/, 'State code must be 2 digits').nullable().optional(),
  pincode: z.string().trim().regex(/^[A-Za-z0-9 -]{4,12}$/, 'Invalid PIN/postal code').nullable().optional(),
  country: z.string().trim().max(80).default('India'),
});

const createCustomerSchema = z.object({
  id: z.string().uuid().optional(),
  name: z.string().trim().min(2).max(200),
  customerType: z.enum(['INDIVIDUAL', 'BUSINESS']).default('INDIVIDUAL'),
  companyName: z.string().trim().max(200).nullable().optional(),
  phone: z
    .string()
    .trim()
    .regex(/^\+?[0-9]{8,15}$/, 'Invalid mobile number')
    .nullable()
    .optional(),
  email: z.string().trim().email('Invalid email address').nullable().optional(),
  gstin: z.string().trim().max(15).nullable().optional(),
  pan: z.string().trim().max(10).nullable().optional(),
  openingBalancePaise: z.number().int().default(0),
  creditLimitPaise: z.number().int().min(0).nullable().optional(),
  notes: z.string().trim().max(2000).nullable().optional(),
  billingAddress: addressSchema.nullable().optional(),
  shippingAddress: addressSchema.nullable().optional(),
  allowDuplicate: z.boolean().default(false),
});

const updateCustomerSchema = z.object({
  name: z.string().trim().min(2).max(200).optional(),
  customerType: z.enum(['INDIVIDUAL', 'BUSINESS']).optional(),
  companyName: z.string().trim().max(200).nullable().optional(),
  phone: z
    .string()
    .trim()
    .regex(/^\+?[0-9]{8,15}$/, 'Invalid mobile number')
    .nullable()
    .optional(),
  email: z.string().trim().email('Invalid email address').nullable().optional(),
  gstin: z.string().trim().max(15).nullable().optional(),
  pan: z.string().trim().max(10).nullable().optional(),
  creditLimitPaise: z.number().int().min(0).nullable().optional(),
  notes: z.string().trim().max(2000).nullable().optional(),
  billingAddress: addressSchema.nullable().optional(),
  shippingAddress: addressSchema.nullable().optional(),
  baseVersion: z.number().int().min(1).optional(),
});

const bulkImportSchema = z.object({
  csv: z.string().min(1).optional(),
  rows: z.array(z.record(z.any())).optional(),
  allowDuplicate: z.boolean().default(false),
});

module.exports = {
  createCustomerSchema,
  updateCustomerSchema,
  bulkImportSchema,
};
