const { v4: uuidv4 } = require('uuid');
const db = require('../../config/db');
const customersService = require('../customers/customers.service');
const productsService = require('../products/products.service');
const invoicesService = require('../invoices/invoices.service');
const templatesService = require('../templates/templates.service');
const { ConflictError, ForbiddenError, NotFoundError } = require('../../shared/errors');
const { PERMISSIONS } = require('../../shared/permissions');

const ENTITY_WRITE_PERMISSION = Object.freeze({
  customer: PERMISSIONS.CUSTOMERS_WRITE,
  product: PERMISSIONS.PRODUCTS_WRITE,
  category: PERMISSIONS.PRODUCTS_WRITE,
  unit: PERMISSIONS.PRODUCTS_WRITE,
  business_settings: PERMISSIONS.SETTINGS_WRITE,
  template: PERMISSIONS.TEMPLATES_WRITE,
  invoice: PERMISSIONS.INVOICES_CREATE,
  payment: PERMISSIONS.PAYMENTS_WRITE,
  expense: PERMISSIONS.EXPENSES_WRITE,
  supplier: PERMISSIONS.EXPENSES_WRITE,
});

async function recordSyncLog(
  businessId,
  userId,
  deviceId,
  op,
  status,
  conflictPayload = null,
  errorMessage = null,
  isExisting = false
) {
  const conflictJson = conflictPayload ? JSON.stringify(conflictPayload) : null;
  const truncatedErr = errorMessage ? errorMessage.slice(0, 500) : null;
  if (isExisting) {
    await db.query(
      'UPDATE sync_logs SET status = ?, conflict_payload_json = ?, error_message = ? WHERE business_id = ? AND operation_id = ?',
      [status, conflictJson, truncatedErr, businessId, op.operationId]
    );
    return;
  }
  await db.query(
    `INSERT IGNORE INTO sync_logs
     (id, business_id, device_id, user_id, operation_id, entity_type, entity_id, action, status, conflict_payload_json, error_message)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      uuidv4(),
      businessId,
      deviceId || null,
      userId,
      op.operationId,
      op.entityType,
      op.entityId,
      op.action,
      status,
      conflictJson,
      truncatedErr,
    ]
  );
}

async function applyCategoryOp(businessId, op) {
  const p = op.payload || {};
  if (op.action === 'CREATE') {
    const existing = await db.query(
      'SELECT id FROM product_categories WHERE id = ? AND business_id = ? LIMIT 1',
      [op.entityId, businessId]
    );
    if (existing.length === 0) {
      await db.query(
        'INSERT INTO product_categories (id, business_id, name, description, parent_id) VALUES (?, ?, ?, ?, ?)',
        [op.entityId, businessId, p.name, p.description || null, p.parentId || null]
      );
    }
    const rows = await db.query('SELECT * FROM product_categories WHERE id = ?', [op.entityId]);
    return rows[0];
  }
  if (op.action === 'UPDATE') {
    const rows = await db.query(
      'SELECT * FROM product_categories WHERE id = ? AND business_id = ? LIMIT 1',
      [op.entityId, businessId]
    );
    if (!rows[0]) throw new NotFoundError('Category not found');
    if (op.baseVersion !== undefined && Number(rows[0].version) !== Number(op.baseVersion)) {
      throw new ConflictError('Category was updated on another device', { serverSnapshot: rows[0] }, 'VERSION_CONFLICT');
    }
    await db.query(
      'UPDATE product_categories SET name = COALESCE(?, name), description = ?, version = version + 1 WHERE id = ? AND business_id = ?',
      [p.name ?? null, p.description ?? rows[0].description, op.entityId, businessId]
    );
    const updated = await db.query('SELECT * FROM product_categories WHERE id = ?', [op.entityId]);
    return updated[0];
  }
  if (op.action === 'DELETE') {
    await db.query(
      'UPDATE product_categories SET is_active = 0, deleted_at = NOW(3), version = version + 1 WHERE id = ? AND business_id = ?',
      [op.entityId, businessId]
    );
    return { deactivated: true, id: op.entityId };
  }
  return null;
}

async function applyUnitOp(businessId, op) {
  const p = op.payload || {};
  if (op.action === 'CREATE') {
    const existing = await db.query('SELECT id FROM units WHERE id = ? LIMIT 1', [op.entityId]);
    if (existing.length === 0) {
      await db.query(
        'INSERT INTO units (id, business_id, code, name, is_system) VALUES (?, ?, ?, ?, 0)',
        [op.entityId, businessId, String(p.code).toUpperCase(), p.name]
      );
    }
    const rows = await db.query('SELECT * FROM units WHERE id = ?', [op.entityId]);
    return rows[0];
  }
  if (op.action === 'DELETE') {
    await db.query(
      'UPDATE units SET is_active = 0, deleted_at = NOW(3), version = version + 1 WHERE id = ? AND business_id = ? AND is_system = 0',
      [op.entityId, businessId]
    );
    return { deactivated: true, id: op.entityId };
  }
  return null;
}

async function applyBusinessSettingsOp(businessId, op) {
  const p = op.payload || {};
  const existing = await db.query(
    'SELECT * FROM business_settings WHERE business_id = ? LIMIT 1',
    [businessId]
  );
  if (!existing[0]) throw new NotFoundError('Business settings not found');
  await db.query(
    `UPDATE business_settings SET
       invoice_prefix = COALESCE(?, invoice_prefix),
       default_terms = COALESCE(?, default_terms),
       default_notes = COALESCE(?, default_notes),
       bank_name = COALESCE(?, bank_name),
       bank_account_number = COALESCE(?, bank_account_number),
       bank_ifsc = COALESCE(?, bank_ifsc),
       upi_id = COALESCE(?, upi_id)
     WHERE business_id = ?`,
    [
      p.invoicePrefix ?? null,
      p.defaultTerms ?? null,
      p.defaultNotes ?? null,
      p.bankName ?? null,
      p.bankAccountNumber ?? null,
      p.bankIfsc ?? null,
      p.upiId ?? null,
      businessId,
    ]
  );
  const updated = await db.query('SELECT * FROM business_settings WHERE business_id = ? LIMIT 1', [businessId]);
  return updated[0];
}

async function pushOperations(
  businessId,
  userId,
  { deviceId = null, operations = [] },
  ipAddress = null,
  permissions = null
) {
  const results = [];

  for (const op of operations) {
    const existingLog = await db.query(
      'SELECT status FROM sync_logs WHERE business_id = ? AND operation_id = ? LIMIT 1',
      [businessId, op.operationId]
    );
    if (existingLog.length > 0 && existingLog[0].status === 'APPLIED') {
      results.push({ operationId: op.operationId, status: 'DUPLICATE_IGNORED' });
      continue;
    }

    try {
      const requiredPerm = ENTITY_WRITE_PERMISSION[op.entityType];
      if (Array.isArray(permissions) && requiredPerm && !permissions.includes(requiredPerm)) {
        throw new ForbiddenError(`Missing permission "${requiredPerm}" for ${op.entityType} sync`);
      }

      let entity = null;
      if (op.entityType === 'customer') {
        if (op.action === 'CREATE') {
          entity = await customersService.createCustomer(
            businessId,
            userId,
            { ...op.payload, id: op.entityId, allowDuplicate: true },
            ipAddress
          );
        } else if (op.action === 'UPDATE') {
          entity = await customersService.updateCustomer(
            businessId,
            op.entityId,
            userId,
            { ...op.payload, baseVersion: op.baseVersion },
            ipAddress
          );
        } else if (op.action === 'DELETE') {
          entity = await customersService.deactivateCustomer(businessId, op.entityId, userId, ipAddress);
        }
      } else if (op.entityType === 'product') {
        if (op.action === 'CREATE') {
          entity = await productsService.createProduct(
            businessId,
            userId,
            { ...op.payload, id: op.entityId },
            ipAddress
          );
        } else if (op.action === 'UPDATE') {
          entity = await productsService.updateProduct(
            businessId,
            op.entityId,
            userId,
            { ...op.payload, baseVersion: op.baseVersion },
            ipAddress
          );
        } else if (op.action === 'DELETE') {
          entity = await productsService.deactivateProduct(businessId, op.entityId, userId, ipAddress);
        }
      } else if (op.entityType === 'category') {
        entity = await applyCategoryOp(businessId, op);
      } else if (op.entityType === 'unit') {
        entity = await applyUnitOp(businessId, op);
      } else if (op.entityType === 'business_settings') {
        entity = await applyBusinessSettingsOp(businessId, op);
      } else if (op.entityType === 'invoice') {
        if (op.action === 'CREATE' || op.action === 'UPDATE') {
          entity = await invoicesService.upsertDraftInvoice(
            businessId,
            userId,
            {
              ...op.payload,
              id: op.entityId,
              deviceId: deviceId || op.payload?.deviceId || null,
              baseVersion: op.baseVersion,
            },
            ipAddress
          );
        } else if (op.action === 'DELETE') {
          entity = await invoicesService.deleteDraftInvoice(businessId, op.entityId, userId, ipAddress);
        }
      } else if (op.entityType === 'template') {
        if (op.action === 'CREATE') {
          entity = await templatesService.createTemplate(
            businessId,
            userId,
            { ...(op.payload || {}), id: op.entityId },
            ipAddress
          );
        } else if (op.action === 'UPDATE') {
          entity = await templatesService.updateTemplate(
            businessId,
            op.entityId,
            userId,
            { ...(op.payload || {}), baseVersion: op.baseVersion },
            ipAddress
          );
        } else if (op.action === 'DELETE') {
          entity = await templatesService.deleteTemplate(businessId, op.entityId, userId, ipAddress);
        }
      } else if (op.entityType === 'payment') {
        if (op.action === 'CREATE') {
          entity = await invoicesService.recordPayment(
            businessId,
            userId,
            {
              ...op.payload,
              id: op.entityId,
              idempotencyKey: op.payload?.idempotencyKey || op.operationId,
              paymentSource: op.payload?.paymentSource || 'LOCAL_RECORDED',
            },
            ipAddress
          );
        }
      } else if (op.entityType === 'expense') {
        const p = op.payload || {};
        if (op.action === 'CREATE' || op.action === 'UPDATE') {
          await db.query(
            `INSERT INTO expenses (id, business_id, category_id, vendor_id, recorded_by, title, amount_paise, payment_mode, expense_date, notes)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
             ON DUPLICATE KEY UPDATE
               title = VALUES(title), amount_paise = VALUES(amount_paise),
               payment_mode = VALUES(payment_mode), expense_date = VALUES(expense_date),
               notes = VALUES(notes), version = version + 1`,
            [
              op.entityId,
              businessId,
              p.categoryId || null,
              p.vendorId || null,
              userId,
              p.title || 'Expense',
              Number(p.amountPaise || 0),
              p.paymentMode || 'CASH',
              p.expenseDate || new Date().toISOString().slice(0, 10),
              p.notes || null,
            ]
          );
          const rows = await db.query('SELECT * FROM expenses WHERE id = ? LIMIT 1', [op.entityId]);
          entity = rows[0] || { id: op.entityId };
        } else if (op.action === 'DELETE') {
          await db.query(
            'UPDATE expenses SET deleted_at = NOW(3), version = version + 1 WHERE id = ? AND business_id = ?',
            [op.entityId, businessId]
          );
          entity = { deactivated: true, id: op.entityId };
        }
      } else if (op.entityType === 'supplier') {
        const p = op.payload || {};
        if (op.action === 'CREATE' || op.action === 'UPDATE') {
          await db.query(
            `INSERT INTO suppliers (id, business_id, name, company_name, phone, email, gstin, city, state_name, credit_days, notes)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
             ON DUPLICATE KEY UPDATE
               name = VALUES(name), company_name = VALUES(company_name), phone = VALUES(phone),
               email = VALUES(email), gstin = VALUES(gstin), city = VALUES(city), version = version + 1`,
            [
              op.entityId,
              businessId,
              p.name || 'Supplier',
              p.companyName || null,
              p.phone || null,
              p.email || null,
              p.gstin || null,
              p.city || null,
              p.stateName || null,
              Number(p.creditDays || 30),
              p.notes || null,
            ]
          );
          const rows = await db.query('SELECT * FROM suppliers WHERE id = ? LIMIT 1', [op.entityId]);
          entity = rows[0] || { id: op.entityId };
        } else if (op.action === 'DELETE') {
          await db.query(
            'UPDATE suppliers SET is_active = 0, deleted_at = NOW(3), version = version + 1 WHERE id = ? AND business_id = ?',
            [op.entityId, businessId]
          );
          entity = { deactivated: true, id: op.entityId };
        }
      }

      await recordSyncLog(businessId, userId, deviceId, op, 'APPLIED', null, null, existingLog.length > 0);
      results.push({ operationId: op.operationId, status: 'APPLIED', entity });
    } catch (err) {
      if (err instanceof ConflictError && (err.code === 'VERSION_CONFLICT' || err.code === 'INVOICE_IMMUTABLE')) {
        const conflictPayload = {
          clientPayload: op.payload,
          serverSnapshot: err.details?.serverSnapshot || null,
          baseVersion: op.baseVersion,
        };
        await recordSyncLog(
          businessId,
          userId,
          deviceId,
          op,
          'CONFLICT',
          conflictPayload,
          err.message,
          existingLog.length > 0
        );
        results.push({
          operationId: op.operationId,
          status: 'CONFLICT',
          message: err.message,
          conflict: conflictPayload,
        });
      } else {
        await recordSyncLog(
          businessId,
          userId,
          deviceId,
          op,
          'FAILED',
          null,
          err.message,
          existingLog.length > 0
        );
        results.push({
          operationId: op.operationId,
          status: 'FAILED',
          code: err.code || 'SYNC_OP_FAILED',
          message: err.message,
        });
      }
    }
  }

  return {
    serverTime: new Date().toISOString(),
    results,
  };
}

async function pullChanges(businessId, since = null, limit = 500) {
  const sinceDate = since ? new Date(since) : new Date(0);
  const validSince = Number.isNaN(sinceDate.getTime()) ? new Date(0) : sinceDate;
  const maxRows = Math.min(Math.max(Number(limit) || 500, 1), 1000);

  const [
    customers,
    addresses,
    products,
    barcodes,
    categories,
    units,
    taxRates,
    businessSettings,
    invoices,
    invoicePayments,
    invoiceTemplates,
    templateVersions,
    expenses,
    suppliers,
  ] = await Promise.all([
    db.query(
      'SELECT * FROM customers WHERE business_id = ? AND updated_at > ? ORDER BY updated_at ASC LIMIT ?',
      [businessId, validSince, maxRows]
    ),
    db.query(
      'SELECT * FROM customer_addresses WHERE business_id = ? AND updated_at > ? LIMIT ?',
      [businessId, validSince, maxRows]
    ),
    db.query(
      'SELECT * FROM products WHERE business_id = ? AND updated_at > ? ORDER BY updated_at ASC LIMIT ?',
      [businessId, validSince, maxRows]
    ),
    db.query(
      'SELECT * FROM product_barcodes WHERE business_id = ? AND updated_at > ? LIMIT ?',
      [businessId, validSince, maxRows]
    ),
    db.query(
      'SELECT * FROM product_categories WHERE business_id = ? AND updated_at > ? LIMIT ?',
      [businessId, validSince, maxRows]
    ),
    db.query(
      'SELECT * FROM units WHERE (business_id IS NULL OR business_id = ?) AND updated_at > ? LIMIT ?',
      [businessId, validSince, maxRows]
    ),
    db.query(
      'SELECT * FROM tax_rates WHERE (business_id IS NULL OR business_id = ?) AND is_active = 1',
      [businessId]
    ),
    db.query(
      'SELECT * FROM business_settings WHERE business_id = ? AND updated_at > ? LIMIT 1',
      [businessId, validSince]
    ),
    db.query(
      'SELECT * FROM invoices WHERE business_id = ? AND updated_at > ? ORDER BY updated_at ASC LIMIT ?',
      [businessId, validSince, maxRows]
    ),
    db.query(
      'SELECT * FROM invoice_payments WHERE business_id = ? AND updated_at > ? ORDER BY updated_at ASC LIMIT ?',
      [businessId, validSince, maxRows]
    ),
    db.query(
      'SELECT * FROM invoice_templates WHERE business_id = ? AND updated_at > ? ORDER BY updated_at ASC LIMIT ?',
      [businessId, validSince, maxRows]
    ),
    db.query(
      'SELECT * FROM template_versions WHERE business_id = ? AND created_at > ? ORDER BY created_at ASC LIMIT ?',
      [businessId, validSince, maxRows]
    ),
    db.query(
      'SELECT * FROM expenses WHERE business_id = ? AND updated_at > ? ORDER BY updated_at ASC LIMIT ?',
      [businessId, validSince, maxRows]
    ),
    db.query(
      'SELECT id, business_id, name, company_name, phone, email, gstin, city, state_name, current_balance_paise, is_active, version, updated_at, deleted_at FROM suppliers WHERE business_id = ? AND updated_at > ? ORDER BY updated_at ASC LIMIT ?',
      [businessId, validSince, maxRows]
    ),
  ]);

  let invoiceItems = [];
  if (invoices.length > 0) {
    const invIds = invoices.map((i) => i.id);
    const placeholders = invIds.map(() => '?').join(',');
    invoiceItems = await db.query(
      `SELECT * FROM invoice_items WHERE business_id = ? AND invoice_id IN (${placeholders}) ORDER BY line_order ASC`,
      [businessId, ...invIds]
    );
  }

  const serverTime = new Date().toISOString();
  return {
    serverTime,
    cursor: serverTime,
    hasMore:
      customers.length >= maxRows ||
      products.length >= maxRows ||
      invoices.length >= maxRows,
    customers,
    customerAddresses: addresses,
    products,
    productBarcodes: barcodes,
    categories,
    units,
    taxRates,
    businessSettings,
    invoices,
    invoiceItems,
    invoicePayments,
    invoiceTemplates,
    templateVersions,
    expenses,
    suppliers,
  };
}

async function getConflicts(businessId) {
  const rows = await db.query(
    "SELECT * FROM sync_logs WHERE business_id = ? AND status = 'CONFLICT' ORDER BY created_at DESC LIMIT 100",
    [businessId]
  );
  return rows.map((r) => ({
    id: r.id,
    operationId: r.operation_id,
    entityType: r.entity_type,
    entityId: r.entity_id,
    action: r.action,
    errorMessage: r.error_message,
    conflictPayload:
      typeof r.conflict_payload_json === 'string'
        ? JSON.parse(r.conflict_payload_json)
        : r.conflict_payload_json,
    createdAt: r.created_at,
  }));
}

async function getSyncStatus(businessId) {
  const [summaryRows, conflicts] = await Promise.all([
    db.query(
      `SELECT
         MAX(CASE WHEN status = 'APPLIED' THEN created_at ELSE NULL END) AS last_sync_at,
         SUM(CASE WHEN status = 'APPLIED' THEN 1 ELSE 0 END) AS applied_count,
         SUM(CASE WHEN status = 'FAILED' THEN 1 ELSE 0 END) AS failed_count,
         SUM(CASE WHEN status = 'CONFLICT' THEN 1 ELSE 0 END) AS conflict_count
       FROM sync_logs
       WHERE business_id = ?`,
      [businessId]
    ),
    getConflicts(businessId),
  ]);
  const s = summaryRows[0] || {};
  return {
    lastSyncAt: s.last_sync_at || null,
    appliedCount: Number(s.applied_count || 0),
    failedCount: Number(s.failed_count || 0),
    conflictCount: Number(s.conflict_count || 0),
    pendingConflicts: conflicts,
  };
}

async function retryFailedOperations(businessId, operationIds = []) {
  if (Array.isArray(operationIds) && operationIds.length > 0) {
    const placeholders = operationIds.map(() => '?').join(',');
    const res = await db.query(
      `DELETE FROM sync_logs WHERE business_id = ? AND status = 'FAILED' AND operation_id IN (${placeholders})`,
      [businessId, ...operationIds]
    );
    return { clearedForRetry: res.affectedRows || 0 };
  }
  const failedRows = await db.query(
    "SELECT operation_id, entity_type, entity_id, action, error_message, created_at FROM sync_logs WHERE business_id = ? AND status = 'FAILED' ORDER BY created_at DESC LIMIT 100",
    [businessId]
  );
  return {
    retryableCount: failedRows.length,
    failedOperations: failedRows,
  };
}

async function resolveConflict(businessId, userId, conflictId, resolution, ipAddress = null) {
  const rows = await db.query(
    "SELECT * FROM sync_logs WHERE (id = ? OR operation_id = ?) AND business_id = ? AND status = 'CONFLICT' LIMIT 1",
    [conflictId, conflictId, businessId]
  );
  const log = rows[0];
  if (!log) throw new NotFoundError('Conflict not found');

  const payload = typeof log.conflict_payload_json === 'string'
    ? JSON.parse(log.conflict_payload_json)
    : log.conflict_payload_json;

  let resolvedEntity = null;
  if (resolution === 'KEEP_LOCAL' && payload?.clientPayload) {
    if (log.entity_type === 'customer') {
      resolvedEntity = await customersService.updateCustomer(
        businessId,
        log.entity_id,
        userId,
        payload.clientPayload,
        ipAddress
      );
    } else if (log.entity_type === 'product') {
      resolvedEntity = await productsService.updateProduct(
        businessId,
        log.entity_id,
        userId,
        payload.clientPayload,
        ipAddress
      );
    } else if (log.entity_type === 'invoice') {
      resolvedEntity = await invoicesService.upsertDraftInvoice(
        businessId,
        userId,
        { ...payload.clientPayload, id: log.entity_id },
        ipAddress
      );
    }
  }

  await db.query(
    "UPDATE sync_logs SET status = 'APPLIED', error_message = ? WHERE id = ? AND business_id = ?",
    [`RESOLVED:${resolution}`, log.id, businessId]
  );

  return { resolved: true, resolution, entity: resolvedEntity };
}

async function recordHeartbeat(businessId, userId, deviceUuid = null) {
  if (deviceUuid) {
    await db.query(
      'UPDATE business_devices SET last_sync_at = NOW(3) WHERE business_id = ? AND device_id = ?',
      [businessId, deviceUuid]
    );
  }
  const [status] = await db.query(
    "SELECT MAX(created_at) AS last_sync_at FROM sync_logs WHERE business_id = ? AND status = 'APPLIED'",
    [businessId]
  );
  return {
    reachable: true,
    businessId,
    userId,
    serverTime: new Date().toISOString(),
    lastSyncAt: status?.last_sync_at || null,
  };
}

module.exports = {
  pushOperations,
  pullChanges,
  getConflicts,
  getSyncStatus,
  retryFailedOperations,
  resolveConflict,
  recordHeartbeat,
};
