const express = require('express');
const db = require('../../config/db');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const { PERMISSIONS } = require('../../shared/permissions');
const { toCsv } = require('../../shared/csv');

const router = express.Router();
router.use(authJwt, tenantGuard, requirePermission(PERMISSIONS.REPORTS_FINANCIAL));

function buildDateFilter(fromDate, toDate, column) {
  const clauses = [];
  const params = [];
  if (fromDate) {
    clauses.push(`${column} >= ?`);
    params.push(String(fromDate).slice(0, 10));
  }
  if (toDate) {
    clauses.push(`${column} <= ?`);
    params.push(String(toDate).slice(0, 10));
  }
  return { sql: clauses.length ? ` AND ${clauses.join(' AND ')}` : '', params };
}

router.get('/sales', async (req, res, next) => {
  try {
    const bizId = req.tenant.businessId;
    const { fromDate, toDate } = req.query;
    const df = buildDateFilter(fromDate, toDate, 'issue_date');

    const [summaryRows, dailyRows, topProducts, byCustomer] = await Promise.all([
      db.query(
        `SELECT COUNT(*) AS invoice_count,
                COALESCE(SUM(taxable_paise), 0) AS taxable_paise,
                COALESCE(SUM(cgst_paise + sgst_paise + igst_paise), 0) AS tax_paise,
                COALESCE(SUM(grand_total_paise), 0) AS sales_paise,
                COALESCE(SUM(paid_paise), 0) AS collected_paise,
                COALESCE(SUM(balance_paise), 0) AS outstanding_paise
         FROM invoices
         WHERE business_id = ? AND deleted_at IS NULL AND status NOT IN ('DRAFT', 'CANCELLED')
           AND invoice_type IN ('GST_TAX_INVOICE', 'BILL_OF_SUPPLY', 'NON_GST_INVOICE', 'DEBIT_NOTE') ${df.sql}`,
        [bizId, ...df.params]
      ),
      db.query(
        `SELECT DATE_FORMAT(issue_date, '%Y-%m-%d') AS day,
                COUNT(*) AS invoices,
                COALESCE(SUM(grand_total_paise), 0) AS sales_paise
         FROM invoices
         WHERE business_id = ? AND deleted_at IS NULL AND status NOT IN ('DRAFT', 'CANCELLED') ${df.sql}
         GROUP BY DATE_FORMAT(issue_date, '%Y-%m-%d')
         ORDER BY day DESC LIMIT 31`,
        [bizId, ...df.params]
      ),
      db.query(
        `SELECT ii.item_name,
                SUM(ii.quantity) AS total_qty,
                COALESCE(SUM(ii.line_total_paise), 0) AS total_paise
         FROM invoice_items ii
         INNER JOIN invoices i ON i.id = ii.invoice_id
         WHERE i.business_id = ? AND i.deleted_at IS NULL AND i.status NOT IN ('DRAFT', 'CANCELLED') ${df.sql.replace(/issue_date/g, 'i.issue_date')}
         GROUP BY ii.item_name
         ORDER BY total_paise DESC LIMIT 15`,
        [bizId, ...df.params]
      ),
      db.query(
        `SELECT c.id, c.name, COUNT(i.id) AS invoice_count,
                COALESCE(SUM(i.grand_total_paise), 0) AS total_paise,
                COALESCE(SUM(i.balance_paise), 0) AS outstanding_paise
         FROM invoices i
         LEFT JOIN customers c ON c.id = i.customer_id
         WHERE i.business_id = ? AND i.deleted_at IS NULL AND i.status NOT IN ('DRAFT', 'CANCELLED') ${df.sql.replace(/issue_date/g, 'i.issue_date')}
         GROUP BY c.id, c.name
         ORDER BY total_paise DESC LIMIT 25`,
        [bizId, ...df.params]
      ),
    ]);

    const s = summaryRows[0] || {};
    res.json({
      success: true,
      data: {
        summary: {
          invoiceCount: Number(s.invoice_count || 0),
          taxablePaise: Number(s.taxable_paise || 0),
          taxPaise: Number(s.tax_paise || 0),
          salesPaise: Number(s.sales_paise || 0),
          collectedPaise: Number(s.collected_paise || 0),
          outstandingPaise: Number(s.outstanding_paise || 0),
        },
        dailySeries: dailyRows.map((d) => ({
          day: d.day,
          invoices: Number(d.invoices),
          salesPaise: Number(d.sales_paise),
        })),
        topProducts: topProducts.map((p) => ({
          itemName: p.item_name,
          totalQty: Number(p.total_qty),
          totalPaise: Number(p.total_paise),
        })),
        byCustomer: byCustomer.map((c) => ({
          customerId: c.id,
          name: c.name || 'Walk-in Customer',
          invoiceCount: Number(c.invoice_count),
          totalPaise: Number(c.total_paise),
          outstandingPaise: Number(c.outstanding_paise),
        })),
      },
    });
  } catch (err) {
    next(err);
  }
});

router.get('/gst', async (req, res, next) => {
  try {
    const bizId = req.tenant.businessId;
    const { fromDate, toDate, format } = req.query;
    const df = buildDateFilter(fromDate, toDate, 'i.issue_date');

    const [slabRows, hsnRows] = await Promise.all([
      db.query(
        `SELECT it.tax_rate_bps,
                COALESCE(SUM(it.taxable_paise), 0) AS taxable_paise,
                COALESCE(SUM(it.cgst_paise), 0) AS cgst_paise,
                COALESCE(SUM(it.sgst_paise), 0) AS sgst_paise,
                COALESCE(SUM(it.igst_paise), 0) AS igst_paise,
                COALESCE(SUM(it.total_tax_paise), 0) AS total_tax_paise
         FROM invoice_taxes it
         INNER JOIN invoices i ON i.id = it.invoice_id
         WHERE i.business_id = ? AND i.deleted_at IS NULL AND i.status NOT IN ('DRAFT', 'CANCELLED') ${df.sql}
         GROUP BY it.tax_rate_bps
         ORDER BY it.tax_rate_bps ASC`,
        [bizId, ...df.params]
      ),
      db.query(
        `SELECT COALESCE(it.hsn_sac, 'UNCLASSIFIED') AS hsn_sac,
                it.tax_rate_bps,
                COALESCE(SUM(it.taxable_paise), 0) AS taxable_paise,
                COALESCE(SUM(it.cgst_paise), 0) AS cgst_paise,
                COALESCE(SUM(it.sgst_paise), 0) AS sgst_paise,
                COALESCE(SUM(it.igst_paise), 0) AS igst_paise
         FROM invoice_taxes it
         INNER JOIN invoices i ON i.id = it.invoice_id
         WHERE i.business_id = ? AND i.deleted_at IS NULL AND i.status NOT IN ('DRAFT', 'CANCELLED') ${df.sql}
         GROUP BY COALESCE(it.hsn_sac, 'UNCLASSIFIED'), it.tax_rate_bps`,
        [bizId, ...df.params]
      ),
    ]);

    if (format === 'csv') {
      const csvStr = toCsv(
        ['HSN_SAC', 'Rate_Pct', 'Taxable_INR', 'CGST_INR', 'SGST_INR', 'IGST_INR'],
        hsnRows.map((r) => [
          r.hsn_sac,
          (Number(r.tax_rate_bps) / 100).toFixed(2),
          (Number(r.taxable_paise) / 100).toFixed(2),
          (Number(r.cgst_paise) / 100).toFixed(2),
          (Number(r.sgst_paise) / 100).toFixed(2),
          (Number(r.igst_paise) / 100).toFixed(2),
        ])
      );
      res.setHeader('Content-Type', 'text/csv');
      res.setHeader('Content-Disposition', 'attachment; filename="gst-summary.csv"');
      return res.send(csvStr);
    }

    res.json({
      success: true,
      data: {
        slabs: slabRows.map((r) => ({
          rateBps: Number(r.tax_rate_bps),
          taxablePaise: Number(r.taxable_paise),
          cgstPaise: Number(r.cgst_paise),
          sgstPaise: Number(r.sgst_paise),
          igstPaise: Number(r.igst_paise),
          totalTaxPaise: Number(r.total_tax_paise),
        })),
        hsnSummary: hsnRows.map((r) => ({
          hsnSac: r.hsn_sac,
          rateBps: Number(r.tax_rate_bps),
          taxablePaise: Number(r.taxable_paise),
          cgstPaise: Number(r.cgst_paise),
          sgstPaise: Number(r.sgst_paise),
          igstPaise: Number(r.igst_paise),
        })),
      },
    });
  } catch (err) {
    next(err);
  }
});

router.get('/financial', async (req, res, next) => {
  try {
    const bizId = req.tenant.businessId;
    const { fromDate, toDate } = req.query;
    const dfInv = buildDateFilter(fromDate, toDate, 'issue_date');
    const dfExp = buildDateFilter(fromDate, toDate, 'expense_date');
    const dfPay = buildDateFilter(fromDate, toDate, 'paid_at');

    const [revRows, expRows, payModes] = await Promise.all([
      db.query(
        `SELECT COALESCE(SUM(grand_total_paise), 0) AS revenue_paise,
                COALESCE(SUM(balance_paise), 0) AS receivables_paise
         FROM invoices
         WHERE business_id = ? AND deleted_at IS NULL AND status NOT IN ('DRAFT', 'CANCELLED')
           AND invoice_type IN ('GST_TAX_INVOICE', 'BILL_OF_SUPPLY', 'NON_GST_INVOICE') ${dfInv.sql}`,
        [bizId, ...dfInv.params]
      ),
      db.query(
        `SELECT COALESCE(SUM(amount_paise), 0) AS expenses_paise
         FROM expenses WHERE business_id = ? AND deleted_at IS NULL ${dfExp.sql}`,
        [bizId, ...dfExp.params]
      ),
      db.query(
        `SELECT mode, COALESCE(SUM(CASE WHEN is_refund = 1 THEN -amount_paise ELSE amount_paise END), 0) AS total_paise
         FROM invoice_payments
         WHERE business_id = ? AND status = 'VERIFIED' ${dfPay.sql}
         GROUP BY mode`,
        [bizId, ...dfPay.params]
      ),
    ]);

    const revenuePaise = Number(revRows[0]?.revenue_paise || 0);
    const receivablesPaise = Number(revRows[0]?.receivables_paise || 0);
    const expensesPaise = Number(expRows[0]?.expenses_paise || 0);
    res.json({
      success: true,
      data: {
        revenuePaise,
        receivablesPaise,
        expensesPaise,
        estimatedNetOperatingPaise: revenuePaise - expensesPaise,
        isAuditedStatement: false,
        paymentBreakdown: payModes.map((m) => ({ mode: m.mode, totalPaise: Number(m.total_paise) })),
      },
    });
  } catch (err) {
    next(err);
  }
});

router.get('/inventory', async (req, res, next) => {
  try {
    const bizId = req.tenant.businessId;
    const rows = await db.query(
      `SELECT id, name, sku, stock_qty, min_stock_alert, purchase_price_paise, selling_price_paise
       FROM products WHERE business_id = ? AND deleted_at IS NULL AND item_type = 'PRODUCT' AND track_inventory = 1`,
      [bizId]
    );
    let valuationCostPaise = 0;
    let valuationRetailPaise = 0;
    let lowStockCount = 0;
    let outOfStockCount = 0;
    for (const r of rows) {
      const qty = Number(r.stock_qty || 0);
      valuationCostPaise += Math.round(qty * Number(r.purchase_price_paise || 0));
      valuationRetailPaise += Math.round(qty * Number(r.selling_price_paise || 0));
      if (qty <= 0) outOfStockCount++;
      else if (qty <= Number(r.min_stock_alert || 0)) lowStockCount++;
    }
    res.json({
      success: true,
      data: {
        trackedProducts: rows.length,
        valuationCostPaise,
        valuationRetailPaise,
        lowStockCount,
        outOfStockCount,
      },
    });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
