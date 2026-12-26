const { z } = require('zod');
const { BadRequestError } = require('../../shared/errors');

const UNSAFE_PATTERN = /<\s*script|javascript\s*:|on\w+\s*=|<\s*iframe|eval\s*\(/i;

function assertSafeString(val, fieldName) {
  if (typeof val === 'string' && UNSAFE_PATTERN.test(val)) {
    throw new BadRequestError(`Unsafe markup/script content is not allowed in ${fieldName}`, null, 'UNSAFE_TEMPLATE_CONTENT');
  }
}

const ELEMENT_TYPES = [
  'header',
  'businessLogo',
  'businessInfo',
  'customerInfo',
  'shippingInfo',
  'invoiceMeta',
  'productTable',
  'taxSummary',
  'totals',
  'paymentDetails',
  'upiQr',
  'signature',
  'stamp',
  'notesTerms',
  'footer',
  'customText',
  'divider',
];

const COLUMN_KEYS = [
  'sr',
  'name',
  'description',
  'sku',
  'barcode',
  'hsn',
  'qty',
  'unit',
  'rate',
  'disc',
  'gst',
  'cgst',
  'sgst',
  'igst',
  'taxable',
  'total',
];

const elementSchema = z.object({
  id: z.string().min(1).max(80),
  type: z.enum(ELEMENT_TYPES),
  label: z.string().min(1).max(100),
  visible: z.boolean().default(true),
  order: z.number().int().min(0).max(200),
  align: z.enum(['LEFT', 'CENTER', 'RIGHT']).default('LEFT'),
  widthPct: z.number().min(10).max(100).default(100),
  heightPx: z.number().min(0).max(400).default(0),
  fontSize: z.number().min(6).max(36).default(10),
  fontWeight: z.enum(['NORMAL', 'MEDIUM', 'BOLD']).default('NORMAL'),
  textColorHex: z.string().regex(/^#[0-9A-Fa-f]{6}$/).default('#0F172A'),
  bgColorHex: z.string().regex(/^#[0-9A-Fa-f]{6}$/).nullable().optional(),
  borderWidth: z.number().min(0).max(6).default(0),
  borderColorHex: z.string().regex(/^#[0-9A-Fa-f]{6}$/).default('#CBD5E1'),
  paddingPx: z.number().min(0).max(40).default(6),
  marginBottomPx: z.number().min(0).max(40).default(8),
  customText: z.string().max(1000).nullable().optional(),
});

const columnSchema = z.object({
  key: z.enum(COLUMN_KEYS),
  label: z.string().min(1).max(60),
  visible: z.boolean().default(true),
  order: z.number().int().min(0).max(50),
  widthWeight: z.number().min(0.4).max(6).default(1.0),
  align: z.enum(['LEFT', 'CENTER', 'RIGHT']).default('LEFT'),
});

const templateConfigSchema = z.object({
  id: z.string().optional(),
  name: z.string().min(1).max(120).default('Professional Blue'),
  description: z.string().max(500).nullable().optional(),
  presetKey: z.string().max(64).nullable().optional(),
  supportedDocTypes: z.array(z.string()).default(['GST_TAX_INVOICE', 'BILL_OF_SUPPLY', 'NON_GST_INVOICE', 'QUOTATION', 'PROFORMA_INVOICE']),
  pageSize: z.enum(['A4', 'A5', 'THERMAL_80MM', 'THERMAL_58MM', 'CUSTOM']).default('A4'),
  orientation: z.enum(['PORTRAIT', 'LANDSCAPE']).default('PORTRAIT'),
  customWidthMm: z.number().min(40).max(450).default(210),
  customHeightMm: z.number().min(50).max(600).default(297),
  marginTopMm: z.number().min(2).max(40).default(10),
  marginRightMm: z.number().min(2).max(40).default(10),
  marginBottomMm: z.number().min(2).max(40).default(10),
  marginLeftMm: z.number().min(2).max(40).default(10),
  sectionSpacingPx: z.number().min(2).max(32).default(10),
  pageBorderWidth: z.number().min(0).max(4).default(0),
  showPageNumbers: z.boolean().default(true),
  primaryColorHex: z.string().regex(/^#[0-9A-Fa-f]{6}$/).default('#0B2545'),
  accentColorHex: z.string().regex(/^#[0-9A-Fa-f]{6}$/).default('#1D63DC'),
  backgroundColorHex: z.string().regex(/^#[0-9A-Fa-f]{6}$/).default('#FFFFFF'),
  fontFamily: z.enum(['NotoSans', 'Helvetica', 'Times', 'Courier']).default('NotoSans'),
  baseFontSize: z.number().min(6).max(18).default(9),
  headingScale: z.number().min(1.0).max(2.5).default(1.6),
  showLogo: z.boolean().default(true),
  showBusinessAddress: z.boolean().default(true),
  showBusinessPhone: z.boolean().default(true),
  showBusinessEmail: z.boolean().default(true),
  showBusinessWebsite: z.boolean().default(false),
  tagline: z.string().max(180).nullable().optional(),
  showGstin: z.boolean().default(true),
  showShippingAddress: z.boolean().default(true),
  showHsnSac: z.boolean().default(true),
  showDiscountColumn: z.boolean().default(true),
  showTaxBreakdown: z.boolean().default(true),
  showProductTaxColumns: z.boolean().default(false),
  showAmountInWords: z.boolean().default(true),
  showBankDetails: z.boolean().default(true),
  showUpiQr: z.boolean().default(true),
  showSignature: z.boolean().default(true),
  showStamp: z.boolean().default(false),
  showTableHeaderRepeat: z.boolean().default(true),
  tableBorderStyle: z.enum(['GRID', 'HORIZONTAL', 'MINIMAL']).default('GRID'),
  tableRowPaddingPx: z.number().min(2).max(14).default(5),
  logoUrl: z.string().max(500).nullable().optional(),
  signatureUrl: z.string().max(500).nullable().optional(),
  stampUrl: z.string().max(500).nullable().optional(),
  customTerms: z.string().max(1500).nullable().optional(),
  returnPolicy: z.string().max(1000).nullable().optional(),
  paymentInstructions: z.string().max(1000).nullable().optional(),
  footerText: z.string().max(500).default('Thank you for your business!'),
  elements: z.array(elementSchema).max(40).optional(),
  productColumns: z.array(columnSchema).max(20).optional(),
});

function defaultElements() {
  return [
    { id: 'el-header', type: 'header', label: 'Header Banner & Logo', visible: true, order: 0, align: 'LEFT', widthPct: 100, heightPx: 0, fontSize: 14, fontWeight: 'BOLD', textColorHex: '#0B2545', paddingPx: 6, marginBottomPx: 8 },
    { id: 'el-parties', type: 'customerInfo', label: 'Bill To & Invoice Meta', visible: true, order: 1, align: 'LEFT', widthPct: 100, heightPx: 0, fontSize: 9, fontWeight: 'NORMAL', textColorHex: '#0F172A', paddingPx: 8, marginBottomPx: 10 },
    { id: 'el-items', type: 'productTable', label: 'Product / Service Table', visible: true, order: 2, align: 'LEFT', widthPct: 100, heightPx: 0, fontSize: 9, fontWeight: 'NORMAL', textColorHex: '#0F172A', paddingPx: 5, marginBottomPx: 10 },
    { id: 'el-tax', type: 'taxSummary', label: 'HSN / GST Tax Summary', visible: true, order: 3, align: 'LEFT', widthPct: 100, heightPx: 0, fontSize: 8.5, fontWeight: 'NORMAL', textColorHex: '#0F172A', paddingPx: 5, marginBottomPx: 10 },
    { id: 'el-totals-pay', type: 'totals', label: 'Totals, Amount in Words & UPI QR', visible: true, order: 4, align: 'LEFT', widthPct: 100, heightPx: 0, fontSize: 9.5, fontWeight: 'BOLD', textColorHex: '#0B2545', paddingPx: 6, marginBottomPx: 10 },
    { id: 'el-sign', type: 'signature', label: 'Signature & Stamp', visible: true, order: 5, align: 'RIGHT', widthPct: 100, heightPx: 0, fontSize: 8.5, fontWeight: 'BOLD', textColorHex: '#0F172A', paddingPx: 4, marginBottomPx: 8 },
    { id: 'el-footer', type: 'footer', label: 'Footer & Legal Declaration', visible: true, order: 6, align: 'CENTER', widthPct: 100, heightPx: 0, fontSize: 8, fontWeight: 'NORMAL', textColorHex: '#475569', paddingPx: 4, marginBottomPx: 4 },
  ];
}

function defaultProductColumns() {
  return [
    { key: 'sr', label: '#', visible: true, order: 0, widthWeight: 0.6, align: 'CENTER' },
    { key: 'name', label: 'Item Description', visible: true, order: 1, widthWeight: 3.0, align: 'LEFT' },
    { key: 'sku', label: 'SKU', visible: false, order: 2, widthWeight: 1.0, align: 'LEFT' },
    { key: 'hsn', label: 'HSN/SAC', visible: true, order: 3, widthWeight: 1.1, align: 'CENTER' },
    { key: 'qty', label: 'Qty', visible: true, order: 4, widthWeight: 0.9, align: 'RIGHT' },
    { key: 'unit', label: 'Unit', visible: false, order: 5, widthWeight: 0.8, align: 'CENTER' },
    { key: 'rate', label: 'Rate', visible: true, order: 6, widthWeight: 1.2, align: 'RIGHT' },
    { key: 'disc', label: 'Disc', visible: true, order: 7, widthWeight: 1.0, align: 'RIGHT' },
    { key: 'gst', label: 'GST%', visible: true, order: 8, widthWeight: 0.9, align: 'RIGHT' },
    { key: 'taxable', label: 'Taxable', visible: false, order: 9, widthWeight: 1.2, align: 'RIGHT' },
    { key: 'total', label: 'Total', visible: true, order: 10, widthWeight: 1.4, align: 'RIGHT' },
  ];
}

const PREDEFINED_PRESETS = [
  {
    presetKey: 'professional_blue',
    name: 'Professional Blue',
    description: 'Clean enterprise Navy & Blue layout balanced for B2B & GST invoices.',
    pageSize: 'A4',
    orientation: 'PORTRAIT',
    primaryColorHex: '#0B2545',
    accentColorHex: '#1D63DC',
    backgroundColorHex: '#FFFFFF',
    fontFamily: 'NotoSans',
    tableBorderStyle: 'GRID',
  },
  {
    presetKey: 'minimal_white',
    name: 'Minimal White',
    description: 'Airy borderless typographic layout with generous whitespace.',
    pageSize: 'A4',
    orientation: 'PORTRAIT',
    primaryColorHex: '#1E293B',
    accentColorHex: '#64748B',
    backgroundColorHex: '#FFFFFF',
    fontFamily: 'Helvetica',
    tableBorderStyle: 'MINIMAL',
  },
  {
    presetKey: 'modern_business',
    name: 'Modern Business',
    description: 'Contemporary teal-navy accent design with strong section contrast.',
    pageSize: 'A4',
    orientation: 'PORTRAIT',
    primaryColorHex: '#0F766E',
    accentColorHex: '#14B8A6',
    backgroundColorHex: '#FFFFFF',
    fontFamily: 'NotoSans',
    tableBorderStyle: 'HORIZONTAL',
  },
  {
    presetKey: 'classic_invoice',
    name: 'Classic Invoice',
    description: 'Traditional bordered serif ledger format for formal accounting.',
    pageSize: 'A4',
    orientation: 'PORTRAIT',
    primaryColorHex: '#1F2937',
    accentColorHex: '#4B5563',
    backgroundColorHex: '#FFFFFF',
    fontFamily: 'Times',
    pageBorderWidth: 1,
    tableBorderStyle: 'GRID',
  },
  {
    presetKey: 'corporate_dark',
    name: 'Corporate Dark',
    description: 'High-contrast charcoal header with crisp monochrome columns.',
    pageSize: 'A4',
    orientation: 'PORTRAIT',
    primaryColorHex: '#111827',
    accentColorHex: '#3B82F6',
    backgroundColorHex: '#FFFFFF',
    fontFamily: 'NotoSans',
    tableBorderStyle: 'GRID',
  },
  {
    presetKey: 'retail_invoice',
    name: 'Retail Invoice',
    description: 'Fast counter A5 invoice highlighting MRP/discount & UPI QR.',
    pageSize: 'A5',
    orientation: 'PORTRAIT',
    primaryColorHex: '#1D4ED8',
    accentColorHex: '#2563EB',
    backgroundColorHex: '#FFFFFF',
    showHsnSac: false,
    showBankDetails: false,
    showUpiQr: true,
    tableBorderStyle: 'HORIZONTAL',
  },
  {
    presetKey: 'wholesale_invoice',
    name: 'Wholesale Invoice',
    description: 'Landscape wide-table breakdown showing HSN, Unit, Taxable & CGST/SGST.',
    pageSize: 'A4',
    orientation: 'LANDSCAPE',
    primaryColorHex: '#0B2545',
    accentColorHex: '#0284C7',
    backgroundColorHex: '#FFFFFF',
    showShippingAddress: true,
    showProductTaxColumns: true,
    tableBorderStyle: 'GRID',
  },
  {
    presetKey: 'service_invoice',
    name: 'Service Invoice',
    description: 'Streamlined SAC-ready consulting & SaaS retainer template with bank wire info.',
    pageSize: 'A4',
    orientation: 'PORTRAIT',
    primaryColorHex: '#312E81',
    accentColorHex: '#6366F1',
    backgroundColorHex: '#FFFFFF',
    showDiscountColumn: false,
    showBankDetails: true,
    tableBorderStyle: 'HORIZONTAL',
  },
  {
    presetKey: 'restaurant_receipt',
    name: 'Restaurant Receipt',
    description: '80mm POS thermal slip with crisp itemized totals, GST & welcome footer.',
    pageSize: 'THERMAL_80MM',
    orientation: 'PORTRAIT',
    primaryColorHex: '#0F172A',
    accentColorHex: '#334155',
    backgroundColorHex: '#FFFFFF',
    showBankDetails: false,
    showSignature: false,
    footerText: 'Thank you for dining with us! Visit again.',
  },
  {
    presetKey: 'compact_thermal',
    name: 'Compact Thermal Receipt',
    description: 'Ultra-compact 58mm roll receipt optimized for mobile Bluetooth printers.',
    pageSize: 'THERMAL_58MM',
    orientation: 'PORTRAIT',
    primaryColorHex: '#0F172A',
    accentColorHex: '#475569',
    backgroundColorHex: '#FFFFFF',
    showBankDetails: false,
    showSignature: false,
    showUpiQr: false,
    baseFontSize: 7.5,
  },
];

function validateAndNormalizeTemplate(input) {
  const parsed = templateConfigSchema.parse(input || {});
  assertSafeString(parsed.name, 'name');
  assertSafeString(parsed.description, 'description');
  assertSafeString(parsed.tagline, 'tagline');
  assertSafeString(parsed.footerText, 'footerText');
  assertSafeString(parsed.customTerms, 'customTerms');
  assertSafeString(parsed.returnPolicy, 'returnPolicy');
  assertSafeString(parsed.paymentInstructions, 'paymentInstructions');

  const elements = (parsed.elements && parsed.elements.length > 0 ? parsed.elements : defaultElements())
    .map((el, idx) => {
      assertSafeString(el.label, `elements[${idx}].label`);
      assertSafeString(el.customText, `elements[${idx}].customText`);
      return { ...el, order: el.order ?? idx };
    })
    .sort((a, b) => a.order - b.order);

  const columns = (parsed.productColumns && parsed.productColumns.length > 0 ? parsed.productColumns : defaultProductColumns())
    .map((c, idx) => {
      assertSafeString(c.label, `productColumns[${idx}].label`);
      return { ...c, order: c.order ?? idx };
    })
    .sort((a, b) => a.order - b.order);

  return {
    ...parsed,
    elements,
    productColumns: columns,
  };
}

module.exports = {
  ELEMENT_TYPES,
  COLUMN_KEYS,
  PREDEFINED_PRESETS,
  defaultElements,
  defaultProductColumns,
  validateAndNormalizeTemplate,
};
