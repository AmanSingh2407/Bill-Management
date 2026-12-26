const { v4: uuidv4 } = require('uuid');
const db = require('../../config/db');
const customersService = require('../customers/customers.service');
const productsService = require('../products/products.service');
const { ConflictError, NotFoundError } = require('../../shared/errors');

async function recordSyncLog(businessId, userId, deviceId, op, status, conflictPayload = null, errorMessage = null) {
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
      conflictPayload ? JSON.stringify(conflictPayload) : null,
      errorMessage ? errorMessage.slice(0, 500) : null,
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

async function pushOperations(businessId, userId, { deviceId = null, operations = [] }, ipAddress = null) {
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
      }

      await recordSyncLog(businessId, userId, deviceId, op, 'APPLIED');
      results.push({ operationId: op.operationId, status: 'APPLIED', entity });
    } catch (err) {
      if (err instanceof ConflictError && err.code === 'VERSION_CONFLICT') {
        const conflictPayload = {
          clientPayload: op.payload,
          serverSnapshot: err.details?.serverSnapshot || null,
          baseVersion: op.baseVersion,
        };
        await recordSyncLog(businessId, userId, deviceId, op, 'CONFLICT', conflictPayload, err.message);
        results.push({
          operationId: op.operationId,
          status: 'CONFLICT',
          message: err.message,
          conflict: conflictPayload,
        });
      } else {
        await recordSyncLog(businessId, userId, deviceId, op, 'FAILED', null, err.message);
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

async function pullChanges(businessId, since = null) {
  const sinceDate = since ? new Date(since) : new Date(0);
  const validSince = Number.isNaN(sinceDate.getTime()) ? new Date(0) : sinceDate;

  const [customers, addresses, products, barcodes, categories, units, taxRates] = await Promise.all([
    db.query(
      'SELECT * FROM customers WHERE business_id = ? AND updated_at > ? ORDER BY updated_at ASC',
      [businessId, validSince]
    ),
    db.query(
      'SELECT * FROM customer_addresses WHERE business_id = ? AND updated_at > ?',
      [businessId, validSince]
    ),
    db.query(
      'SELECT * FROM products WHERE business_id = ? AND updated_at > ? ORDER BY updated_at ASC',
      [businessId, validSince]
    ),
    db.query(
      'SELECT * FROM product_barcodes WHERE business_id = ? AND updated_at > ?',
      [businessId, validSince]
    ),
    db.query(
      'SELECT * FROM product_categories WHERE business_id = ? AND updated_at > ?',
      [businessId, validSince]
    ),
    db.query(
      'SELECT * FROM units WHERE (business_id IS NULL OR business_id = ?) AND updated_at > ?',
      [businessId, validSince]
    ),
    db.query(
      'SELECT * FROM tax_rates WHERE (business_id IS NULL OR business_id = ?) AND is_active = 1',
      [businessId]
    ),
  ]);

  return {
    serverTime: new Date().toISOString(),
    customers,
    customerAddresses: addresses,
    products,
    productBarcodes: barcodes,
    categories,
    units,
    taxRates,
  };
}

async function getSyncStatus(businessId) {
  const [latest] = await db.query(
    "SELECT MAX(created_at) AS last_sync_at FROM sync_logs WHERE business_id = ? AND status = 'APPLIED'",
    [businessId]
  );
  const conflicts = await db.query(
    "SELECT * FROM sync_logs WHERE business_id = ? AND status = 'CONFLICT' ORDER BY created_at DESC LIMIT 50",
    [businessId]
  );
  return {
    lastSyncAt: latest?.last_sync_at || null,
    pendingConflicts: conflicts,
  };
}

async function resolveConflict(businessId, userId, conflictId, resolution, ipAddress = null) {
  const rows = await db.query(
    "SELECT * FROM sync_logs WHERE id = ? AND business_id = ? AND status = 'CONFLICT' LIMIT 1",
    [conflictId, businessId]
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
    }
  }

  await db.query(
    "UPDATE sync_logs SET status = 'APPLIED', error_message = ? WHERE id = ? AND business_id = ?",
    [`RESOLVED:${resolution}`, conflictId, businessId]
  );

  return { resolved: true, resolution, entity: resolvedEntity };
}

module.exports = {
  pushOperations,
  pullChanges,
  getSyncStatus,
  resolveConflict,
};
