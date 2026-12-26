const { v4: uuidv4 } = require('uuid');
const db = require('../../config/db');
const { BadRequestError, ConflictError, ForbiddenError, NotFoundError } = require('../../shared/errors');
const { getDefaultPermissionsForRole, resolveEffectivePermissions } = require('../../shared/permissions');
const { validateGstin, getFinancialYearLabel } = require('../../shared/gstin');
const { writeAuditLog } = require('../../shared/audit');
const { saveBusinessAsset } = require('../../shared/storage');

function mapBusinessSummary(row) {
  return {
    id: row.id,
    ownerId: row.owner_id,
    name: row.name,
    legalName: row.legal_name,
    category: row.category,
    email: row.email,
    phone: row.phone,
    logoUrl: row.logo_url,
    city: row.city,
    stateName: row.state_name,
    stateCode: row.state_code,
    currencyCode: row.currency_code,
    financialYearStartMonth: row.financial_year_start_month,
    isGstEnabled: Boolean(row.is_gst_enabled),
    gstin: row.gstin,
    invoicePrefix: row.invoice_prefix,
    role: row.role,
    permissions: resolveEffectivePermissions(row.role, row.permissions_json),
    createdAt: row.created_at,
  };
}

async function getBusinessDetail(businessId, membership) {
  const rows = await db.query(
    `SELECT b.*, g.is_gst_enabled, g.gstin, g.pan, g.state_code AS gst_state_code,
            g.registration_type, g.default_reverse_charge, g.default_tax_inclusive,
            s.default_template_id, s.invoice_prefix, s.quotation_prefix, s.proforma_prefix,
            s.credit_note_prefix, s.debit_note_prefix, s.challan_prefix, s.receipt_prefix,
            s.default_due_days, s.enable_round_off, s.bank_name, s.bank_account_number,
            s.bank_ifsc, s.bank_branch, s.upi_id, s.default_terms, s.default_notes, s.category_config_json
     FROM businesses b
     LEFT JOIN business_gst_details g ON g.business_id = b.id
     LEFT JOIN business_settings s ON s.business_id = b.id
     WHERE b.id = ? AND b.is_active = 1
     LIMIT 1`,
    [businessId]
  );

  const row = rows[0];
  if (!row) {
    throw new NotFoundError('Business not found');
  }

  return {
    id: row.id,
    ownerId: row.owner_id,
    name: row.name,
    legalName: row.legal_name,
    category: row.category,
    email: row.email,
    phone: row.phone,
    website: row.website,
    logoUrl: row.logo_url,
    signatureUrl: row.signature_url,
    stampUrl: row.stamp_url,
    addressLine1: row.address_line1,
    addressLine2: row.address_line2,
    city: row.city,
    stateName: row.state_name,
    stateCode: row.state_code,
    pincode: row.pincode,
    country: row.country,
    currencyCode: row.currency_code,
    financialYearStartMonth: row.financial_year_start_month,
    version: row.version,
    gst: {
      isGstEnabled: Boolean(row.is_gst_enabled),
      gstin: row.gstin,
      pan: row.pan,
      stateCode: row.gst_state_code || row.state_code,
      registrationType: row.registration_type || 'UNREGISTERED',
      defaultReverseCharge: Boolean(row.default_reverse_charge),
      defaultTaxInclusive: Boolean(row.default_tax_inclusive),
    },
    settings: {
      defaultTemplateId: row.default_template_id,
      invoicePrefix: row.invoice_prefix || 'INV',
      quotationPrefix: row.quotation_prefix || 'QTN',
      proformaPrefix: row.proforma_prefix || 'PRF',
      creditNotePrefix: row.credit_note_prefix || 'CN',
      debitNotePrefix: row.debit_note_prefix || 'DN',
      challanPrefix: row.challan_prefix || 'DC',
      receiptPrefix: row.receipt_prefix || 'RCPT',
      defaultDueDays: row.default_due_days ?? 15,
      enableRoundOff: row.enable_round_off !== 0,
      bankName: row.bank_name,
      bankAccountNumber: row.bank_account_number,
      bankIfsc: row.bank_ifsc,
      bankBranch: row.bank_branch,
      upiId: row.upi_id,
      defaultTerms: row.default_terms,
      defaultNotes: row.default_notes,
      categoryConfig: row.category_config_json || null,
    },
    access: membership
      ? {
          role: membership.role,
          permissions: membership.permissions,
        }
      : undefined,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

async function listUserBusinesses(userId) {
  const rows = await db.query(
    `SELECT b.*, bm.role, bm.permissions_json, g.is_gst_enabled, g.gstin, s.invoice_prefix
     FROM business_members bm
     INNER JOIN businesses b ON b.id = bm.business_id
     LEFT JOIN business_gst_details g ON g.business_id = b.id
     LEFT JOIN business_settings s ON s.business_id = b.id
     WHERE bm.user_id = ? AND bm.status = 'ACTIVE' AND b.is_active = 1
     ORDER BY b.created_at ASC`,
    [userId]
  );
  return rows.map(mapBusinessSummary);
}

async function createBusiness(userId, input, ipAddress = null) {
  let normalizedGstin = null;
  let derivedStateCode = input.stateCode || null;
  let derivedPan = null;

  if (input.isGstEnabled && input.gstin) {
    const check = validateGstin(input.gstin);
    if (!check.valid) {
      throw new BadRequestError(check.reason, null, 'INVALID_GSTIN');
    }
    normalizedGstin = check.normalized;
    derivedStateCode = derivedStateCode || check.stateCode;
    derivedPan = check.pan;
  }

  const businessId = uuidv4();
  const ownerPerms = getDefaultPermissionsForRole('OWNER');

  await db.withTransaction(async (conn) => {
    await conn.execute(
      `INSERT INTO businesses (
         id, owner_id, name, legal_name, category, email, phone, website,
         address_line1, address_line2, city, state_name, state_code, pincode,
         country, currency_code, financial_year_start_month
       ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        businessId,
        userId,
        input.name,
        input.legalName || null,
        input.category.toUpperCase(),
        input.email || null,
        input.phone || null,
        input.website || null,
        input.addressLine1 || null,
        input.addressLine2 || null,
        input.city || null,
        input.stateName || null,
        derivedStateCode,
        input.pincode || null,
        input.country || 'India',
        input.currencyCode || 'INR',
        input.financialYearStartMonth || 4,
      ]
    );

    await conn.execute(
      `INSERT INTO business_members (id, business_id, user_id, role, permissions_json, status, joined_at)
       VALUES (?, ?, ?, 'OWNER', ?, 'ACTIVE', NOW(3))`,
      [uuidv4(), businessId, userId, JSON.stringify(ownerPerms)]
    );

    await conn.execute(
      `INSERT INTO business_gst_details (id, business_id, is_gst_enabled, gstin, pan, state_code, registration_type)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [
        uuidv4(),
        businessId,
        input.isGstEnabled ? 1 : 0,
        normalizedGstin,
        derivedPan,
        derivedStateCode,
        input.isGstEnabled ? (input.registrationType === 'UNREGISTERED' ? 'REGULAR' : input.registrationType) : 'UNREGISTERED',
      ]
    );

    await conn.execute(
      `INSERT INTO business_settings (
         id, business_id, invoice_prefix, bank_name, bank_account_number, bank_ifsc, bank_branch, upi_id
       ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        uuidv4(),
        businessId,
        input.invoicePrefix || 'INV',
        input.bankName || null,
        input.bankAccountNumber || null,
        input.bankIfsc || null,
        input.bankBranch || null,
        input.upiId || null,
      ]
    );

    const fy = getFinancialYearLabel(new Date(), input.financialYearStartMonth || 4);
    await conn.execute(
      `INSERT INTO invoice_sequences (id, business_id, invoice_type, financial_year, prefix, next_number)
       VALUES (?, ?, 'GST_TAX_INVOICE', ?, ?, 1)`,
      [uuidv4(), businessId, fy, input.invoicePrefix || 'INV']
    );

    await writeAuditLog(conn, {
      businessId,
      actorUserId: userId,
      action: 'BUSINESS_CREATED',
      entityType: 'business',
      entityId: businessId,
      after: { name: input.name, category: input.category },
      ipAddress,
    });
  });

  return getBusinessDetail(businessId, { role: 'OWNER', permissions: ownerPerms });
}

async function updateBusiness(businessId, userId, membership, input, ipAddress = null) {
  await db.withTransaction(async (conn) => {
    const bizFields = [];
    const bizParams = [];
    const simpleMap = {
      name: 'name',
      legalName: 'legal_name',
      category: 'category',
      email: 'email',
      phone: 'phone',
      website: 'website',
      addressLine1: 'address_line1',
      addressLine2: 'address_line2',
      city: 'city',
      stateName: 'state_name',
      stateCode: 'state_code',
      pincode: 'pincode',
      financialYearStartMonth: 'financial_year_start_month',
    };

    for (const [key, col] of Object.entries(simpleMap)) {
      if (input[key] !== undefined) {
        bizFields.push(`${col} = ?`);
        bizParams.push(key === 'category' ? String(input[key]).toUpperCase() : input[key]);
      }
    }

    if (bizFields.length > 0) {
      bizFields.push('version = version + 1');
      bizParams.push(businessId);
      await conn.execute(`UPDATE businesses SET ${bizFields.join(', ')} WHERE id = ?`, bizParams);
    }

    if (input.gst) {
      const g = input.gst;
      const gFields = [];
      const gParams = [];

      if (g.gstin !== undefined && g.gstin !== null && g.gstin !== '') {
        const check = validateGstin(g.gstin);
        if (!check.valid) {
          throw new BadRequestError(check.reason, null, 'INVALID_GSTIN');
        }
        gFields.push('gstin = ?', 'pan = ?');
        gParams.push(check.normalized, check.pan);
        if (g.stateCode === undefined) {
          gFields.push('state_code = ?');
          gParams.push(check.stateCode);
        }
      } else if (g.gstin === null) {
        gFields.push('gstin = NULL', 'pan = NULL');
      }

      if (g.isGstEnabled !== undefined) {
        gFields.push('is_gst_enabled = ?');
        gParams.push(g.isGstEnabled ? 1 : 0);
      }
      if (g.stateCode !== undefined) {
        gFields.push('state_code = ?');
        gParams.push(g.stateCode);
      }
      if (g.registrationType !== undefined) {
        gFields.push('registration_type = ?');
        gParams.push(g.registrationType);
      }
      if (g.defaultReverseCharge !== undefined) {
        gFields.push('default_reverse_charge = ?');
        gParams.push(g.defaultReverseCharge ? 1 : 0);
      }
      if (g.defaultTaxInclusive !== undefined) {
        gFields.push('default_tax_inclusive = ?');
        gParams.push(g.defaultTaxInclusive ? 1 : 0);
      }

      if (gFields.length > 0) {
        gParams.push(businessId);
        await conn.execute(`UPDATE business_gst_details SET ${gFields.join(', ')} WHERE business_id = ?`, gParams);
      }
    }

    if (input.settings) {
      const s = input.settings;
      const sFields = [];
      const sParams = [];
      const settingsMap = {
        defaultTemplateId: 'default_template_id',
        invoicePrefix: 'invoice_prefix',
        quotationPrefix: 'quotation_prefix',
        proformaPrefix: 'proforma_prefix',
        creditNotePrefix: 'credit_note_prefix',
        debitNotePrefix: 'debit_note_prefix',
        challanPrefix: 'challan_prefix',
        receiptPrefix: 'receipt_prefix',
        defaultDueDays: 'default_due_days',
        bankName: 'bank_name',
        bankAccountNumber: 'bank_account_number',
        bankIfsc: 'bank_ifsc',
        bankBranch: 'bank_branch',
        upiId: 'upi_id',
        defaultTerms: 'default_terms',
        defaultNotes: 'default_notes',
      };

      for (const [key, col] of Object.entries(settingsMap)) {
        if (s[key] !== undefined) {
          sFields.push(`${col} = ?`);
          sParams.push(s[key]);
        }
      }
      if (s.enableRoundOff !== undefined) {
        sFields.push('enable_round_off = ?');
        sParams.push(s.enableRoundOff ? 1 : 0);
      }
      if (s.categoryConfig !== undefined) {
        sFields.push('category_config_json = ?');
        sParams.push(s.categoryConfig ? JSON.stringify(s.categoryConfig) : null);
      }

      if (sFields.length > 0) {
        sParams.push(businessId);
        await conn.execute(`UPDATE business_settings SET ${sFields.join(', ')} WHERE business_id = ?`, sParams);
      }
    }

    await writeAuditLog(conn, {
      businessId,
      actorUserId: userId,
      action: 'BUSINESS_UPDATED',
      entityType: 'business',
      entityId: businessId,
      after: input,
      ipAddress,
    });
  });

  return getBusinessDetail(businessId, membership);
}

async function uploadBusinessImage(businessId, userId, assetType, fileBuffer, ipAddress = null) {
  const columnMap = {
    logo: 'logo_url',
    signature: 'signature_url',
    stamp: 'stamp_url',
  };
  const col = columnMap[assetType];
  if (!col) {
    throw new BadRequestError('Invalid asset type');
  }

  const saved = await saveBusinessAsset({ businessId, folder: assetType, buffer: fileBuffer });
  await db.query(`UPDATE businesses SET ${col} = ?, version = version + 1 WHERE id = ?`, [saved.url, businessId]);
  await writeAuditLog(null, {
    businessId,
    actorUserId: userId,
    action: `BUSINESS_${assetType.toUpperCase()}_UPDATED`,
    entityType: 'business',
    entityId: businessId,
    after: { url: saved.url },
    ipAddress,
  });

  return saved;
}

async function listMembers(businessId) {
  const rows = await db.query(
    `SELECT bm.id, bm.business_id, bm.user_id, bm.role, bm.permissions_json, bm.status, bm.joined_at,
            u.full_name, u.email, u.phone
     FROM business_members bm
     INNER JOIN users u ON u.id = bm.user_id
     WHERE bm.business_id = ?
     ORDER BY FIELD(bm.role, 'OWNER', 'ADMIN', 'ACCOUNTANT', 'SALESPERSON', 'VIEWER'), bm.created_at ASC`,
    [businessId]
  );

  return rows.map((row) => ({
    id: row.id,
    businessId: row.business_id,
    userId: row.user_id,
    fullName: row.full_name,
    email: row.email,
    phone: row.phone,
    role: row.role,
    permissions: resolveEffectivePermissions(row.role, row.permissions_json),
    status: row.status,
    joinedAt: row.joined_at,
  }));
}

async function addMember(businessId, actorUserId, { identifier, role, permissions }, ipAddress = null) {
  const normalized = identifier.includes('@') ? identifier.toLowerCase() : identifier;
  const users = await db.query('SELECT id, full_name, email, phone FROM users WHERE email = ? OR phone = ? LIMIT 1', [
    normalized,
    normalized,
  ]);
  const targetUser = users[0];
  if (!targetUser) {
    throw new NotFoundError('No registered user found with that email or phone');
  }

  const existing = await db.query(
    'SELECT id FROM business_members WHERE business_id = ? AND user_id = ? LIMIT 1',
    [businessId, targetUser.id]
  );
  if (existing.length > 0) {
    throw new ConflictError('User is already a member of this business');
  }

  const effectivePerms = permissions && permissions.length > 0 ? permissions : getDefaultPermissionsForRole(role);
  const memberId = uuidv4();

  await db.query(
    `INSERT INTO business_members (id, business_id, user_id, role, permissions_json, status, invited_by, joined_at)
     VALUES (?, ?, ?, ?, ?, 'ACTIVE', ?, NOW(3))`,
    [memberId, businessId, targetUser.id, role, JSON.stringify(effectivePerms), actorUserId]
  );

  await writeAuditLog(null, {
    businessId,
    actorUserId,
    action: 'MEMBER_ADDED',
    entityType: 'business_member',
    entityId: memberId,
    after: { userId: targetUser.id, role },
    ipAddress,
  });

  return {
    id: memberId,
    businessId,
    userId: targetUser.id,
    fullName: targetUser.full_name,
    email: targetUser.email,
    phone: targetUser.phone,
    role,
    permissions: effectivePerms,
    status: 'ACTIVE',
  };
}

async function updateMember(businessId, memberId, actorUserId, actorRole, updates, ipAddress = null) {
  const rows = await db.query('SELECT * FROM business_members WHERE id = ? AND business_id = ? LIMIT 1', [
    memberId,
    businessId,
  ]);
  const target = rows[0];
  if (!target) {
    throw new NotFoundError('Member not found');
  }

  if (target.role === 'OWNER' && actorRole !== 'OWNER') {
    throw new ForbiddenError('Only an owner can modify owner membership');
  }

  if (target.role === 'OWNER' && ((updates.role && updates.role !== 'OWNER') || updates.status === 'SUSPENDED')) {
    const owners = await db.query(
      "SELECT COUNT(*) AS cnt FROM business_members WHERE business_id = ? AND role = 'OWNER' AND status = 'ACTIVE'",
      [businessId]
    );
    if (owners[0].cnt <= 1) {
      throw new BadRequestError('Cannot demote or suspend the sole owner of a business');
    }
  }

  const nextRole = updates.role || target.role;
  const nextPerms =
    updates.permissions !== undefined
      ? updates.permissions
      : updates.role
      ? getDefaultPermissionsForRole(nextRole)
      : resolveEffectivePermissions(target.role, target.permissions_json);
  const nextStatus = updates.status || target.status;

  await db.query(
    'UPDATE business_members SET role = ?, permissions_json = ?, status = ? WHERE id = ? AND business_id = ?',
    [nextRole, JSON.stringify(nextPerms), nextStatus, memberId, businessId]
  );

  await writeAuditLog(null, {
    businessId,
    actorUserId,
    action: 'MEMBER_UPDATED',
    entityType: 'business_member',
    entityId: memberId,
    before: { role: target.role, status: target.status },
    after: { role: nextRole, status: nextStatus },
    ipAddress,
  });

  return {
    id: memberId,
    businessId,
    userId: target.user_id,
    role: nextRole,
    permissions: nextPerms,
    status: nextStatus,
  };
}

async function removeMember(businessId, memberId, actorUserId, ipAddress = null) {
  const rows = await db.query('SELECT * FROM business_members WHERE id = ? AND business_id = ? LIMIT 1', [
    memberId,
    businessId,
  ]);
  const target = rows[0];
  if (!target) {
    throw new NotFoundError('Member not found');
  }
  if (target.role === 'OWNER') {
    throw new BadRequestError('Cannot remove business owner');
  }

  await db.query('DELETE FROM business_members WHERE id = ? AND business_id = ?', [memberId, businessId]);
  await writeAuditLog(null, {
    businessId,
    actorUserId,
    action: 'MEMBER_REMOVED',
    entityType: 'business_member',
    entityId: memberId,
    before: { userId: target.user_id, role: target.role },
    ipAddress,
  });
  return { removed: true };
}

async function listAuditLogs(businessId, limit = 50, offset = 0) {
  return db.query(
    `SELECT a.*, u.full_name AS actor_name
     FROM audit_logs a
     LEFT JOIN users u ON u.id = a.actor_user_id
     WHERE a.business_id = ?
     ORDER BY a.created_at DESC
     LIMIT ? OFFSET ?`,
    [businessId, Number(limit), Number(offset)]
  );
}

module.exports = {
  listUserBusinesses,
  createBusiness,
  getBusinessDetail,
  updateBusiness,
  uploadBusinessImage,
  listMembers,
  addMember,
  updateMember,
  removeMember,
  listAuditLogs,
};
