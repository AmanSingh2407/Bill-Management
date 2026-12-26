const { v4: uuidv4 } = require('uuid');
const db = require('../../config/db');
const { BadRequestError, ConflictError, NotFoundError } = require('../../shared/errors');
const { getFinancialYearLabel } = require('../../shared/gstin');
const { writeAuditLog } = require('../../shared/audit');

function calculatePreliminaryTotals(items = [], {
  isInterState = false,
  isTaxInclusive = false,
  invoiceDiscountPaise = 0,
  shippingPaise = 0,
  otherChargesPaise = 0,
} = {}) {
  let subtotalPaise = 0;
  let itemDiscountPaise = 0;
  let taxablePaise = 0;
  let cgstPaise = 0;
  let sgstPaise = 0;
  let igstPaise = 0;

  const computedItems = items.map((item, idx) => {
    const qty = Number(item.quantity ?? 1);
    const unitPricePaise = Math.round(Number(item.unitPricePaise ?? 0));
    const discountPaise = Math.round(Number(item.discountPaise ?? 0));
    const rateBps = Math.round(Number(item.gstRateBps ?? item.taxRateBps ?? 0));
    const inclusive = item.isTaxInclusive !== undefined ? Boolean(item.isTaxInclusive) : Boolean(isTaxInclusive);

    const grossPaise = Math.round(qty * unitPricePaise);
    const netAfterDiscount = Math.max(0, grossPaise - discountPaise);

    let lineTaxable;
    let lineTaxTotal;
    if (rateBps <= 0) {
      lineTaxable = netAfterDiscount;
      lineTaxTotal = 0;
    } else if (inclusive) {
      lineTaxable = Math.round((netAfterDiscount * 10000) / (10000 + rateBps));
      lineTaxTotal = netAfterDiscount - lineTaxable;
    } else {
      lineTaxable = netAfterDiscount;
      lineTaxTotal = Math.round((lineTaxable * rateBps) / 10000);
    }

    let lineCgst = 0;
    let lineSgst = 0;
    let lineIgst = 0;
    if (isInterState) {
      lineIgst = lineTaxTotal;
    } else {
      lineCgst = Math.floor(lineTaxTotal / 2);
      lineSgst = lineTaxTotal - lineCgst;
    }

    const lineTotalPaise = lineTaxable + lineTaxTotal;
    subtotalPaise += grossPaise;
    itemDiscountPaise += discountPaise;
    taxablePaise += lineTaxable;
    cgstPaise += lineCgst;
    sgstPaise += lineSgst;
    igstPaise += lineIgst;

    return {
      id: item.id || uuidv4(),
      productId: item.productId || null,
      lineOrder: item.lineOrder ?? idx,
      itemName: String(item.itemName || 'Item').trim(),
      description: item.description || null,
      sku: item.sku || null,
      hsnSac: item.hsnSac || null,
      unitCode: item.unitCode || null,
      quantity: qty,
      unitPricePaise,
      discountPaise,
      isTaxInclusive: inclusive ? 1 : 0,
      taxRateBps: rateBps,
      taxablePaise: lineTaxable,
      cgstPaise: lineCgst,
      sgstPaise: lineSgst,
      igstPaise: lineIgst,
      lineTotalPaise,
      isCustomItem: item.isCustomItem ? 1 : 0,
    };
  });

  const extra = Math.round(Number(shippingPaise || 0)) + Math.round(Number(otherChargesPaise || 0));
  const invDisc = Math.round(Number(invoiceDiscountPaise || 0));
  const rawTotal = Math.max(0, taxablePaise + cgstPaise + sgstPaise + igstPaise + extra - invDisc);
  const roundedTotal = Math.round(rawTotal / 100) * 100;
  const roundOffPaise = roundedTotal - rawTotal;

  return {
    items: computedItems,
    subtotalPaise,
    itemDiscountPaise,
    invoiceDiscountPaise: invDisc,
    taxablePaise,
    cgstPaise,
    sgstPaise,
    igstPaise,
    shippingPaise: Math.round(Number(shippingPaise || 0)),
    otherChargesPaise: Math.round(Number(otherChargesPaise || 0)),
    roundOffPaise,
    grandTotalPaise: roundedTotal,
  };
}

function mapInvoiceRow(row, items = [], payments = []) {
  return {
    id: row.id,
    businessId: row.business_id,
    customerId: row.customer_id,
    createdBy: row.created_by,
    deviceId: row.device_id,
    invoiceType: row.invoice_type,
    invoiceNumber: row.invoice_number,
    tempLocalNumber: row.temp_local_number,
    financialYear: row.financial_year,
    status: row.status,
    issueDate: row.issue_date,
    dueDate: row.due_date,
    placeOfSupplyState: row.place_of_supply_state,
    isInterState: Boolean(row.is_inter_state),
    isReverseCharge: Boolean(row.is_reverse_charge),
    isTaxInclusive: Boolean(row.is_tax_inclusive),
    subtotalPaise: Number(row.subtotal_paise || 0),
    itemDiscountPaise: Number(row.item_discount_paise || 0),
    invoiceDiscountPaise: Number(row.invoice_discount_paise || 0),
    taxablePaise: Number(row.taxable_paise || 0),
    cgstPaise: Number(row.cgst_paise || 0),
    sgstPaise: Number(row.sgst_paise || 0),
    igstPaise: Number(row.igst_paise || 0),
    shippingPaise: Number(row.shipping_paise || 0),
    otherChargesPaise: Number(row.other_charges_paise || 0),
    roundOffPaise: Number(row.round_off_paise || 0),
    grandTotalPaise: Number(row.grand_total_paise || 0),
    paidPaise: Number(row.paid_paise || 0),
    balancePaise: Number(row.balance_paise || 0),
    notes: row.notes,
    terms: row.terms,
    customerSnapshot:
      typeof row.customer_snapshot_json === 'string'
        ? JSON.parse(row.customer_snapshot_json)
        : row.customer_snapshot_json,
    businessSnapshot:
      typeof row.business_snapshot_json === 'string'
        ? JSON.parse(row.business_snapshot_json)
        : row.business_snapshot_json,
    version: row.version,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
    deletedAt: row.deleted_at,
    items: items.map((it) => ({
      id: it.id,
      productId: it.product_id,
      lineOrder: it.line_order,
      itemName: it.item_name,
      description: it.description,
      sku: it.sku,
      hsnSac: it.hsn_sac,
      unitCode: it.unit_code,
      quantity: Number(it.quantity),
      unitPricePaise: Number(it.unit_price_paise),
      discountPaise: Number(it.discount_paise || 0),
      isTaxInclusive: Boolean(it.is_tax_inclusive),
      gstRateBps: Number(it.tax_rate_bps || 0),
      taxablePaise: Number(it.taxable_paise || 0),
      cgstPaise: Number(it.cgst_paise || 0),
      sgstPaise: Number(it.sgst_paise || 0),
      igstPaise: Number(it.igst_paise || 0),
      lineTotalPaise: Number(it.line_total_paise || 0),
      isCustomItem: Boolean(it.is_custom_item),
    })),
    payments: payments.map((p) => ({
      id: p.id,
      invoiceId: p.invoice_id,
      customerId: p.customer_id,
      mode: p.mode,
      amountPaise: Number(p.amount_paise),
      isRefund: Boolean(p.is_refund),
      status: p.status,
      paymentSource: p.payment_source || 'SERVER_RECORDED',
      referenceNo: p.reference_no,
      idempotencyKey: p.idempotency_key,
      notes: p.notes,
      paidAt: p.paid_at,
      version: p.version,
      createdAt: p.created_at,
      updatedAt: p.updated_at,
    })),
  };
}

async function listInvoices(businessId, { status, search, limit = 50, offset = 0 } = {}) {
  const params = [businessId];
  let where = 'WHERE business_id = ? AND deleted_at IS NULL';

  if (status && status !== 'ALL') {
    where += ' AND status = ?';
    params.push(status);
  }
  if (search) {
    where += ' AND (invoice_number LIKE ? OR temp_local_number LIKE ? OR notes LIKE ?)';
    const like = `%${search.trim()}%`;
    params.push(like, like, like);
  }

  const rows = await db.query(
    `SELECT * FROM invoices ${where} ORDER BY updated_at DESC LIMIT ? OFFSET ?`,
    [...params, Number(limit), Number(offset)]
  );
  if (rows.length === 0) return { items: [], total: 0 };

  const ids = rows.map((r) => r.id);
  const placeholders = ids.map(() => '?').join(',');
  const [items, payments] = await Promise.all([
    db.query(
      `SELECT * FROM invoice_items WHERE business_id = ? AND invoice_id IN (${placeholders}) ORDER BY line_order ASC`,
      [businessId, ...ids]
    ),
    db.query(
      `SELECT * FROM invoice_payments WHERE business_id = ? AND invoice_id IN (${placeholders}) ORDER BY paid_at DESC`,
      [businessId, ...ids]
    ),
  ]);

  const itemsByInv = new Map();
  for (const it of items) {
    const arr = itemsByInv.get(it.invoice_id) || [];
    arr.push(it);
    itemsByInv.set(it.invoice_id, arr);
  }
  const paysByInv = new Map();
  for (const p of payments) {
    const arr = paysByInv.get(p.invoice_id) || [];
    arr.push(p);
    paysByInv.set(p.invoice_id, arr);
  }

  return {
    items: rows.map((r) => mapInvoiceRow(r, itemsByInv.get(r.id) || [], paysByInv.get(r.id) || [])),
    total: rows.length,
  };
}

async function getInvoiceById(businessId, invoiceId) {
  const rows = await db.query(
    'SELECT * FROM invoices WHERE id = ? AND business_id = ? AND deleted_at IS NULL LIMIT 1',
    [invoiceId, businessId]
  );
  if (!rows[0]) throw new NotFoundError('Invoice not found');
  const [items, payments] = await Promise.all([
    db.query(
      'SELECT * FROM invoice_items WHERE business_id = ? AND invoice_id = ? ORDER BY line_order ASC',
      [businessId, invoiceId]
    ),
    db.query(
      'SELECT * FROM invoice_payments WHERE business_id = ? AND invoice_id = ? ORDER BY paid_at DESC',
      [businessId, invoiceId]
    ),
  ]);
  return mapInvoiceRow(rows[0], items, payments);
}

async function upsertDraftInvoice(businessId, userId, input, ipAddress = null) {
  const invoiceId = input.id || uuidv4();
  const issueDate = (input.issueDate || new Date().toISOString().slice(0, 10)).slice(0, 10);
  const financialYear = input.financialYear || getFinancialYearLabel(new Date(issueDate));

  const totals = calculatePreliminaryTotals(input.items || [], {
    isInterState: input.isInterState,
    isTaxInclusive: input.isTaxInclusive,
    invoiceDiscountPaise: input.invoiceDiscountPaise,
    shippingPaise: input.shippingPaise,
    otherChargesPaise: input.otherChargesPaise,
  });

  await db.withTransaction(async (conn) => {
    const [existingRows] = await conn.execute(
      'SELECT * FROM invoices WHERE id = ? AND business_id = ? LIMIT 1 FOR UPDATE',
      [invoiceId, businessId]
    );
    const existing = existingRows[0];

    if (existing) {
      if (existing.status !== 'DRAFT') {
        throw new ConflictError(
          'Finalized or cancelled invoices are immutable',
          { serverSnapshot: existing },
          'INVOICE_IMMUTABLE'
        );
      }
      if (input.baseVersion !== undefined && Number(existing.version) !== Number(input.baseVersion)) {
        throw new ConflictError(
          'Invoice draft was updated on another device',
          { serverSnapshot: existing },
          'VERSION_CONFLICT'
        );
      }

      const paidPaise = Number(existing.paid_paise || 0);
      const balancePaise = Math.max(0, totals.grandTotalPaise - paidPaise);

      await conn.execute(
        `UPDATE invoices SET
           customer_id = ?, device_id = ?, invoice_type = ?, temp_local_number = ?,
           financial_year = ?, issue_date = ?, due_date = ?, place_of_supply_state = ?,
           is_inter_state = ?, is_reverse_charge = ?, is_tax_inclusive = ?,
           subtotal_paise = ?, item_discount_paise = ?, invoice_discount_paise = ?,
           taxable_paise = ?, cgst_paise = ?, sgst_paise = ?, igst_paise = ?,
           shipping_paise = ?, other_charges_paise = ?, round_off_paise = ?,
           grand_total_paise = ?, balance_paise = ?, notes = ?, terms = ?,
           customer_snapshot_json = ?, business_snapshot_json = ?,
           version = version + 1
         WHERE id = ? AND business_id = ?`,
        [
          input.customerId || null,
          input.deviceId || null,
          input.invoiceType || existing.invoice_type,
          input.tempLocalNumber || existing.temp_local_number,
          financialYear,
          issueDate,
          input.dueDate || null,
          input.placeOfSupplyState || null,
          input.isInterState ? 1 : 0,
          input.isReverseCharge ? 1 : 0,
          input.isTaxInclusive ? 1 : 0,
          totals.subtotalPaise,
          totals.itemDiscountPaise,
          totals.invoiceDiscountPaise,
          totals.taxablePaise,
          totals.cgstPaise,
          totals.sgstPaise,
          totals.igstPaise,
          totals.shippingPaise,
          totals.otherChargesPaise,
          totals.roundOffPaise,
          totals.grandTotalPaise,
          balancePaise,
          input.notes || null,
          input.terms || null,
          input.customerSnapshot ? JSON.stringify(input.customerSnapshot) : null,
          input.businessSnapshot ? JSON.stringify(input.businessSnapshot) : null,
          invoiceId,
          businessId,
        ]
      );
      await conn.execute('DELETE FROM invoice_items WHERE invoice_id = ? AND business_id = ?', [
        invoiceId,
        businessId,
      ]);
    } else {
      await conn.execute(
        `INSERT INTO invoices (
           id, business_id, customer_id, created_by, device_id, invoice_type,
           invoice_number, temp_local_number, financial_year, status, issue_date, due_date,
           place_of_supply_state, is_inter_state, is_reverse_charge, is_tax_inclusive,
           subtotal_paise, item_discount_paise, invoice_discount_paise, taxable_paise,
           cgst_paise, sgst_paise, igst_paise, shipping_paise, other_charges_paise,
           round_off_paise, grand_total_paise, paid_paise, balance_paise,
           notes, terms, customer_snapshot_json, business_snapshot_json
         ) VALUES (?, ?, ?, ?, ?, ?, NULL, ?, ?, 'DRAFT', ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?, ?, ?, ?, ?)`,
        [
          invoiceId,
          businessId,
          input.customerId || null,
          userId,
          input.deviceId || null,
          input.invoiceType || 'GST_TAX_INVOICE',
          input.tempLocalNumber || `DRAFT-${invoiceId.slice(0, 8).toUpperCase()}`,
          financialYear,
          issueDate,
          input.dueDate || null,
          input.placeOfSupplyState || null,
          input.isInterState ? 1 : 0,
          input.isReverseCharge ? 1 : 0,
          input.isTaxInclusive ? 1 : 0,
          totals.subtotalPaise,
          totals.itemDiscountPaise,
          totals.invoiceDiscountPaise,
          totals.taxablePaise,
          totals.cgstPaise,
          totals.sgstPaise,
          totals.igstPaise,
          totals.shippingPaise,
          totals.otherChargesPaise,
          totals.roundOffPaise,
          totals.grandTotalPaise,
          totals.grandTotalPaise,
          input.notes || null,
          input.terms || null,
          input.customerSnapshot ? JSON.stringify(input.customerSnapshot) : null,
          input.businessSnapshot ? JSON.stringify(input.businessSnapshot) : null,
        ]
      );
    }

    for (const item of totals.items) {
      await conn.execute(
        `INSERT INTO invoice_items (
           id, business_id, invoice_id, product_id, line_order, item_name, description,
           sku, hsn_sac, unit_code, quantity, unit_price_paise, discount_paise,
           is_tax_inclusive, tax_rate_bps, taxable_paise, cgst_paise, sgst_paise,
           igst_paise, line_total_paise, is_custom_item
         ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          item.id,
          businessId,
          invoiceId,
          item.productId,
          item.lineOrder,
          item.itemName,
          item.description,
          item.sku,
          item.hsnSac,
          item.unitCode,
          item.quantity,
          item.unitPricePaise,
          item.discountPaise,
          item.isTaxInclusive,
          item.taxRateBps,
          item.taxablePaise,
          item.cgstPaise,
          item.sgstPaise,
          item.igstPaise,
          item.lineTotalPaise,
          item.isCustomItem,
        ]
      );
    }
  });

  await writeAuditLog(null, {
    businessId,
    actorUserId: userId,
    action: input.id ? 'INVOICE_DRAFT_UPDATED' : 'INVOICE_DRAFT_CREATED',
    entityType: 'invoice',
    entityId: invoiceId,
    ipAddress,
  });

  return getInvoiceById(businessId, invoiceId);
}

async function deleteDraftInvoice(businessId, invoiceId, userId, ipAddress = null) {
  const rows = await db.query(
    'SELECT * FROM invoices WHERE id = ? AND business_id = ? AND deleted_at IS NULL LIMIT 1',
    [invoiceId, businessId]
  );
  if (!rows[0]) throw new NotFoundError('Invoice not found');
  if (rows[0].status !== 'DRAFT') {
    throw new BadRequestError('Only DRAFT invoices can be deleted. Cancel finalized invoices instead.');
  }

  await db.query(
    'UPDATE invoices SET deleted_at = NOW(3), version = version + 1 WHERE id = ? AND business_id = ?',
    [invoiceId, businessId]
  );

  await writeAuditLog(null, {
    businessId,
    actorUserId: userId,
    action: 'INVOICE_DRAFT_DELETED',
    entityType: 'invoice',
    entityId: invoiceId,
    ipAddress,
  });

  return { deleted: true, id: invoiceId };
}

async function recordPayment(businessId, userId, input, ipAddress = null) {
  const paymentId = input.id || uuidv4();
  const idempotencyKey = input.idempotencyKey || paymentId;
  const amountPaise = Math.round(Number(input.amountPaise || 0));
  if (amountPaise <= 0) {
    throw new BadRequestError('Payment amount must be positive');
  }

  // Never falsely mark offline or manual UPI/CARD entry as gateway-verified without gateway confirmation.
  const paymentSource =
    input.paymentSource === 'GATEWAY_VERIFIED' && input.gatewayVerified === true
      ? 'GATEWAY_VERIFIED'
      : input.paymentSource === 'LOCAL_RECORDED'
        ? 'LOCAL_RECORDED'
        : 'SERVER_RECORDED';

  const status = input.status === 'PENDING' || input.status === 'FAILED' ? input.status : 'VERIFIED';

  await db.withTransaction(async (conn) => {
    const [dupRows] = await conn.execute(
      'SELECT * FROM invoice_payments WHERE business_id = ? AND (id = ? OR idempotency_key = ?) LIMIT 1',
      [businessId, paymentId, idempotencyKey]
    );
    if (dupRows[0]) {
      return;
    }

    const [invRows] = await conn.execute(
      'SELECT * FROM invoices WHERE id = ? AND business_id = ? AND deleted_at IS NULL LIMIT 1 FOR UPDATE',
      [input.invoiceId, businessId]
    );
    const inv = invRows[0];
    if (!inv) {
      throw new NotFoundError('Invoice not found for payment');
    }

    await conn.execute(
      `INSERT INTO invoice_payments (
         id, business_id, invoice_id, customer_id, recorded_by, mode,
         amount_paise, is_refund, status, payment_source, reference_no, idempotency_key,
         notes, paid_at
       ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        paymentId,
        businessId,
        input.invoiceId,
        input.customerId || inv.customer_id || null,
        userId,
        input.mode || 'CASH',
        amountPaise,
        input.isRefund ? 1 : 0,
        status,
        paymentSource,
        input.referenceNo || null,
        idempotencyKey,
        input.notes || null,
        input.paidAt ? new Date(input.paidAt) : new Date(),
      ]
    );

    const [sumRows] = await conn.execute(
      `SELECT COALESCE(SUM(CASE WHEN is_refund = 1 THEN -amount_paise ELSE amount_paise END), 0) AS net_paid
       FROM invoice_payments
       WHERE business_id = ? AND invoice_id = ? AND status = 'VERIFIED'`,
      [businessId, input.invoiceId]
    );
    const netPaid = Math.max(0, Number(sumRows[0]?.net_paid || 0));
    const grandTotal = Number(inv.grand_total_paise || 0);
    const balance = Math.max(0, grandTotal - netPaid);

    let nextStatus = inv.status;
    if (inv.status !== 'DRAFT' && inv.status !== 'CANCELLED') {
      if (balance === 0 && grandTotal > 0) {
        nextStatus = 'PAID';
      } else if (netPaid > 0) {
        nextStatus = 'PARTIALLY_PAID';
      } else {
        nextStatus = 'UNPAID';
      }
    }

    await conn.execute(
      'UPDATE invoices SET paid_paise = ?, balance_paise = ?, status = ?, version = version + 1 WHERE id = ? AND business_id = ?',
      [netPaid, balance, nextStatus, input.invoiceId, businessId]
    );
  });

  await writeAuditLog(null, {
    businessId,
    actorUserId: userId,
    action: 'PAYMENT_RECORDED',
    entityType: 'payment',
    entityId: paymentId,
    ipAddress,
  });

  const [row] = await db.query('SELECT * FROM invoice_payments WHERE id = ? LIMIT 1', [paymentId]);
  return row;
}

async function reserveSequenceRange(businessId, deviceId, {
  invoiceType = 'GST_TAX_INVOICE',
  blockSize = 25,
} = {}) {
  const fy = getFinancialYearLabel(new Date());
  const prefixMap = {
    GST_TAX_INVOICE: 'INV',
    BILL_OF_SUPPLY: 'BOS',
    NON_GST_INVOICE: 'BILL',
    QUOTATION: 'QTN',
    PROFORMA_INVOICE: 'PRF',
    CREDIT_NOTE: 'CN',
    DEBIT_NOTE: 'DN',
    DELIVERY_CHALLAN: 'DC',
    PAYMENT_RECEIPT: 'RCPT',
  };
  const defaultPrefix = prefixMap[invoiceType] || 'INV';

  return db.withTransaction(async (conn) => {
    const [seqRows] = await conn.execute(
      'SELECT * FROM invoice_sequences WHERE business_id = ? AND invoice_type = ? AND financial_year = ? LIMIT 1 FOR UPDATE',
      [businessId, invoiceType, fy]
    );

    let seq = seqRows[0];
    if (!seq) {
      const seqId = uuidv4();
      await conn.execute(
        `INSERT INTO invoice_sequences (id, business_id, invoice_type, financial_year, prefix, next_number, reserved_ranges_json)
         VALUES (?, ?, ?, ?, ?, 1, ?)`,
        [seqId, businessId, invoiceType, fy, defaultPrefix, JSON.stringify([])]
      );
      const [reloaded] = await conn.execute('SELECT * FROM invoice_sequences WHERE id = ?', [seqId]);
      seq = reloaded[0];
    }

    const ranges = typeof seq.reserved_ranges_json === 'string'
      ? JSON.parse(seq.reserved_ranges_json)
      : (seq.reserved_ranges_json || []);

    const existingActive = deviceId
      ? ranges.find((r) => r.deviceId === deviceId && Number(r.end) >= Number(r.next || r.start))
      : null;

    if (existingActive) {
      return {
        prefix: seq.prefix,
        financialYear: fy,
        start: existingActive.start,
        end: existingActive.end,
      };
    }

    const start = Number(seq.next_number || 1);
    const end = start + blockSize - 1;
    ranges.push({
      deviceId: deviceId || 'default',
      start,
      end,
      reservedAt: new Date().toISOString(),
    });

    await conn.execute(
      'UPDATE invoice_sequences SET next_number = ?, reserved_ranges_json = ? WHERE id = ?',
      [end + 1, JSON.stringify(ranges), seq.id]
    );

    return {
      prefix: seq.prefix,
      financialYear: fy,
      start,
      end,
    };
  });
}

module.exports = {
  calculatePreliminaryTotals,
  listInvoices,
  getInvoiceById,
  upsertDraftInvoice,
  deleteDraftInvoice,
  recordPayment,
  reserveSequenceRange,
};
