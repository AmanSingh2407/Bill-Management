const { amountInWordsInr } = require('./amountInWords');

function escapePdfText(str) {
  return String(str || '')
    .replace(/[^\x20-\x7E]/g, ' ')
    .replace(/\\/g, '\\\\')
    .replace(/\(/g, '\\(')
    .replace(/\)/g, '\\)');
}

function formatInr(paise) {
  const val = (Number(paise || 0) / 100).toFixed(2);
  return `Rs. ${val}`;
}

/**
 * Generates a valid, self-contained single/multi-line %PDF-1.4 binary buffer
 * for backend GET /api/v1/invoices/:id/pdf without native Chromium/binary deps.
 */
function resolveMediaBox(tpl = {}) {
  const size = String(tpl.pageSize || 'A4').toUpperCase();
  let w = 595;
  let h = 842;
  if (size === 'A5') {
    w = 420;
    h = 595;
  } else if (size === 'THERMAL_80MM') {
    w = 227;
    h = 620;
  } else if (size === 'THERMAL_58MM') {
    w = 164;
    h = 580;
  } else if (size === 'CUSTOM' && tpl.customWidthMm && tpl.customHeightMm) {
    w = Math.round(Number(tpl.customWidthMm) * 2.83465);
    h = Math.round(Number(tpl.customHeightMm) * 2.83465);
  }
  if (String(tpl.orientation || 'PORTRAIT').toUpperCase() === 'LANDSCAPE' && !size.startsWith('THERMAL')) {
    return `[0 0 ${h} ${w}]`;
  }
  return `[0 0 ${w} ${h}]`;
}

function buildSimpleInvoicePdf(invoice, templateConfig = null) {
  const tpl = templateConfig || invoice.templateSnapshot || {};
  const lines = [];
  const biz = invoice.businessSnapshot || {};
  const cust = invoice.customerSnapshot || {};

  lines.push(`${biz.name || 'SmartBill Pro Enterprise'}`);
  if (tpl.showGstin !== false && biz.gstin) lines.push(`GSTIN: ${biz.gstin}`);
  if (biz.city) lines.push(`Location: ${biz.city}`);
  if (tpl.name) lines.push(`Template: ${tpl.name}`);
  lines.push('------------------------------------------------------------');
  lines.push(`${String(invoice.invoiceType || 'INVOICE').replace(/_/g, ' ')}  |  No: ${invoice.invoiceNumber || invoice.tempLocalNumber}`);
  lines.push(`Date: ${String(invoice.issueDate || '').slice(0, 10)}  |  Status: ${invoice.status}`);
  if (invoice.placeOfSupplyState) lines.push(`Place of Supply: State ${invoice.placeOfSupplyState}`);
  lines.push(`Bill To: ${cust.name || 'Walk-in Customer'}${cust.gstin ? ` (GSTIN: ${cust.gstin})` : ''}`);
  lines.push('------------------------------------------------------------');

  for (const it of invoice.items || []) {
    lines.push(
      `${it.itemName} | Qty ${it.quantity} ${it.unitCode || ''} x ${formatInr(it.unitPricePaise)} | Tax ${(it.gstRateBps / 100).toFixed(1)}% = ${formatInr(it.lineTotalPaise)}`
    );
  }

  lines.push('------------------------------------------------------------');
  lines.push(`Subtotal: ${formatInr(invoice.subtotalPaise)}`);
  if ((invoice.itemDiscountPaise || 0) + (invoice.invoiceDiscountPaise || 0) > 0) {
    lines.push(`Discounts: -${formatInr((invoice.itemDiscountPaise || 0) + (invoice.invoiceDiscountPaise || 0))}`);
  }
  lines.push(`Taxable Value: ${formatInr(invoice.taxablePaise)}`);
  if (invoice.isInterState && invoice.igstPaise > 0) {
    lines.push(`IGST: ${formatInr(invoice.igstPaise)}`);
  } else {
    if (invoice.cgstPaise > 0) lines.push(`CGST: ${formatInr(invoice.cgstPaise)}`);
    if (invoice.sgstPaise > 0) lines.push(`SGST: ${formatInr(invoice.sgstPaise)}`);
  }
  lines.push(`Grand Total: ${formatInr(invoice.grandTotalPaise)}`);
  lines.push(`Paid: ${formatInr(invoice.paidPaise)}  |  Balance: ${formatInr(invoice.balancePaise)}`);
  lines.push(`Amount in Words: ${amountInWordsInr(invoice.grandTotalPaise)}`);
  if (invoice.notes) lines.push(`Notes: ${invoice.notes}`);
  if (tpl.footerText) lines.push(`${tpl.footerText}`);

  const mediaBox = resolveMediaBox(tpl);
  const startY = mediaBox.includes(' 595]') ? 540 : 780;
  const streamOps = ['BT', '/F1 10 Tf', `40 ${startY} Td`, '14 TL'];
  lines.forEach((line, idx) => {
    const cmd = idx === 0 ? `(${escapePdfText(line)}) Tj` : `T* (${escapePdfText(line)}) Tj`;
    streamOps.push(cmd);
  });
  streamOps.push('ET');
  const streamContent = streamOps.join('\n');

  const objects = [
    '1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj\n',
    '2 0 obj << /Type /Pages /Kids [3 0 R] /Count 1 >> endobj\n',
    `3 0 obj << /Type /Page /Parent 2 0 R /MediaBox ${mediaBox} /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >> endobj\n`,
    `4 0 obj << /Length ${Buffer.byteLength(streamContent, 'utf8')} >>\nstream\n${streamContent}\nendstream\nendobj\n`,
    '5 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica >> endobj\n',
  ];

  let body = '%PDF-1.4\n';
  const offsets = [0];
  for (const obj of objects) {
    offsets.push(Buffer.byteLength(body, 'utf8'));
    body += obj;
  }
  const xrefStart = Buffer.byteLength(body, 'utf8');
  body += `xref\n0 ${objects.length + 1}\n0000000000 65535 f \n`;
  for (let i = 1; i <= objects.length; i += 1) {
    body += `${String(offsets[i]).padStart(10, '0')} 00000 n \n`;
  }
  body += `trailer << /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n${xrefStart}\n%%EOF\n`;

  return Buffer.from(body, 'utf8');
}

module.exports = { buildSimpleInvoicePdf };
