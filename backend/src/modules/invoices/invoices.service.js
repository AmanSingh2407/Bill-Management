const { v4: uuidv4 } = require('uuid');
const db = require('../../config/db');
const { BadRequestError, ConflictError, NotFoundError } = require('../../shared/errors');
const { getFinancialYearLabel } = require('../../shared/gstin');
const { writeAuditLog } = require('../../shared/audit');
const gstEngine = require('../gst/gst.engine');
const { amountInWordsInr } = require('../../shared/amountInWords');
const { buildSimpleInvoicePdf } = require('../../shared/pdfGenerator');

const DEFAULT_PREFIX_MAP = {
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

function calculatePreliminaryTotals(items = [], options = {}) {
  return gstEngine.calculateInvoice({
    items,
    invoiceType: options.invoiceType || 'GST_TAX_INVOICE',
    isGstEnabled: options.isGstEnabled !== undefined ? options.isGstEnabled : true,
    registrationType: options.registrationType || 'REGULAR',
    supplierStateCode: options.supplierStateCode || null,
    placeOfSupplyState: options.placeOfSupplyState || null,
    customerStateCode: options.customerStateCode || null,
    isInterState: options.isInterState,
    isTaxInclusive: options.isTaxInclusive,
    isReverseCharge: options.isReverseCharge,
    invoiceDiscountType: options.invoiceDiscountType || 'AMOUNT',
    invoiceDiscountValue: options.invoiceDiscountValue || 0,
    invoiceDiscountPaise: options.invoiceDiscountPaise || 0,
    shippingPaise: options.shippingPaise || 0,
    otherChargesPaise: options.otherChargesPaise || 0,
    enableRoundOff: options.enableRoundOff !== undefined ? options.enableRoundOff : true,
  });
}

function formatDocumentNumber({ prefix, financialYear, nextNumber, suffix = '', format = '{PREFIX}/{FY}/{SEQ}' }) {
  const padded = String(nextNumber).padStart(4, '0');
  return String(format || '{PREFIX}/{FY}/{SEQ}')
    .replace('{PREFIX}', prefix || 'INV')
    .replace('{FY}', financialYear || getFinancialYearLabel())
    .replace('{SEQ}', padded)
    .replace('{SUFFIX}', suffix || '');
}

async function allocateNextDocumentNumber(conn, businessId, invoiceType, financialYear) {
  const defaultPrefix = DEFAULT_PREFIX_MAP[invoiceType] || 'INV';
  const [settingsRows] = await conn.execute(
    `SELECT s.invoice_prefix, s.quotation_prefix, s.proforma_prefix, s.credit_note_prefix,
            s.debit_note_prefix, s.challan_prefix, s.receipt_prefix
     FROM business_settings s WHERE s.business_id = ? LIMIT 1`,
    [businessId]
  );
  const s = settingsRows[0] || {};
  const prefixByType = {
    GST_TAX_INVOICE: s.invoice_prefix || defaultPrefix,
    QUOTATION: s.quotation_prefix || defaultPrefix,
    PROFORMA_INVOICE: s.proforma_prefix || defaultPrefix,
    CREDIT_NOTE: s.credit_note_prefix || defaultPrefix,
    DEBIT_NOTE: s.debit_note_prefix || defaultPrefix,
    DELIVERY_CHALLAN: s.challan_prefix || defaultPrefix,
    PAYMENT_RECEIPT: s.receipt_prefix || defaultPrefix,
  };
  const resolvedPrefix = prefixByType[invoiceType] || defaultPrefix;

  const [seqRows] = await conn.execute(
    'SELECT * FROM invoice_sequences WHERE business_id = ? AND invoice_type = ? AND financial_year = ? LIMIT 1 FOR UPDATE',
    [businessId, invoiceType, financialYear]
  );

  let seq = seqRows[0];
  if (!seq) {
    const seqId = uuidv4();
    await conn.execute(
      `INSERT INTO invoice_sequences (id, business_id, invoice_type, financial_year, prefix, next_number, reserved_ranges_json)
       VALUES (?, ?, ?, ?, ?, 1, ?)`,
      [seqId, businessId, invoiceType, financialYear, resolvedPrefix, JSON.stringify([])]
    );
    const [reloaded] = await conn.execute('SELECT * FROM invoice_sequences WHERE id = ?', [seqId]);
    seq = reloaded[0];
  }

  const nextNum = Number(seq.next_number || 1);
  await conn.execute('UPDATE invoice_sequences SET next_number = ? WHERE id = ?', [nextNum + 1, seq.id]);

  return formatDocumentNumber({
    prefix: seq.prefix || resolvedPrefix,
    financialYear,
    nextNumber: nextNum,
    suffix: seq.suffix || '',
    format: seq.number_format || '{PREFIX}/{FY}/{SEQ}',
  });
}

async function writeInvoiceAudit(conn, { businessId, invoiceId, actorUserId, action, details = null }) {
  const runner = conn || db.getPool();
  await runner.execute(
    'INSERT INTO invoice_audit_logs (id, business_id, invoice_id, actor_user_id, action, details_json) VALUES (?, ?, ?, ?, ?, ?)',
    [uuidv4(), businessId, invoiceId, actorUserId || null, action, details ? JSON.stringify(details) : null]
  );
}

function mapInvoiceRow(row, items = [], payments = [], taxes = []) {
  const grandTotal = Number(row.grand_total_paise || 0);
  const paid = Number(row.paid_paise || 0);
  const balance = Number(row.balance_paise || 0);

  let effectiveStatus = row.status;
  if (
    (row.status === 'UNPAID' || row.status === 'PARTIALLY_PAID') &&
    row.due_date &&
    balance > 0 &&
    new Date(row.due_date) < new Date(new Date().toISOString().slice(0, 10))
  ) {
    effectiveStatus = 'OVERDUE';
  }

  return {
    id: row.id,
    businessId: row.business_id,
    customerId: row.customer_id,
    createdBy: row.created_by,
    deviceId: row.device_id,
    referenceInvoiceId: row.reference_invoice_id || null,
    convertedFromId: row.converted_from_id || null,
    invoiceType: row.invoice_type,
    invoiceNumber: row.invoice_number,
    tempLocalNumber: row.temp_local_number,
    financialYear: row.financial_year,
    status: effectiveStatus,
    issueDate: row.issue_date,
    dueDate: row.due_date,
    validityDate: row.validity_date || null,
    placeOfSupplyState: row.place_of_supply_state,
    isInterState: Boolean(row.is_inter_state),
    isReverseCharge: Boolean(row.is_reverse_charge),
    isTaxInclusive: Boolean(row.is_tax_inclusive),
    subtotalPaise: Number(row.subtotal_paise || 0),
    itemDiscountPaise: Number(row.item_discount_paise || 0),
    discountType: row.discount_type || 'AMOUNT',
    discountValue: Number(row.discount_value || row.invoice_discount_paise || 0),
    invoiceDiscountPaise: Number(row.invoice_discount_paise || 0),
    taxablePaise: Number(row.taxable_paise || 0),
    cgstPaise: Number(row.cgst_paise || 0),
    sgstPaise: Number(row.sgst_paise || 0),
    igstPaise: Number(row.igst_paise || 0),
    cessPaise: Number(row.cess_paise || 0),
    shippingPaise: Number(row.shipping_paise || 0),
    otherChargesPaise: Number(row.other_charges_paise || 0),
    roundOffPaise: Number(row.round_off_paise || 0),
    grandTotalPaise: grandTotal,
    paidPaise: paid,
    balancePaise: balance,
    amountInWords: amountInWordsInr(grandTotal),
    notes: row.notes,
    terms: row.terms,
    cancelReason: row.cancel_reason || null,
    creditDebitReason: row.credit_debit_reason || null,
    finalizedAt: row.finalized_at || null,
    cancelledAt: row.cancelled_at || null,
    customerSnapshot:
      typeof row.customer_snapshot_json === 'string'
        ? JSON.parse(row.customer_snapshot_json)
        : row.customer_snapshot_json,
    businessSnapshot:
      typeof row.business_snapshot_json === 'string'
        ? JSON.parse(row.business_snapshot_json)
        : row.business_snapshot_json,
    templateSnapshot:
      typeof row.template_snapshot_json === 'string'
        ? JSON.parse(row.template_snapshot_json)
        : row.template_snapshot_json,
    version: row.version,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
    deletedAt: row.deleted_at,
    taxSummary: taxes.map((t) => ({
      id: t.id,
      hsnSac: t.hsn_sac,
      taxRateBps: Number(t.tax_rate_bps),
      taxablePaise: Number(t.taxable_paise),
      cgstPaise: Number(t.cgst_paise),
      sgstPaise: Number(t.sgst_paise),
      igstPaise: Number(t.igst_paise),
      cessPaise: Number(t.cess_paise || 0),
      totalTaxPaise: Number(t.total_tax_paise),
    })),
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
      discountType: it.discount_type || 'AMOUNT',
      discountValue: Number(it.discount_value || it.discount_paise || 0),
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

async function listInvoices(businessId, {
  status,
  invoiceType,
  customerId,
  fromDate,
  toDate,
  search,
  sort = 'recent',
  limit = 50,
  offset = 0,
} = {}) {
  const params = [businessId];
  let where = 'WHERE business_id = ? AND deleted_at IS NULL';

  if (status && status !== 'ALL' && status !== 'OVERDUE') {
    where += ' AND status = ?';
    params.push(status);
  }
  if (invoiceType && invoiceType !== 'ALL') {
    where += ' AND invoice_type = ?';
    params.push(invoiceType);
  }
  if (customerId) {
    where += ' AND customer_id = ?';
    params.push(customerId);
  }
  if (fromDate) {
    where += ' AND issue_date >= ?';
    params.push(String(fromDate).slice(0, 10));
  }
  if (toDate) {
    where += ' AND issue_date <= ?';
    params.push(String(toDate).slice(0, 10));
  }
  if (search) {
    where += ' AND (invoice_number LIKE ? OR temp_local_number LIKE ? OR notes LIKE ?)';
    const like = `%${search.trim()}%`;
    params.push(like, like, like);
  }

  let orderBy = 'ORDER BY updated_at DESC';
  if (sort === 'amount_desc') orderBy = 'ORDER BY grand_total_paise DESC';
  if (sort === 'amount_asc') orderBy = 'ORDER BY grand_total_paise ASC';
  if (sort === 'date_asc') orderBy = 'ORDER BY issue_date ASC';

  const rows = await db.query(
    `SELECT * FROM invoices ${where} ${orderBy} LIMIT ? OFFSET ?`,
    [...params, Number(limit), Number(offset)]
  );
  if (rows.length === 0) return { items: [], total: 0 };

  const ids = rows.map((r) => r.id);
  const placeholders = ids.map(() => '?').join(',');
  const [items, payments, taxes] = await Promise.all([
    db.query(
      `SELECT * FROM invoice_items WHERE business_id = ? AND invoice_id IN (${placeholders}) ORDER BY line_order ASC`,
      [businessId, ...ids]
    ),
    db.query(
      `SELECT * FROM invoice_payments WHERE business_id = ? AND invoice_id IN (${placeholders}) ORDER BY paid_at DESC`,
      [businessId, ...ids]
    ),
    db.query(
      `SELECT * FROM invoice_taxes WHERE business_id = ? AND invoice_id IN (${placeholders})`,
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
  const taxesByInv = new Map();
  for (const t of taxes) {
    const arr = taxesByInv.get(t.invoice_id) || [];
    arr.push(t);
    taxesByInv.set(t.invoice_id, arr);
  }

  let mapped = rows.map((r) =>
    mapInvoiceRow(r, itemsByInv.get(r.id) || [], paysByInv.get(r.id) || [], taxesByInv.get(r.id) || [])
  );
  if (status === 'OVERDUE') {
    mapped = mapped.filter((inv) => inv.status === 'OVERDUE');
  }

  return { items: mapped, total: mapped.length };
}

async function getInvoiceById(businessId, invoiceId) {
  const rows = await db.query(
    'SELECT * FROM invoices WHERE id = ? AND business_id = ? AND deleted_at IS NULL LIMIT 1',
    [invoiceId, businessId]
  );
  if (!rows[0]) throw new NotFoundError('Invoice not found');
  const [items, payments, taxes] = await Promise.all([
    db.query(
      'SELECT * FROM invoice_items WHERE business_id = ? AND invoice_id = ? ORDER BY line_order ASC',
      [businessId, invoiceId]
    ),
    db.query(
      'SELECT * FROM invoice_payments WHERE business_id = ? AND invoice_id = ? ORDER BY paid_at DESC',
      [businessId, invoiceId]
    ),
    db.query(
      'SELECT * FROM invoice_taxes WHERE business_id = ? AND invoice_id = ?',
      [businessId, invoiceId]
    ),
  ]);
  return mapInvoiceRow(rows[0], items, payments, taxes);
}

async function upsertDraftInvoice(businessId, userId, input, ipAddress = null) {
  const invoiceId = input.id || uuidv4();
  const issueDate = (input.issueDate || new Date().toISOString().slice(0, 10)).slice(0, 10);
  const financialYear = input.financialYear || getFinancialYearLabel(new Date(issueDate));

  const totals = calculatePreliminaryTotals(input.items || [], {
    invoiceType: input.invoiceType || 'GST_TAX_INVOICE',
    isGstEnabled: input.isGstEnabled !== undefined ? input.isGstEnabled : true,
    supplierStateCode: input.businessSnapshot?.stateCode || null,
    placeOfSupplyState: input.placeOfSupplyState || null,
    customerStateCode: input.customerSnapshot?.stateCode || null,
    isInterState: input.isInterState,
    isTaxInclusive: input.isTaxInclusive,
    isReverseCharge: input.isReverseCharge,
    invoiceDiscountType: input.invoiceDiscountType || input.discountType || 'AMOUNT',
    invoiceDiscountValue: input.invoiceDiscountValue ?? input.discountValue ?? 0,
    invoiceDiscountPaise: input.invoiceDiscountPaise || 0,
    shippingPaise: input.shippingPaise || 0,
    otherChargesPaise: input.otherChargesPaise || 0,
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
          totals.placeOfSupplyState || input.placeOfSupplyState || null,
          totals.isInterState ? 1 : 0,
          totals.isReverseCharge ? 1 : 0,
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
          totals.placeOfSupplyState || input.placeOfSupplyState || null,
          totals.isInterState ? 1 : 0,
          totals.isReverseCharge ? 1 : 0,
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
          item.isTaxInclusive ? 1 : 0,
          item.gstRateBps,
          item.taxablePaise,
          item.cgstPaise,
          item.sgstPaise,
          item.igstPaise,
          item.lineTotalPaise,
          item.isCustomItem ? 1 : 0,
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

async function finalizeInvoice(businessId, invoiceId, userId, options = {}, ipAddress = null) {
  await db.withTransaction(async (conn) => {
    const [invRows] = await conn.execute(
      'SELECT * FROM invoices WHERE id = ? AND business_id = ? AND deleted_at IS NULL LIMIT 1 FOR UPDATE',
      [invoiceId, businessId]
    );
    const inv = invRows[0];
    if (!inv) throw new NotFoundError('Invoice not found');
    if (inv.status !== 'DRAFT') {
      throw new ConflictError('Invoice is already finalized or cancelled', { serverSnapshot: inv }, 'ALREADY_FINALIZED');
    }

    const [itemRows] = await conn.execute(
      'SELECT * FROM invoice_items WHERE business_id = ? AND invoice_id = ? ORDER BY line_order ASC',
      [businessId, invoiceId]
    );
    if (itemRows.length === 0) {
      throw new BadRequestError('Cannot finalize an invoice with zero line items');
    }

    const [bizRows] = await conn.execute(
      `SELECT b.*, g.is_gst_enabled, g.gstin, g.state_code AS gst_state, g.registration_type,
              s.invoice_prefix, s.enable_round_off, s.bank_name, s.bank_account_number, s.bank_ifsc, s.upi_id
       FROM businesses b
       LEFT JOIN business_gst_details g ON g.business_id = b.id
       LEFT JOIN business_settings s ON s.business_id = b.id
       WHERE b.id = ? LIMIT 1`,
      [businessId]
    );
    const biz = bizRows[0] || {};

    let custSnap =
      typeof inv.customer_snapshot_json === 'string'
        ? JSON.parse(inv.customer_snapshot_json)
        : inv.customer_snapshot_json;

    if (inv.customer_id && !custSnap) {
      const [custRows] = await conn.execute(
        'SELECT id, name, phone, email, gstin FROM customers WHERE id = ? AND business_id = ? LIMIT 1',
        [inv.customer_id, businessId]
      );
      if (custRows[0]) custSnap = custRows[0];
    }

    const calc = gstEngine.calculateInvoice({
      items: itemRows.map((it) => ({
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
        discountType: it.discount_type || 'AMOUNT',
        discountValue: Number(it.discount_value || it.discount_paise || 0),
        discountPaise: Number(it.discount_paise || 0),
        isTaxInclusive: Boolean(it.is_tax_inclusive),
        gstRateBps: Number(it.tax_rate_bps || 0),
        isCustomItem: Boolean(it.is_custom_item),
      })),
      invoiceType: inv.invoice_type,
      isGstEnabled: Boolean(biz.is_gst_enabled),
      registrationType: biz.registration_type || 'REGULAR',
      supplierStateCode: biz.gst_state || biz.state_code || null,
      placeOfSupplyState: inv.place_of_supply_state,
      customerStateCode: custSnap?.stateCode || null,
      isInterState: Boolean(inv.is_inter_state),
      isTaxInclusive: Boolean(inv.is_tax_inclusive),
      isReverseCharge: Boolean(inv.is_reverse_charge),
      invoiceDiscountType: inv.discount_type || 'AMOUNT',
      invoiceDiscountValue: Number(inv.discount_value || inv.invoice_discount_paise || 0),
      invoiceDiscountPaise: Number(inv.invoice_discount_paise || 0),
      shippingPaise: Number(inv.shipping_paise || 0),
      otherChargesPaise: Number(inv.other_charges_paise || 0),
      enableRoundOff: biz.enable_round_off !== 0,
    });

    const fy = inv.financial_year || getFinancialYearLabel(new Date(inv.issue_date));
    const officialNumber = await allocateNextDocumentNumber(conn, businessId, inv.invoice_type, fy);

    const [sumRows] = await conn.execute(
      `SELECT COALESCE(SUM(CASE WHEN is_refund = 1 THEN -amount_paise ELSE amount_paise END), 0) AS net_paid
       FROM invoice_payments
       WHERE business_id = ? AND invoice_id = ? AND status = 'VERIFIED'`,
      [businessId, invoiceId]
    );
    const paidPaise = Math.max(0, Number(sumRows[0]?.net_paid || 0));
    const balancePaise = Math.max(0, calc.grandTotalPaise - paidPaise);

    let nextStatus = 'UNPAID';
    if (balancePaise === 0 && calc.grandTotalPaise >= 0) {
      nextStatus = paidPaise > 0 || calc.grandTotalPaise === 0 ? 'PAID' : 'UNPAID';
    } else if (paidPaise > 0) {
      nextStatus = 'PARTIALLY_PAID';
    }

    const bizSnap = {
      id: biz.id || businessId,
      name: biz.name || 'Business',
      legalName: biz.legal_name || null,
      gstin: biz.gstin || null,
      stateCode: biz.gst_state || biz.state_code || null,
      addressLine1: biz.address_line1 || null,
      city: biz.city || null,
      stateName: biz.state_name || null,
      pincode: biz.pincode || null,
      phone: biz.phone || null,
      email: biz.email || null,
      bankName: biz.bank_name || null,
      bankAccountNumber: biz.bank_account_number || null,
      bankIfsc: biz.bank_ifsc || null,
      upiId: biz.upi_id || null,
    };

    const templateSnap = options.templateSnapshot || inv.template_snapshot_json || {
      pageSize: 'A4',
      orientation: 'PORTRAIT',
      primaryColor: '#0B2545',
      showBankDetails: true,
      showUpiQr: true,
      showSignature: true,
    };

    await conn.execute(
      `UPDATE invoices SET
         invoice_number = ?, status = ?, place_of_supply_state = ?, is_inter_state = ?,
         subtotal_paise = ?, item_discount_paise = ?, invoice_discount_paise = ?,
         taxable_paise = ?, cgst_paise = ?, sgst_paise = ?, igst_paise = ?, cess_paise = ?,
         shipping_paise = ?, other_charges_paise = ?, round_off_paise = ?,
         grand_total_paise = ?, paid_paise = ?, balance_paise = ?,
         business_snapshot_json = ?, customer_snapshot_json = ?, template_snapshot_json = ?,
         finalized_at = NOW(3), version = version + 1
       WHERE id = ? AND business_id = ?`,
      [
        officialNumber,
        nextStatus,
        calc.placeOfSupplyState,
        calc.isInterState ? 1 : 0,
        calc.subtotalPaise,
        calc.itemDiscountPaise,
        calc.invoiceDiscountPaise,
        calc.taxablePaise,
        calc.cgstPaise,
        calc.sgstPaise,
        calc.igstPaise,
        calc.cessPaise,
        calc.shippingPaise,
        calc.otherChargesPaise,
        calc.roundOffPaise,
        calc.grandTotalPaise,
        paidPaise,
        balancePaise,
        JSON.stringify(bizSnap),
        custSnap ? JSON.stringify(custSnap) : null,
        typeof templateSnap === 'string' ? templateSnap : JSON.stringify(templateSnap),
        invoiceId,
        businessId,
      ]
    );

    await conn.execute('DELETE FROM invoice_taxes WHERE invoice_id = ? AND business_id = ?', [
      invoiceId,
      businessId,
    ]);
    for (const taxRow of calc.taxSummary) {
      await conn.execute(
        `INSERT INTO invoice_taxes (id, business_id, invoice_id, hsn_sac, tax_rate_bps, taxable_paise, cgst_paise, sgst_paise, igst_paise, cess_paise, total_tax_paise)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          uuidv4(),
          businessId,
          invoiceId,
          taxRow.hsnSac,
          taxRow.taxRateBps,
          taxRow.taxablePaise,
          taxRow.cgstPaise,
          taxRow.sgstPaise,
          taxRow.igstPaise,
          taxRow.cessPaise,
          taxRow.totalTaxPaise,
        ]
      );
    }

    // Deduct stock for tracked goods on billable invoices (non-quotation/proforma)
    const nonStockTypes = new Set(['QUOTATION', 'PROFORMA_INVOICE', 'CREDIT_NOTE']);
    if (!nonStockTypes.has(inv.invoice_type)) {
      for (const item of calc.items) {
        if (item.productId) {
          await conn.execute(
            'UPDATE products SET stock_qty = stock_qty - ?, version = version + 1 WHERE id = ? AND business_id = ? AND track_inventory = 1',
            [item.quantity, item.productId, businessId]
          );
        }
      }
    }

    // Post customer ledger balance for billable tax/non-GST/debit documents
    if (inv.customer_id && !new Set(['QUOTATION', 'PROFORMA_INVOICE', 'DELIVERY_CHALLAN']).has(inv.invoice_type)) {
      const isCredit = inv.invoice_type === 'CREDIT_NOTE';
      const debit = isCredit ? 0 : calc.grandTotalPaise;
      const credit = isCredit ? calc.grandTotalPaise : 0;
      const delta = debit - credit;

      await conn.execute(
        'UPDATE customers SET current_balance_paise = current_balance_paise + ?, version = version + 1 WHERE id = ? AND business_id = ?',
        [delta, inv.customer_id, businessId]
      );
      const [balRows] = await conn.execute(
        'SELECT current_balance_paise FROM customers WHERE id = ? AND business_id = ? LIMIT 1',
        [inv.customer_id, businessId]
      );
      const runningBal = Number(balRows[0]?.current_balance_paise || 0);
      await conn.execute(
        `INSERT INTO customer_ledger (id, business_id, customer_id, entry_type, reference_id, reference_number, description, debit_paise, credit_paise, running_balance_paise)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          uuidv4(),
          businessId,
          inv.customer_id,
          isCredit ? 'CREDIT_NOTE' : inv.invoice_type === 'DEBIT_NOTE' ? 'DEBIT_NOTE' : 'INVOICE',
          invoiceId,
          officialNumber,
          `${inv.invoice_type.replace(/_/g, ' ')} ${officialNumber}`,
          debit,
          credit,
          runningBal,
        ]
      );
    }

    await writeInvoiceAudit(conn, {
      businessId,
      invoiceId,
      actorUserId: userId,
      action: 'FINALIZED',
      details: { invoiceNumber: officialNumber, grandTotalPaise: calc.grandTotalPaise },
    });
  });

  await writeAuditLog(null, {
    businessId,
    actorUserId: userId,
    action: 'INVOICE_FINALIZED',
    entityType: 'invoice',
    entityId: invoiceId,
    ipAddress,
  });

  return getInvoiceById(businessId, invoiceId);
}

async function cancelInvoice(businessId, invoiceId, userId, reason = 'Cancelled by user', ipAddress = null) {
  await db.withTransaction(async (conn) => {
    const [rows] = await conn.execute(
      'SELECT * FROM invoices WHERE id = ? AND business_id = ? AND deleted_at IS NULL LIMIT 1 FOR UPDATE',
      [invoiceId, businessId]
    );
    const inv = rows[0];
    if (!inv) throw new NotFoundError('Invoice not found');
    if (inv.status === 'DRAFT') {
      throw new BadRequestError('Draft invoices should be deleted instead of cancelled');
    }
    if (inv.status === 'CANCELLED') {
      throw new ConflictError('Invoice is already cancelled', { serverSnapshot: inv }, 'ALREADY_CANCELLED');
    }

    await conn.execute(
      "UPDATE invoices SET status = 'CANCELLED', cancelled_at = NOW(3), cancel_reason = ?, balance_paise = 0, version = version + 1 WHERE id = ? AND business_id = ?",
      [reason, invoiceId, businessId]
    );

    // Reverse tracked inventory
    const [items] = await conn.execute(
      'SELECT product_id, quantity FROM invoice_items WHERE business_id = ? AND invoice_id = ?',
      [businessId, invoiceId]
    );
    for (const item of items) {
      if (item.product_id) {
        await conn.execute(
          'UPDATE products SET stock_qty = stock_qty + ?, version = version + 1 WHERE id = ? AND business_id = ? AND track_inventory = 1',
          [Number(item.quantity), item.product_id, businessId]
        );
      }
    }

    if (inv.customer_id && Number(inv.grand_total_paise || 0) > 0) {
      const credit = Number(inv.grand_total_paise);
      await conn.execute(
        'UPDATE customers SET current_balance_paise = current_balance_paise - ?, version = version + 1 WHERE id = ? AND business_id = ?',
        [credit, inv.customer_id, businessId]
      );
      await conn.execute(
        `INSERT INTO customer_ledger (id, business_id, customer_id, entry_type, reference_id, reference_number, description, debit_paise, credit_paise, running_balance_paise)
         VALUES (?, ?, ?, 'ADJUSTMENT', ?, ?, ?, 0, ?, 0)`,
        [uuidv4(), businessId, inv.customer_id, invoiceId, inv.invoice_number, `Cancelled ${inv.invoice_number}: ${reason}`, credit]
      );
    }

    await writeInvoiceAudit(conn, {
      businessId,
      invoiceId,
      actorUserId: userId,
      action: 'CANCELLED',
      details: { reason },
    });
  });

  await writeAuditLog(null, {
    businessId,
    actorUserId: userId,
    action: 'INVOICE_CANCELLED',
    entityType: 'invoice',
    entityId: invoiceId,
    ipAddress,
  });

  return getInvoiceById(businessId, invoiceId);
}

async function createLinkedNote(businessId, originalInvoiceId, userId, noteType, input, ipAddress = null) {
  const original = await getInvoiceById(businessId, originalInvoiceId);
  if (original.status === 'DRAFT' || original.status === 'CANCELLED') {
    throw new BadRequestError(`Cannot issue ${noteType} against a ${original.status} invoice`);
  }

  const noteInvoiceId = uuidv4();
  const noteTableId = uuidv4();
  const issueDate = (input.issueDate || new Date().toISOString().slice(0, 10)).slice(0, 10);
  const fy = getFinancialYearLabel(new Date(issueDate));
  const calc = gstEngine.calculateInvoice({
    items: input.items && input.items.length > 0 ? input.items : original.items,
    invoiceType: noteType,
    isGstEnabled: true,
    isInterState: original.isInterState,
    placeOfSupplyState: original.placeOfSupplyState,
  });

  await db.withTransaction(async (conn) => {
    const noteNumber = await allocateNextDocumentNumber(conn, businessId, noteType, fy);
    await conn.execute(
      `INSERT INTO invoices (
         id, business_id, customer_id, created_by, device_id, invoice_type,
         invoice_number, temp_local_number, financial_year, status, issue_date, due_date,
         place_of_supply_state, is_inter_state, is_reverse_charge, is_tax_inclusive,
         subtotal_paise, item_discount_paise, invoice_discount_paise, taxable_paise,
         cgst_paise, sgst_paise, igst_paise, shipping_paise, other_charges_paise,
         round_off_paise, grand_total_paise, paid_paise, balance_paise,
         notes, terms, customer_snapshot_json, business_snapshot_json
       ) VALUES (?, ?, ?, ?, NULL, ?, ?, ?, ?, 'UNPAID', ?, NULL, ?, ?, 0, 0, ?, ?, ?, ?, ?, ?, ?, 0, 0, ?, ?, 0, ?, ?, ?, ?, ?)`,
      [
        noteInvoiceId,
        businessId,
        original.customerId || null,
        userId,
        noteType,
        noteNumber,
        noteNumber,
        fy,
        issueDate,
        calc.placeOfSupplyState,
        calc.isInterState ? 1 : 0,
        calc.subtotalPaise,
        calc.itemDiscountPaise,
        calc.invoiceDiscountPaise,
        calc.taxablePaise,
        calc.cgstPaise,
        calc.sgstPaise,
        calc.igstPaise,
        calc.roundOffPaise,
        calc.grandTotalPaise,
        calc.grandTotalPaise,
        input.notes || null,
        original.terms || null,
        original.customerSnapshot ? JSON.stringify(original.customerSnapshot) : null,
        original.businessSnapshot ? JSON.stringify(original.businessSnapshot) : null,
      ]
    );
    await conn.execute(
      'UPDATE invoices SET reference_invoice_id = ?, credit_debit_reason = ?, finalized_at = NOW(3) WHERE id = ?',
      [originalInvoiceId, input.reason || 'Adjustment', noteInvoiceId]
    );

    for (const item of calc.items) {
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
          noteInvoiceId,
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
          item.isTaxInclusive ? 1 : 0,
          item.gstRateBps,
          item.taxablePaise,
          item.cgstPaise,
          item.sgstPaise,
          item.igstPaise,
          item.lineTotalPaise,
          item.isCustomItem ? 1 : 0,
        ]
      );
    }

    const table = noteType === 'CREDIT_NOTE' ? 'credit_notes' : 'debit_notes';
    const itemsTable = noteType === 'CREDIT_NOTE' ? 'credit_note_items' : 'debit_note_items';
    const fkCol = noteType === 'CREDIT_NOTE' ? 'credit_note_id' : 'debit_note_id';

    await conn.execute(
      `INSERT INTO ${table} (id, business_id, original_invoice_id, invoice_record_id, note_number, reason, grand_total_paise, created_by)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [noteTableId, businessId, originalInvoiceId, noteInvoiceId, noteNumber, input.reason || 'Adjustment', calc.grandTotalPaise, userId]
    );
    for (const item of calc.items) {
      await conn.execute(
        `INSERT INTO ${itemsTable} (id, ${fkCol}, item_name, quantity, unit_price_paise, tax_rate_bps, line_total_paise)
         VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [uuidv4(), noteTableId, item.itemName, item.quantity, item.unitPricePaise, item.gstRateBps, item.lineTotalPaise]
      );
    }

    await writeInvoiceAudit(conn, {
      businessId,
      invoiceId: originalInvoiceId,
      actorUserId: userId,
      action: `${noteType}_ISSUED`,
      details: { noteInvoiceId, noteNumber, amountPaise: calc.grandTotalPaise, reason: input.reason },
    });
  });

  await writeAuditLog(null, {
    businessId,
    actorUserId: userId,
    action: `${noteType}_CREATED`,
    entityType: 'invoice',
    entityId: noteInvoiceId,
    ipAddress,
  });

  return getInvoiceById(businessId, noteInvoiceId);
}

async function createQuotation(businessId, userId, input, ipAddress = null) {
  const qtnType = input.invoiceType === 'PROFORMA_INVOICE' ? 'PROFORMA_INVOICE' : 'QUOTATION';
  const draft = await upsertDraftInvoice(businessId, userId, { ...input, invoiceType: qtnType }, ipAddress);
  const fy = draft.financialYear || getFinancialYearLabel();

  await db.withTransaction(async (conn) => {
    const qtnNumber = await allocateNextDocumentNumber(conn, businessId, qtnType, fy);
    await conn.execute(
      'UPDATE invoices SET invoice_number = ?, validity_date = ? WHERE id = ? AND business_id = ?',
      [qtnNumber, input.validityDate || null, draft.id, businessId]
    );
    const qId = uuidv4();
    await conn.execute(
      'INSERT INTO quotations (id, business_id, invoice_record_id, quotation_number, validity_date, status, grand_total_paise) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [qId, businessId, draft.id, qtnNumber, input.validityDate || null, 'OPEN', draft.grandTotalPaise]
    );
    for (const item of draft.items) {
      await conn.execute(
        'INSERT INTO quotation_items (id, quotation_id, item_name, quantity, unit_price_paise, tax_rate_bps, line_total_paise) VALUES (?, ?, ?, ?, ?, ?, ?)',
        [uuidv4(), qId, item.itemName, item.quantity, item.unitPricePaise, item.gstRateBps, item.lineTotalPaise]
      );
    }
  });

  return getInvoiceById(businessId, draft.id);
}

async function listQuotations(businessId) {
  const res = await listInvoices(businessId, { limit: 100 });
  return res.items.filter(
    (inv) => inv.invoiceType === 'QUOTATION' || inv.invoiceType === 'PROFORMA_INVOICE'
  );
}

async function convertQuotationToInvoice(businessId, quotationId, userId, options = {}, ipAddress = null) {
  const source = await getInvoiceById(businessId, quotationId);
  if (source.invoiceType !== 'QUOTATION' && source.invoiceType !== 'PROFORMA_INVOICE') {
    throw new BadRequestError('Only Quotations or Proforma Invoices can be converted to an Invoice');
  }

  const targetType = options.targetInvoiceType || 'GST_TAX_INVOICE';
  const converted = await upsertDraftInvoice(
    businessId,
    userId,
    {
      customerId: source.customerId,
      invoiceType: targetType,
      placeOfSupplyState: source.placeOfSupplyState,
      isInterState: source.isInterState,
      isReverseCharge: source.isReverseCharge,
      isTaxInclusive: source.isTaxInclusive,
      invoiceDiscountPaise: source.invoiceDiscountPaise,
      shippingPaise: source.shippingPaise,
      otherChargesPaise: source.otherChargesPaise,
      notes: source.notes,
      terms: source.terms,
      customerSnapshot: source.customerSnapshot,
      businessSnapshot: source.businessSnapshot,
      items: source.items,
    },
    ipAddress
  );

  await db.query(
    'UPDATE invoices SET converted_from_id = ? WHERE id = ? AND business_id = ?',
    [quotationId, converted.id, businessId]
  );
  await db.query(
    "UPDATE quotations SET status = 'CONVERTED', converted_invoice_id = ? WHERE invoice_record_id = ? AND business_id = ?",
    [converted.id, quotationId, businessId]
  );

  if (options.finalizeImmediately) {
    return finalizeInvoice(businessId, converted.id, userId, {}, ipAddress);
  }
  return getInvoiceById(businessId, converted.id);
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
    if (dupRows[0]) return;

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

async function listInvoicePayments(businessId, invoiceId) {
  await getInvoiceById(businessId, invoiceId);
  return db.query(
    'SELECT * FROM invoice_payments WHERE business_id = ? AND invoice_id = ? ORDER BY paid_at DESC',
    [businessId, invoiceId]
  );
}

async function generateInvoicePdfBuffer(businessId, invoiceId) {
  const invoice = await getInvoiceById(businessId, invoiceId);
  return {
    filename: `${(invoice.invoiceNumber || invoice.tempLocalNumber).replace(/[^A-Za-z0-9\-_]/g, '_')}.pdf`,
    buffer: buildSimpleInvoicePdf(invoice),
    invoice,
  };
}

async function reserveSequenceRange(businessId, deviceId, {
  invoiceType = 'GST_TAX_INVOICE',
  blockSize = 25,
} = {}) {
  const fy = getFinancialYearLabel(new Date());
  const defaultPrefix = DEFAULT_PREFIX_MAP[invoiceType] || 'INV';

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
  allocateNextDocumentNumber,
  listInvoices,
  getInvoiceById,
  upsertDraftInvoice,
  finalizeInvoice,
  cancelInvoice,
  createLinkedNote,
  createQuotation,
  listQuotations,
  convertQuotationToInvoice,
  deleteDraftInvoice,
  recordPayment,
  listInvoicePayments,
  generateInvoicePdfBuffer,
  reserveSequenceRange,
};
