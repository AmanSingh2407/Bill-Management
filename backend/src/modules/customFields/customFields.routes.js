const express = require('express');
const { v4: uuidv4 } = require('uuid');
const { z } = require('zod');
const db = require('../../config/db');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const validate = require('../../middleware/validate');
const { PERMISSIONS } = require('../../shared/permissions');
const { BadRequestError, NotFoundError } = require('../../shared/errors');

const UNSAFE_SCRIPT = /<\s*script|javascript\s*:|on\w+\s*=|eval\s*\(/i;

const ENTITY_TYPES = ['PRODUCT', 'CUSTOMER', 'SUPPLIER', 'INVOICE', 'PURCHASE', 'SERVICE', 'JOB_CARD'];
const FIELD_TYPES = [
  'TEXT',
  'LONG_TEXT',
  'INTEGER',
  'DECIMAL',
  'DATE',
  'DATETIME',
  'DROPDOWN',
  'MULTI_SELECT',
  'CHECKBOX',
  'BOOLEAN',
  'EMAIL',
  'PHONE',
  'URL',
  'IMAGE',
  'FILE',
];

const fieldSchema = z.object({
  entityType: z.enum(ENTITY_TYPES),
  fieldKey: z.string().regex(/^[a-z][a-z0-9_]{1,60}$/),
  label: z.string().min(1).max(120),
  fieldType: z.enum(FIELD_TYPES).default('TEXT'),
  placeholder: z.string().max(200).nullable().optional(),
  defaultValue: z.string().max(500).nullable().optional(),
  options: z.array(z.string().max(120)).max(100).optional(),
  validation: z.record(z.any()).optional(),
  isRequired: z.boolean().default(false),
  isSearchable: z.boolean().default(false),
  isFilterable: z.boolean().default(false),
  showOnInvoice: z.boolean().default(false),
  sortOrder: z.number().int().min(0).max(500).default(0),
});

const router = express.Router();
router.use(authJwt, tenantGuard);

router.get('/', requirePermission(PERMISSIONS.BUSINESS_READ), async (req, res, next) => {
  try {
    const entityType = req.query.entityType ? String(req.query.entityType).toUpperCase() : null;
    const rows = entityType
      ? await db.query(
          'SELECT * FROM custom_field_definitions WHERE business_id = ? AND entity_type = ? AND is_active = 1 ORDER BY sort_order ASC',
          [req.tenant.businessId, entityType]
        )
      : await db.query(
          'SELECT * FROM custom_field_definitions WHERE business_id = ? AND is_active = 1 ORDER BY entity_type ASC, sort_order ASC',
          [req.tenant.businessId]
        );
    res.json({
      success: true,
      data: rows.map((r) => ({
        id: r.id,
        businessId: r.business_id,
        entityType: r.entity_type,
        fieldKey: r.field_key,
        label: r.label,
        fieldType: r.field_type,
        placeholder: r.placeholder,
        defaultValue: r.default_value,
        options: typeof r.options_json === 'string' ? JSON.parse(r.options_json) : (r.options_json || []),
        isRequired: Boolean(r.is_required),
        isSearchable: Boolean(r.is_searchable),
        isFilterable: Boolean(r.is_filterable),
        showOnInvoice: Boolean(r.show_on_invoice),
        sortOrder: Number(r.sort_order),
        schemaVersion: Number(r.schema_version),
      })),
    });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/',
  requirePermission(PERMISSIONS.SETTINGS_WRITE),
  validate(fieldSchema),
  async (req, res, next) => {
    try {
      const b = req.body;
      if (UNSAFE_SCRIPT.test(b.label) || UNSAFE_SCRIPT.test(b.placeholder || '') || UNSAFE_SCRIPT.test(b.defaultValue || '')) {
        throw new BadRequestError('Executable code is disallowed inside custom field definitions');
      }
      const id = uuidv4();
      await db.query(
        `INSERT INTO custom_field_definitions (
           id, business_id, entity_type, field_key, label, field_type,
           placeholder, default_value, options_json, validation_json,
           is_required, is_searchable, is_filterable, show_on_invoice, sort_order
         ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          id,
          req.tenant.businessId,
          b.entityType,
          b.fieldKey,
          b.label,
          b.fieldType,
          b.placeholder || null,
          b.defaultValue || null,
          b.options ? JSON.stringify(b.options) : null,
          b.validation ? JSON.stringify(b.validation) : null,
          b.isRequired ? 1 : 0,
          b.isSearchable ? 1 : 0,
          b.isFilterable ? 1 : 0,
          b.showOnInvoice ? 1 : 0,
          b.sortOrder,
        ]
      );
      res.status(201).json({ success: true, data: { id, ...b } });
    } catch (err) {
      next(err);
    }
  }
);

router.delete('/:id', requirePermission(PERMISSIONS.SETTINGS_WRITE), async (req, res, next) => {
  try {
    const result = await db.query(
      'UPDATE custom_field_definitions SET is_active = 0 WHERE id = ? AND business_id = ?',
      [req.params.id, req.tenant.businessId]
    );
    if (!result.affectedRows) throw new NotFoundError('Custom field not found');
    res.json({ success: true, data: { deleted: true, id: req.params.id } });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
