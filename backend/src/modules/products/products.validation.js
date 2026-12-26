const { z } = require('zod');

const barcodeItemSchema = z.object({
  id: z.string().uuid().optional(),
  barcode: z.string().trim().min(1).max(128),
  barcodeType: z.string().trim().max(30).default('CODE128'),
  isPrimary: z.boolean().default(false),
});

const createProductSchema = z.object({
  id: z.string().uuid().optional(),
  name: z.string().trim().min(1).max(200),
  description: z.string().trim().max(2000).nullable().optional(),
  itemType: z.enum(['PRODUCT', 'SERVICE']).default('PRODUCT'),
  categoryId: z.string().uuid().nullable().optional(),
  unitId: z.string().uuid().nullable().optional(),
  taxRateId: z.string().uuid().nullable().optional(),
  sku: z.string().trim().max(80).nullable().optional(),
  hsnSac: z.string().trim().max(20).nullable().optional(),
  purchasePricePaise: z.number().int().min(0).default(0),
  sellingPricePaise: z.number().int().min(0),
  mrpPaise: z.number().int().min(0).nullable().optional(),
  discountBps: z.number().int().min(0).max(10000).default(0),
  gstRateBps: z.number().int().min(0).max(2800).default(0),
  isTaxInclusive: z.boolean().default(false),
  trackInventory: z.boolean().default(true),
  stockQty: z.number().min(0).default(0),
  minStockAlert: z.number().min(0).default(0),
  barcodes: z.array(barcodeItemSchema).optional(),
  barcode: z.string().trim().max(128).nullable().optional(),
  barcodeType: z.string().trim().max(30).optional(),
});

const updateProductSchema = createProductSchema.partial().extend({
  baseVersion: z.number().int().min(1).optional(),
});

const addBarcodeSchema = z.object({
  id: z.string().uuid().optional(),
  barcode: z.string().trim().min(1).max(128),
  barcodeType: z.string().trim().max(30).default('CODE128'),
  isPrimary: z.boolean().default(false),
});

const bulkImportProductsSchema = z.object({
  csv: z.string().min(1).optional(),
  rows: z.array(z.record(z.any())).optional(),
});

module.exports = {
  createProductSchema,
  updateProductSchema,
  addBarcodeSchema,
  bulkImportProductsSchema,
};
