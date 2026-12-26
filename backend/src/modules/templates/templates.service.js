const { v4: uuidv4 } = require('uuid');
const db = require('../../config/db');
const { BadRequestError, ConflictError, NotFoundError } = require('../../shared/errors');
const { writeAuditLog } = require('../../shared/audit');
const { saveBusinessAsset } = require('../../shared/storage');
const { buildSimpleInvoicePdf } = require('../../shared/pdfGenerator');
const { PREDEFINED_PRESETS, validateAndNormalizeTemplate } = require('./template.schema');

function parseJsonSafe(val, fallback) {
  if (val == null) return fallback;
  if (typeof val === 'object') return val;
  try {
    return JSON.parse(val);
  } catch (_) {
    return fallback;
  }
}

function mapTemplateRow(row, versionRow = null) {
  const schema = validateAndNormalizeTemplate(
    parseJsonSafe(versionRow?.schema_json, {
      id: row.id,
      name: row.name,
      description: row.description,
      presetKey: row.preset_key,
      pageSize: row.page_size,
      orientation: row.orientation,
      customWidthMm: Number(row.custom_width_mm || 210),
      customHeightMm: Number(row.custom_height_mm || 297),
    })
  );

  return {
    id: row.id,
    businessId: row.business_id,
    name: row.name,
    description: row.description || null,
    presetKey: row.preset_key || null,
    supportedDocTypes: parseJsonSafe(row.supported_doc_types_json, schema.supportedDocTypes),
    pageSize: row.page_size,
    orientation: row.orientation,
    customWidthMm: Number(row.custom_width_mm || 210),
    customHeightMm: Number(row.custom_height_mm || 297),
    isDefault: Boolean(row.is_default),
    activeVersionId: row.active_version_id,
    activeVersionNumber: versionRow ? Number(versionRow.version_number) : 1,
    config: { ...schema, id: row.id, name: row.name },
    version: Number(row.version || 1),
    createdAt: row.created_at,
    updatedAt: row.updated_at,
    deletedAt: row.deleted_at || null,
  };
}

async function listTemplates(businessId) {
  const rows = await db.query(
    'SELECT * FROM invoice_templates WHERE business_id = ? AND deleted_at IS NULL AND is_active = 1 ORDER BY is_default DESC, updated_at DESC',
    [businessId]
  );
  if (rows.length === 0) return [];

  const verIds = rows.map((r) => r.active_version_id).filter(Boolean);
  const verMap = new Map();
  if (verIds.length > 0) {
    const placeholders = verIds.map(() => '?').join(',');
    const verRows = await db.query(
      `SELECT * FROM template_versions WHERE business_id = ? AND id IN (${placeholders})`,
      [businessId, ...verIds]
    );
    for (const v of verRows) verMap.set(v.id, v);
  }
  return rows.map((r) => mapTemplateRow(r, verMap.get(r.active_version_id)));
}

function listPresets() {
  return PREDEFINED_PRESETS.map((p) => validateAndNormalizeTemplate(p));
}

async function getTemplateById(businessId, templateId) {
  const rows = await db.query(
    'SELECT * FROM invoice_templates WHERE id = ? AND business_id = ? AND deleted_at IS NULL LIMIT 1',
    [templateId, businessId]
  );
  if (!rows[0]) throw new NotFoundError('Template not found');
  let ver = null;
  if (rows[0].active_version_id) {
    const vers = await db.query(
      'SELECT * FROM template_versions WHERE id = ? AND business_id = ? LIMIT 1',
      [rows[0].active_version_id, businessId]
    );
    ver = vers[0] || null;
  }
  return mapTemplateRow(rows[0], ver);
}

async function createTemplate(businessId, userId, input, ipAddress = null) {
  const normalized = validateAndNormalizeTemplate(input);
  const templateId = input.id || uuidv4();
  const versionId = uuidv4();
  const isDefault = Boolean(input.isDefault);

  await db.withTransaction(async (conn) => {
    if (isDefault) {
      await conn.execute(
        'UPDATE invoice_templates SET is_default = 0 WHERE business_id = ?',
        [businessId]
      );
    }

    await conn.execute(
      `INSERT INTO invoice_templates (
         id, business_id, name, description, preset_key, supported_doc_types_json,
         page_size, orientation, custom_width_mm, custom_height_mm,
         is_default, active_version_id, is_active, version
       ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, 1)`,
      [
        templateId,
        businessId,
        normalized.name,
        normalized.description || null,
        normalized.presetKey || null,
        JSON.stringify(normalized.supportedDocTypes),
        normalized.pageSize,
        normalized.orientation,
        normalized.customWidthMm,
        normalized.customHeightMm,
        isDefault ? 1 : 0,
        versionId,
      ]
    );

    const schemaWithId = { ...normalized, id: templateId };
    await conn.execute(
      `INSERT INTO template_versions (id, business_id, template_id, version_number, schema_json, created_by)
       VALUES (?, ?, ?, 1, ?, ?)`,
      [versionId, businessId, templateId, JSON.stringify(schemaWithId), userId]
    );

    for (const el of normalized.elements) {
      await conn.execute(
        `INSERT INTO template_elements (id, business_id, template_id, version_id, element_key, element_type, sort_order, is_visible, props_json)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [uuidv4(), businessId, templateId, versionId, el.id, el.type, el.order, el.visible ? 1 : 0, JSON.stringify(el)]
      );
    }

    if (isDefault) {
      await conn.execute(
        `INSERT INTO business_template_settings (business_id, default_template_id, updated_by)
         VALUES (?, ?, ?)
         ON DUPLICATE KEY UPDATE default_template_id = VALUES(default_template_id), updated_by = VALUES(updated_by)`,
        [businessId, templateId, userId]
      );
    }
  });

  await writeAuditLog(null, {
    businessId,
    actorUserId: userId,
    action: 'TEMPLATE_CREATED',
    entityType: 'template',
    entityId: templateId,
    ipAddress,
  });

  return getTemplateById(businessId, templateId);
}

async function updateTemplate(businessId, templateId, userId, input, ipAddress = null) {
  const existing = await getTemplateById(businessId, templateId);
  if (input.baseVersion !== undefined && Number(existing.version) !== Number(input.baseVersion)) {
    throw new ConflictError('Template was updated on another device', { serverSnapshot: existing }, 'VERSION_CONFLICT');
  }

  const mergedInput = { ...existing.config, ...input, id: templateId };
  const normalized = validateAndNormalizeTemplate(mergedInput);
  const nextVersionNumber = Number(existing.activeVersionNumber || 1) + 1;
  const newVersionId = uuidv4();

  await db.withTransaction(async (conn) => {
    await conn.execute(
      `INSERT INTO template_versions (id, business_id, template_id, version_number, schema_json, created_by)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [newVersionId, businessId, templateId, nextVersionNumber, JSON.stringify(normalized), userId]
    );

    for (const el of normalized.elements) {
      await conn.execute(
        `INSERT INTO template_elements (id, business_id, template_id, version_id, element_key, element_type, sort_order, is_visible, props_json)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [uuidv4(), businessId, templateId, newVersionId, el.id, el.type, el.order, el.visible ? 1 : 0, JSON.stringify(el)]
      );
    }

    await conn.execute(
      `UPDATE invoice_templates SET
         name = ?, description = ?, preset_key = ?, supported_doc_types_json = ?,
         page_size = ?, orientation = ?, custom_width_mm = ?, custom_height_mm = ?,
         active_version_id = ?, version = version + 1
       WHERE id = ? AND business_id = ?`,
      [
        normalized.name,
        normalized.description || null,
        normalized.presetKey || null,
        JSON.stringify(normalized.supportedDocTypes),
        normalized.pageSize,
        normalized.orientation,
        normalized.customWidthMm,
        normalized.customHeightMm,
        newVersionId,
        templateId,
        businessId,
      ]
    );
  });

  await writeAuditLog(null, {
    businessId,
    actorUserId: userId,
    action: 'TEMPLATE_UPDATED',
    entityType: 'template',
    entityId: templateId,
    ipAddress,
  });

  return getTemplateById(businessId, templateId);
}

async function duplicateTemplate(businessId, templateId, userId, newName = null, ipAddress = null) {
  const source = await getTemplateById(businessId, templateId);
  const copyName = (newName && String(newName).trim()) || `${source.name} Copy`;
  return createTemplate(
    businessId,
    userId,
    {
      ...source.config,
      id: uuidv4(),
      name: copyName,
      isDefault: false,
    },
    ipAddress
  );
}

async function setDefaultTemplate(businessId, templateId, userId, ipAddress = null) {
  await getTemplateById(businessId, templateId);
  await db.withTransaction(async (conn) => {
    await conn.execute('UPDATE invoice_templates SET is_default = 0 WHERE business_id = ?', [businessId]);
    await conn.execute(
      'UPDATE invoice_templates SET is_default = 1, version = version + 1 WHERE id = ? AND business_id = ?',
      [templateId, businessId]
    );
    await conn.execute(
      `INSERT INTO business_template_settings (business_id, default_template_id, updated_by)
       VALUES (?, ?, ?)
       ON DUPLICATE KEY UPDATE default_template_id = VALUES(default_template_id), updated_by = VALUES(updated_by)`,
      [businessId, templateId, userId]
    );
  });

  await writeAuditLog(null, {
    businessId,
    actorUserId: userId,
    action: 'TEMPLATE_SET_DEFAULT',
    entityType: 'template',
    entityId: templateId,
    ipAddress,
  });

  return getTemplateById(businessId, templateId);
}

async function deleteTemplate(businessId, templateId, userId, ipAddress = null) {
  const existing = await getTemplateById(businessId, templateId);
  if (existing.isDefault) {
    throw new BadRequestError('Set another default template before deleting the current default template.');
  }

  const refRows = await db.query(
    `SELECT COUNT(*) AS cnt FROM invoices i
     INNER JOIN template_versions tv ON tv.id = i.template_version_id
     WHERE i.business_id = ? AND tv.template_id = ? AND i.status != 'DRAFT'`,
    [businessId, templateId]
  );
  const inUseCount = Number(refRows[0]?.cnt || 0);
  if (inUseCount > 0) {
    // Soft-archive so historical invoices keep their referenced template_version rows untouched
    await db.query(
      'UPDATE invoice_templates SET is_active = 0, deleted_at = NOW(3), version = version + 1 WHERE id = ? AND business_id = ?',
      [templateId, businessId]
    );
    return { deleted: true, archivedForHistoricalConsistency: true, id: templateId };
  }

  await db.query(
    'UPDATE invoice_templates SET is_active = 0, deleted_at = NOW(3), version = version + 1 WHERE id = ? AND business_id = ?',
    [templateId, businessId]
  );
  await writeAuditLog(null, {
    businessId,
    actorUserId: userId,
    action: 'TEMPLATE_DELETED',
    entityType: 'template',
    entityId: templateId,
    ipAddress,
  });
  return { deleted: true, archivedForHistoricalConsistency: false, id: templateId };
}

async function listTemplateVersions(businessId, templateId) {
  await getTemplateById(businessId, templateId);
  const rows = await db.query(
    'SELECT id, template_id, version_number, schema_json, created_by, created_at FROM template_versions WHERE business_id = ? AND template_id = ? ORDER BY version_number DESC',
    [businessId, templateId]
  );
  return rows.map((r) => ({
    id: r.id,
    templateId: r.template_id,
    versionNumber: Number(r.version_number),
    schema: parseJsonSafe(r.schema_json, {}),
    createdBy: r.created_by,
    createdAt: r.created_at,
  }));
}

async function createTemplateVersion(businessId, templateId, userId, configInput, ipAddress = null) {
  return updateTemplate(businessId, templateId, userId, configInput, ipAddress);
}

async function uploadTemplateAsset(businessId, userId, assetType, templateId, buffer, ipAddress = null) {
  const normalizedType = String(assetType || 'LOGO').toUpperCase();
  if (!['LOGO', 'SIGNATURE', 'STAMP', 'WATERMARK'].includes(normalizedType)) {
    throw new BadRequestError('Invalid assetType. Expected LOGO, SIGNATURE, STAMP, or WATERMARK');
  }
  const saved = await saveBusinessAsset({
    businessId,
    folder: normalizedType.toLowerCase(),
    buffer,
  });

  const assetId = uuidv4();
  await db.query(
    `INSERT INTO template_assets (id, business_id, template_id, asset_type, storage_key, url, mime_type, size_bytes, created_by)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [assetId, businessId, templateId || null, normalizedType, saved.storageKey, saved.url, saved.mimeType, saved.sizeBytes, userId]
  );

  if (['LOGO', 'SIGNATURE', 'STAMP'].includes(normalizedType)) {
    const col = `${normalizedType.toLowerCase()}_url`;
    await db.query(`UPDATE businesses SET ${col} = ?, version = version + 1 WHERE id = ?`, [saved.url, businessId]);
  }

  await writeAuditLog(null, {
    businessId,
    actorUserId: userId,
    action: `TEMPLATE_ASSET_${normalizedType}_UPLOADED`,
    entityType: 'template',
    entityId: templateId || assetId,
    after: { url: saved.url },
    ipAddress,
  });

  return { id: assetId, assetType: normalizedType, ...saved };
}

function previewTemplate(inputConfig, sampleInvoice = null) {
  const validated = validateAndNormalizeTemplate(inputConfig);
  const sample = sampleInvoice || {
    invoiceNumber: 'INV/26-27/0001',
    tempLocalNumber: 'INV/26-27/0001',
    invoiceType: 'GST_TAX_INVOICE',
    issueDate: new Date().toISOString().slice(0, 10),
    businessSnapshot: { name: 'SmartBill Sample Enterprise', gstin: '27AAPFU0939F1ZV' },
    customerSnapshot: { name: 'Walk-in / Sample Customer', gstin: '27AAACA1234A1Z5' },
    items: [
      { itemName: 'Enterprise Billing Terminal', quantity: 2, unitPricePaise: 500000, taxablePaise: 1000000, lineTotalPaise: 1180000 },
    ],
    taxablePaise: 1000000,
    cgstPaise: 90000,
    sgstPaise: 90000,
    igstPaise: 0,
    grandTotalPaise: 1180000,
  };
  const pdfBuffer = buildSimpleInvoicePdf(sample, validated);
  return {
    config: validated,
    pdfBase64: pdfBuffer.toString('base64'),
    sizeBytes: pdfBuffer.length,
  };
}

module.exports = {
  listTemplates,
  listPresets,
  getTemplateById,
  createTemplate,
  updateTemplate,
  duplicateTemplate,
  setDefaultTemplate,
  deleteTemplate,
  listTemplateVersions,
  createTemplateVersion,
  uploadTemplateAsset,
  previewTemplate,
  validateAndNormalizeTemplate,
};
