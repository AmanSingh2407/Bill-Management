const { v4: uuidv4 } = require('uuid');
const db = require('../../config/db');
const { BadRequestError, ConflictError, NotFoundError } = require('../../shared/errors');
const { validateGstin } = require('../../shared/gstin');
const { writeAuditLog } = require('../../shared/audit');
const { toCsv, parseCsv } = require('../../shared/csv');

function mapAddress(row) {
  if (!row) return null;
  return {
    id: row.id,
    addressType: row.address_type,
    label: row.label,
    line1: row.line1,
    line2: row.line2,
    city: row.city,
    stateName: row.state_name,
    stateCode: row.state_code,
    pincode: row.pincode,
    country: row.country,
    isDefault: Boolean(row.is_default),
  };
}

function mapCustomer(row, addresses = []) {
  const billing = addresses.find((a) => a.addressType === 'BILLING') || null;
  const shipping = addresses.find((a) => a.addressType === 'SHIPPING') || null;
  return {
    id: row.id,
    businessId: row.business_id,
    name: row.name,
    customerType: row.customer_type || 'INDIVIDUAL',
    companyName: row.company_name,
    phone: row.phone,
    email: row.email,
    gstin: row.gstin,
    pan: row.pan,
    openingBalancePaise: Number(row.opening_balance_paise || 0),
    currentBalancePaise: Number(row.current_balance_paise || 0),
    creditLimitPaise: row.credit_limit_paise !== null && row.credit_limit_paise !== undefined
      ? Number(row.credit_limit_paise)
      : null,
    notes: row.notes,
    city: row.city ?? billing?.city ?? null,
    stateName: row.state_name ?? billing?.stateName ?? null,
    stateCode: row.state_code ?? billing?.stateCode ?? null,
    billingAddress: billing,
    shippingAddress: shipping,
    isActive: Boolean(row.is_active),
    version: Number(row.version || 1),
    createdAt: row.created_at,
    updatedAt: row.updated_at,
    deletedAt: row.deleted_at,
  };
}

async function upsertAddress(conn, { businessId, customerId, addressType, address }) {
  if (!address) return;
  const [existing] = await conn.execute(
    'SELECT id FROM customer_addresses WHERE business_id = ? AND customer_id = ? AND address_type = ? LIMIT 1',
    [businessId, customerId, addressType]
  );

  if (existing.length > 0) {
    await conn.execute(
      `UPDATE customer_addresses
       SET line1 = ?, line2 = ?, city = ?, state_name = ?, state_code = ?, pincode = ?, country = ?
       WHERE id = ? AND business_id = ?`,
      [
        address.line1,
        address.line2 || null,
        address.city || null,
        address.stateName || null,
        address.stateCode || null,
        address.pincode || null,
        address.country || 'India',
        existing[0].id,
        businessId,
      ]
    );
  } else {
    await conn.execute(
      `INSERT INTO customer_addresses
       (id, business_id, customer_id, address_type, line1, line2, city, state_name, state_code, pincode, country, is_default)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)`,
      [
        uuidv4(),
        businessId,
        customerId,
        addressType,
        address.line1,
        address.line2 || null,
        address.city || null,
        address.stateName || null,
        address.stateCode || null,
        address.pincode || null,
        address.country || 'India',
      ]
    );
  }
}

async function listCustomers(businessId, query = {}) {
  const page = Math.max(1, Number(query.page || 1));
  const limit = Math.min(100, Math.max(1, Number(query.limit || 25)));
  const offset = (page - 1) * limit;

  const where = ['c.business_id = ?'];
  const params = [businessId];

  if (query.isActive !== undefined && query.isActive !== 'all') {
    where.push('c.is_active = ?');
    params.push(query.isActive === 'false' || query.isActive === false ? 0 : 1);
  } else if (query.isActive === undefined) {
    where.push('c.is_active = 1');
  }

  if (query.customerType && ['INDIVIDUAL', 'BUSINESS'].includes(query.customerType)) {
    where.push('c.customer_type = ?');
    params.push(query.customerType);
  }

  if (query.hasBalance === 'true') {
    where.push('c.current_balance_paise > 0');
  }

  if (query.search && query.search.trim()) {
    const term = `%${query.search.trim()}%`;
    where.push('(c.name LIKE ? OR c.company_name LIKE ? OR c.phone LIKE ? OR c.email LIKE ? OR c.gstin LIKE ?)');
    params.push(term, term, term, term, term);
  }

  let orderBy = 'c.name ASC';
  if (query.sortBy === 'balance_desc') orderBy = 'c.current_balance_paise DESC, c.name ASC';
  else if (query.sortBy === 'recent') orderBy = 'c.updated_at DESC';
  else if (query.sortBy === 'name_desc') orderBy = 'c.name DESC';

  const whereSql = where.join(' AND ');
  const countRows = await db.query(
    `SELECT COUNT(*) AS total FROM customers c WHERE ${whereSql}`,
    params
  );
  const total = Number(countRows[0]?.total || 0);

  const rows = await db.query(
    `SELECT c.*, addr.city, addr.state_name, addr.state_code
     FROM customers c
     LEFT JOIN customer_addresses addr
       ON addr.customer_id = c.id AND addr.business_id = c.business_id AND addr.address_type = 'BILLING'
     WHERE ${whereSql}
     ORDER BY ${orderBy}
     LIMIT ? OFFSET ?`,
    [...params, limit, offset]
  );

  return {
    items: rows.map((r) => mapCustomer(r)),
    pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
  };
}

async function getCustomerDetail(businessId, customerId) {
  const rows = await db.query(
    'SELECT * FROM customers WHERE id = ? AND business_id = ? LIMIT 1',
    [customerId, businessId]
  );
  const customer = rows[0];
  if (!customer) {
    throw new NotFoundError('Customer not found');
  }

  const addrRows = await db.query(
    'SELECT * FROM customer_addresses WHERE customer_id = ? AND business_id = ?',
    [customerId, businessId]
  );
  const addresses = addrRows.map(mapAddress);

  const statsRows = await db.query(
    `SELECT COUNT(*) AS total_invoices,
            COALESCE(SUM(grand_total_paise), 0) AS total_billed_paise,
            COALESCE(SUM(paid_paise), 0) AS total_paid_paise,
            COALESCE(SUM(balance_paise), 0) AS outstanding_paise
     FROM invoices
     WHERE business_id = ? AND customer_id = ? AND status != 'CANCELLED'`,
    [businessId, customerId]
  );
  const stats = statsRows[0] || {};

  return {
    ...mapCustomer(customer, addresses),
    summary: {
      totalInvoices: Number(stats.total_invoices || 0),
      totalBilledPaise: Number(stats.total_billed_paise || 0),
      totalPaidPaise: Number(stats.total_paid_paise || 0),
      outstandingPaise: Number(stats.outstanding_paise || customer.current_balance_paise || 0),
    },
  };
}

async function createCustomer(businessId, actorUserId, input, ipAddress = null) {
  let normalizedGstin = null;
  let derivedPan = input.pan || null;

  if (input.gstin && input.gstin.trim()) {
    const check = validateGstin(input.gstin);
    if (!check.valid) {
      throw new BadRequestError(check.reason, null, 'INVALID_GSTIN');
    }
    normalizedGstin = check.normalized;
    derivedPan = derivedPan || check.pan;
  }

  const customerId = input.id || uuidv4();
  const normalizedEmail = input.email ? input.email.toLowerCase() : null;

  await db.withTransaction(async (conn) => {
    if (!input.allowDuplicate) {
      if (normalizedGstin) {
        const [dupGst] = await conn.execute(
          'SELECT id, name FROM customers WHERE business_id = ? AND gstin = ? AND is_active = 1 LIMIT 1',
          [businessId, normalizedGstin]
        );
        if (dupGst.length > 0) {
          throw new ConflictError(
            `Customer "${dupGst[0].name}" already uses GSTIN ${normalizedGstin}`,
            { existingCustomerId: dupGst[0].id },
            'DUPLICATE_CUSTOMER'
          );
        }
      }
      if (input.phone) {
        const [dupPhone] = await conn.execute(
          'SELECT id, name FROM customers WHERE business_id = ? AND phone = ? AND LOWER(name) = LOWER(?) AND is_active = 1 LIMIT 1',
          [businessId, input.phone, input.name]
        );
        if (dupPhone.length > 0) {
          throw new ConflictError(
            `Customer "${dupPhone[0].name}" with mobile ${input.phone} already exists`,
            { existingCustomerId: dupPhone[0].id },
            'DUPLICATE_CUSTOMER'
          );
        }
      }
    }

    const opening = Number(input.openingBalancePaise || 0);
    await conn.execute(
      `INSERT INTO customers (
         id, business_id, name, customer_type, company_name, phone, email, gstin, pan,
         opening_balance_paise, current_balance_paise, credit_limit_paise, notes
       ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        customerId,
        businessId,
        input.name,
        input.customerType || 'INDIVIDUAL',
        input.companyName || null,
        input.phone || null,
        normalizedEmail,
        normalizedGstin,
        derivedPan,
        opening,
        opening,
        input.creditLimitPaise ?? null,
        input.notes || null,
      ]
    );

    if (opening !== 0) {
      await conn.execute(
        `INSERT INTO customer_ledger (
           id, business_id, customer_id, entry_type, description, debit_paise, credit_paise, running_balance_paise
         ) VALUES (?, ?, ?, 'OPENING', 'Opening balance', ?, ?, ?)`,
        [uuidv4(), businessId, customerId, opening > 0 ? opening : 0, opening < 0 ? Math.abs(opening) : 0, opening]
      );
    }

    await upsertAddress(conn, {
      businessId,
      customerId,
      addressType: 'BILLING',
      address: input.billingAddress,
    });
    await upsertAddress(conn, {
      businessId,
      customerId,
      addressType: 'SHIPPING',
      address: input.shippingAddress,
    });

    await writeAuditLog(conn, {
      businessId,
      actorUserId,
      action: 'CUSTOMER_CREATED',
      entityType: 'customer',
      entityId: customerId,
      after: { name: input.name, gstin: normalizedGstin },
      ipAddress,
    });
  });

  return getCustomerDetail(businessId, customerId);
}

async function updateCustomer(businessId, customerId, actorUserId, input, ipAddress = null) {
  await db.withTransaction(async (conn) => {
    const [rows] = await conn.execute(
      'SELECT * FROM customers WHERE id = ? AND business_id = ? LIMIT 1',
      [customerId, businessId]
    );
    const current = rows[0];
    if (!current) {
      throw new NotFoundError('Customer not found');
    }

    if (input.baseVersion !== undefined && Number(current.version) !== Number(input.baseVersion)) {
      throw new ConflictError(
        'Customer was updated on another device',
        { serverSnapshot: mapCustomer(current) },
        'VERSION_CONFLICT'
      );
    }

    const fields = [];
    const params = [];

    if (input.gstin !== undefined) {
      if (input.gstin && input.gstin.trim()) {
        const check = validateGstin(input.gstin);
        if (!check.valid) throw new BadRequestError(check.reason, null, 'INVALID_GSTIN');
        fields.push('gstin = ?');
        params.push(check.normalized);
        if (input.pan === undefined) {
          fields.push('pan = ?');
          params.push(check.pan);
        }
      } else {
        fields.push('gstin = NULL');
      }
    }

    const map = {
      name: 'name',
      customerType: 'customer_type',
      companyName: 'company_name',
      phone: 'phone',
      pan: 'pan',
      creditLimitPaise: 'credit_limit_paise',
      notes: 'notes',
    };
    for (const [k, col] of Object.entries(map)) {
      if (input[k] !== undefined) {
        fields.push(`${col} = ?`);
        params.push(input[k]);
      }
    }
    if (input.email !== undefined) {
      fields.push('email = ?');
      params.push(input.email ? input.email.toLowerCase() : null);
    }

    fields.push('version = version + 1');
    params.push(customerId, businessId);
    await conn.execute(
      `UPDATE customers SET ${fields.join(', ')} WHERE id = ? AND business_id = ?`,
      params
    );

    if (input.billingAddress !== undefined) {
      await upsertAddress(conn, {
        businessId,
        customerId,
        addressType: 'BILLING',
        address: input.billingAddress,
      });
    }
    if (input.shippingAddress !== undefined) {
      await upsertAddress(conn, {
        businessId,
        customerId,
        addressType: 'SHIPPING',
        address: input.shippingAddress,
      });
    }

    await writeAuditLog(conn, {
      businessId,
      actorUserId,
      action: 'CUSTOMER_UPDATED',
      entityType: 'customer',
      entityId: customerId,
      before: { name: current.name, version: current.version },
      after: input,
      ipAddress,
    });
  });

  return getCustomerDetail(businessId, customerId);
}

async function deactivateCustomer(businessId, customerId, actorUserId, ipAddress = null) {
  const rows = await db.query(
    'SELECT id, name, is_active FROM customers WHERE id = ? AND business_id = ? LIMIT 1',
    [customerId, businessId]
  );
  if (!rows[0]) {
    throw new NotFoundError('Customer not found');
  }

  // Always soft-deactivate rather than physical delete when invoices exist (or by default for audit safety).
  await db.query(
    'UPDATE customers SET is_active = 0, deleted_at = NOW(3), version = version + 1 WHERE id = ? AND business_id = ?',
    [customerId, businessId]
  );

  await writeAuditLog(null, {
    businessId,
    actorUserId,
    action: 'CUSTOMER_DEACTIVATED',
    entityType: 'customer',
    entityId: customerId,
    ipAddress,
  });

  return { deactivated: true, id: customerId };
}

async function restoreCustomer(businessId, customerId, actorUserId, ipAddress = null) {
  const rows = await db.query(
    'SELECT id FROM customers WHERE id = ? AND business_id = ? LIMIT 1',
    [customerId, businessId]
  );
  if (!rows[0]) {
    throw new NotFoundError('Customer not found');
  }

  await db.query(
    'UPDATE customers SET is_active = 1, deleted_at = NULL, version = version + 1 WHERE id = ? AND business_id = ?',
    [customerId, businessId]
  );

  await writeAuditLog(null, {
    businessId,
    actorUserId,
    action: 'CUSTOMER_RESTORED',
    entityType: 'customer',
    entityId: customerId,
    ipAddress,
  });

  return getCustomerDetail(businessId, customerId);
}

async function getCustomerLedger(businessId, customerId) {
  const exists = await db.query(
    'SELECT id FROM customers WHERE id = ? AND business_id = ? LIMIT 1',
    [customerId, businessId]
  );
  if (!exists[0]) throw new NotFoundError('Customer not found');

  return db.query(
    `SELECT * FROM customer_ledger
     WHERE business_id = ? AND customer_id = ?
     ORDER BY entry_date DESC, created_at DESC`,
    [businessId, customerId]
  );
}

async function getCustomerInvoices(businessId, customerId) {
  const exists = await db.query(
    'SELECT id FROM customers WHERE id = ? AND business_id = ? LIMIT 1',
    [customerId, businessId]
  );
  if (!exists[0]) throw new NotFoundError('Customer not found');

  return db.query(
    `SELECT id, invoice_type, invoice_number, temp_local_number, status, issue_date, due_date,
            grand_total_paise, paid_paise, balance_paise
     FROM invoices
     WHERE business_id = ? AND customer_id = ?
     ORDER BY issue_date DESC, created_at DESC`,
    [businessId, customerId]
  );
}

async function bulkImportCustomers(businessId, actorUserId, { csv, rows, allowDuplicate }, ipAddress) {
  const parsed = csv ? parseCsv(csv) : rows || [];
  if (parsed.length === 0) {
    throw new BadRequestError('No customer rows found to import');
  }

  const created = [];
  const errors = [];

  for (let idx = 0; idx < parsed.length; idx += 1) {
    const raw = parsed[idx];
    try {
      const name = (raw.name || raw.customer_name || '').trim();
      if (!name) throw new BadRequestError('Missing customer name');
      const item = await createCustomer(
        businessId,
        actorUserId,
        {
          name,
          customerType: (raw.customer_type || raw.type || 'INDIVIDUAL').toUpperCase() === 'BUSINESS'
            ? 'BUSINESS'
            : 'INDIVIDUAL',
          phone: raw.mobile || raw.phone || null,
          email: raw.email || null,
          gstin: raw.gstin || null,
          notes: raw.notes || null,
          allowDuplicate: Boolean(allowDuplicate),
          billingAddress: raw.address || raw.city
            ? {
                line1: raw.address || raw.city,
                city: raw.city || null,
                stateName: raw.state || null,
                pincode: raw.pincode || null,
              }
            : null,
        },
        ipAddress
      );
      created.push(item.id);
    } catch (err) {
      errors.push({ row: idx + 1, message: err.message });
    }
  }

  return { importedCount: created.length, errorCount: errors.length, errors };
}

async function exportCustomersCsv(businessId) {
  const rows = await db.query(
    `SELECT c.*, addr.line1, addr.city, addr.state_name, addr.state_code, addr.pincode
     FROM customers c
     LEFT JOIN customer_addresses addr
       ON addr.customer_id = c.id AND addr.business_id = c.business_id AND addr.address_type = 'BILLING'
     WHERE c.business_id = ?
     ORDER BY c.name ASC`,
    [businessId]
  );

  return toCsv(
    [
      { label: 'name', key: 'name' },
      { label: 'customer_type', key: 'customer_type' },
      { label: 'mobile', key: 'phone' },
      { label: 'email', key: 'email' },
      { label: 'gstin', key: 'gstin' },
      { label: 'address', key: 'line1' },
      { label: 'city', key: 'city' },
      { label: 'state', key: 'state_name' },
      { label: 'pincode', key: 'pincode' },
      { label: 'balance_inr', get: (r) => (Number(r.current_balance_paise || 0) / 100).toFixed(2) },
      { label: 'active', get: (r) => (r.is_active ? 'true' : 'false') },
    ],
    rows
  );
}

module.exports = {
  listCustomers,
  getCustomerDetail,
  createCustomer,
  updateCustomer,
  deactivateCustomer,
  restoreCustomer,
  getCustomerLedger,
  getCustomerInvoices,
  bulkImportCustomers,
  exportCustomersCsv,
};
