const { v4: uuidv4 } = require('uuid');

/**
 * Shared integer-paise GST calculation engine.
 * Never uses JavaScript floats for currency totals or GST splits.
 */
function roundHalfUp(numerator, denominator) {
  if (denominator === 0n) return 0n;
  const neg = (numerator < 0n) !== (denominator < 0n);
  const absNum = numerator < 0n ? -numerator : numerator;
  const absDen = denominator < 0n ? -denominator : denominator;
  const q = (absNum + absDen / 2n) / absDen;
  return neg ? -q : q;
}

function scaleQuantityMillis(quantity) {
  const str = String(quantity ?? 1).trim();
  if (!str || Number.isNaN(Number(str))) return 1000n;
  const [intPartRaw, fracRaw = ''] = str.split('.');
  const intPart = BigInt(intPartRaw || '0');
  const fracPadded = `${fracRaw}000`.slice(0, 3);
  const fracPart = BigInt(fracPadded);
  return intPart * 1000n + fracPart;
}

function determineSupplyTreatment({
  invoiceType = 'GST_TAX_INVOICE',
  isGstEnabled = true,
  registrationType = 'REGULAR',
  supplierStateCode = null,
  placeOfSupplyState = null,
  customerStateCode = null,
  isInterStateOverride = null,
  isSez = false,
} = {}) {
  const nonGstDocTypes = new Set(['BILL_OF_SUPPLY', 'NON_GST_INVOICE', 'DELIVERY_CHALLAN', 'PAYMENT_RECEIPT']);
  const regType = String(registrationType || 'REGULAR').toUpperCase();
  const isTaxableDocument =
    Boolean(isGstEnabled) &&
    regType !== 'UNREGISTERED' &&
    regType !== 'COMPOSITION' &&
    !nonGstDocTypes.has(invoiceType);

  const posState = (placeOfSupplyState || customerStateCode || supplierStateCode || '').trim().toUpperCase() || null;
  const supState = (supplierStateCode || '').trim().toUpperCase() || null;

  let isInterState = false;
  if (typeof isInterStateOverride === 'boolean') {
    isInterState = isInterStateOverride;
  } else if (isSez) {
    isInterState = true;
  } else if (supState && posState) {
    isInterState = supState !== posState;
  }

  return {
    isTaxableDocument,
    isInterState,
    placeOfSupplyState: posState,
  };
}

function calculateInvoice(input = {}) {
  const {
    items = [],
    invoiceType = 'GST_TAX_INVOICE',
    isGstEnabled = true,
    registrationType = 'REGULAR',
    supplierStateCode = null,
    placeOfSupplyState = null,
    customerStateCode = null,
    isInterState = null,
    isTaxInclusive = false,
    isReverseCharge = false,
    invoiceDiscountType = 'AMOUNT',
    invoiceDiscountValue = 0,
    invoiceDiscountPaise: legacyInvoiceDiscountPaise = 0,
    shippingPaise = 0,
    otherChargesPaise = 0,
    enableRoundOff = true,
    isSez = false,
  } = input;

  const treatment = determineSupplyTreatment({
    invoiceType,
    isGstEnabled,
    registrationType,
    supplierStateCode,
    placeOfSupplyState,
    customerStateCode,
    isInterStateOverride: typeof isInterState === 'boolean' ? isInterState : null,
    isSez,
  });

  // Pass 1: gross line amount & item-level discounts in exact integer paise
  const preliminaryLines = items.map((item, idx) => {
    const qtyMillis = scaleQuantityMillis(item.quantity ?? 1);
    const unitPricePaise = BigInt(Math.max(0, Math.round(Number(item.unitPricePaise ?? 0))));
    const grossPaise = roundHalfUp(qtyMillis * unitPricePaise, 1000n);

    const discType = String(item.discountType || 'AMOUNT').toUpperCase();
    const rawDiscVal = Math.max(0, Math.round(Number(item.discountValue ?? 0)));
    let itemDiscount = 0n;
    if (discType === 'PERCENTAGE') {
      // discountValue is basis points (e.g. 1000 = 10.00%)
      const bps = BigInt(Math.min(10000, rawDiscVal));
      itemDiscount = roundHalfUp(grossPaise * bps, 10000n);
    } else {
      const amt = BigInt(Math.max(0, Math.round(Number(item.discountPaise ?? rawDiscVal))));
      itemDiscount = amt > grossPaise ? grossPaise : amt;
    }

    const netAfterItemDisc = grossPaise - itemDiscount;
    const inclusive = item.isTaxInclusive !== undefined ? Boolean(item.isTaxInclusive) : Boolean(isTaxInclusive);
    const rawRateBps = Math.max(0, Math.round(Number(item.gstRateBps ?? item.taxRateBps ?? 0)));
    const effectiveRateBps =
      !treatment.isTaxableDocument || item.isExempt || item.isNonGst ? 0 : rawRateBps;

    return {
      raw: item,
      lineOrder: item.lineOrder ?? idx,
      grossPaise,
      itemDiscount,
      discountType: discType,
      discountValue: discType === 'PERCENTAGE' ? rawDiscVal : Number(itemDiscount),
      netAfterItemDisc,
      inclusive,
      rateBps: effectiveRateBps,
      cessBps: treatment.isTaxableDocument ? Math.max(0, Math.round(Number(item.cessBps ?? 0))) : 0,
    };
  });

  const netSumAfterItemDisc = preliminaryLines.reduce((acc, l) => acc + l.netAfterItemDisc, 0n);

  // Determine invoice-level discount in paise (applied before tax proportionally)
  const invDiscType = String(invoiceDiscountType || 'AMOUNT').toUpperCase();
  const rawInvDiscVal = Math.max(0, Math.round(Number(invoiceDiscountValue ?? 0)));
  let totalInvoiceDiscount = 0n;
  if (netSumAfterItemDisc > 0n) {
    if (invDiscType === 'PERCENTAGE') {
      const bps = BigInt(Math.min(10000, rawInvDiscVal));
      totalInvoiceDiscount = roundHalfUp(netSumAfterItemDisc * bps, 10000n);
    } else {
      const amt = BigInt(Math.max(0, Math.round(Number(legacyInvoiceDiscountPaise || rawInvDiscVal))));
      totalInvoiceDiscount = amt > netSumAfterItemDisc ? netSumAfterItemDisc : amt;
    }
  }

  // Pass 2: Allocate invoice discount proportionally & compute tax per line
  let remainingInvDisc = totalInvoiceDiscount;
  let subtotalPaise = 0n;
  let totalItemDiscountPaise = 0n;
  let totalTaxablePaise = 0n;
  let totalCgstPaise = 0n;
  let totalSgstPaise = 0n;
  let totalIgstPaise = 0n;
  let totalCessPaise = 0n;

  const taxMap = new Map();

  const computedItems = preliminaryLines.map((line, idx) => {
    let allocatedInvDisc = 0n;
    if (totalInvoiceDiscount > 0n && netSumAfterItemDisc > 0n) {
      if (idx === preliminaryLines.length - 1) {
        allocatedInvDisc = remainingInvDisc > line.netAfterItemDisc ? line.netAfterItemDisc : remainingInvDisc;
      } else {
        allocatedInvDisc = roundHalfUp(totalInvoiceDiscount * line.netAfterItemDisc, netSumAfterItemDisc);
        if (allocatedInvDisc > line.netAfterItemDisc) allocatedInvDisc = line.netAfterItemDisc;
        remainingInvDisc -= allocatedInvDisc;
      }
    }

    const netPayablePreRound = line.netAfterItemDisc - allocatedInvDisc;
    const rateBig = BigInt(line.rateBps);
    const cessBig = BigInt(line.cessBps);

    let taxablePaise = 0n;
    let totalGstTax = 0n;
    let cessPaise = 0n;

    if (rateBig <= 0n && cessBig <= 0n) {
      taxablePaise = netPayablePreRound;
    } else if (line.inclusive) {
      taxablePaise = roundHalfUp(netPayablePreRound * 10000n, 10000n + rateBig + cessBig);
      const totalTax = netPayablePreRound - taxablePaise;
      if (cessBig > 0n) {
        cessPaise = roundHalfUp(totalTax * cessBig, rateBig + cessBig);
        totalGstTax = totalTax - cessPaise;
      } else {
        totalGstTax = totalTax;
      }
    } else {
      taxablePaise = netPayablePreRound;
      totalGstTax = roundHalfUp(taxablePaise * rateBig, 10000n);
      cessPaise = cessBig > 0n ? roundHalfUp(taxablePaise * cessBig, 10000n) : 0n;
    }

    let cgstPaise = 0n;
    let sgstPaise = 0n;
    let igstPaise = 0n;
    if (treatment.isInterState) {
      igstPaise = totalGstTax;
    } else {
      cgstPaise = totalGstTax / 2n;
      sgstPaise = totalGstTax - cgstPaise;
    }

    const lineTotalPaise = taxablePaise + cgstPaise + sgstPaise + igstPaise + cessPaise;

    subtotalPaise += line.grossPaise;
    totalItemDiscountPaise += line.itemDiscount;
    totalTaxablePaise += taxablePaise;
    totalCgstPaise += cgstPaise;
    totalSgstPaise += sgstPaise;
    totalIgstPaise += igstPaise;
    totalCessPaise += cessPaise;

    const hsnKey = `${line.raw.hsnSac || ''}|${line.rateBps}`;
    const prevTax = taxMap.get(hsnKey) || {
      hsnSac: line.raw.hsnSac || null,
      taxRateBps: line.rateBps,
      taxablePaise: 0n,
      cgstPaise: 0n,
      sgstPaise: 0n,
      igstPaise: 0n,
      cessPaise: 0n,
      totalTaxPaise: 0n,
    };
    prevTax.taxablePaise += taxablePaise;
    prevTax.cgstPaise += cgstPaise;
    prevTax.sgstPaise += sgstPaise;
    prevTax.igstPaise += igstPaise;
    prevTax.cessPaise += cessPaise;
    prevTax.totalTaxPaise += cgstPaise + sgstPaise + igstPaise + cessPaise;
    taxMap.set(hsnKey, prevTax);

    return {
      id: line.raw.id || uuidv4(),
      productId: line.raw.productId || null,
      lineOrder: line.lineOrder,
      itemName: String(line.raw.itemName || 'Item').trim(),
      description: line.raw.description || null,
      sku: line.raw.sku || null,
      hsnSac: line.raw.hsnSac || null,
      unitCode: line.raw.unitCode || null,
      quantity: Number(line.raw.quantity ?? 1),
      unitPricePaise: Number(roundHalfUp(line.grossPaise * 1000n, scaleQuantityMillis(line.raw.quantity ?? 1))) || Number(line.raw.unitPricePaise ?? 0),
      discountPaise: Number(line.itemDiscount),
      discountType: line.discountType,
      discountValue: line.discountValue,
      isTaxInclusive: line.inclusive,
      gstRateBps: line.rateBps,
      taxRateId: line.raw.taxRateId || null,
      taxablePaise: Number(taxablePaise),
      cgstPaise: Number(cgstPaise),
      sgstPaise: Number(sgstPaise),
      igstPaise: Number(igstPaise),
      cessPaise: Number(cessPaise),
      lineTotalPaise: Number(lineTotalPaise),
      isCustomItem: Boolean(line.raw.isCustomItem),
    };
  });

  const shipBig = BigInt(Math.max(0, Math.round(Number(shippingPaise || 0))));
  const otherBig = BigInt(Math.max(0, Math.round(Number(otherChargesPaise || 0))));
  const preRoundTotal =
    totalTaxablePaise + totalCgstPaise + totalSgstPaise + totalIgstPaise + totalCessPaise + shipBig + otherBig;

  let grandTotalPaise = preRoundTotal;
  let roundOffPaise = 0n;
  if (enableRoundOff) {
    const roundedRupees = roundHalfUp(preRoundTotal, 100n);
    grandTotalPaise = roundedRupees * 100n;
    roundOffPaise = grandTotalPaise - preRoundTotal;
  }

  const taxSummary = Array.from(taxMap.values()).map((entry) => ({
    hsnSac: entry.hsnSac,
    taxRateBps: entry.taxRateBps,
    taxablePaise: Number(entry.taxablePaise),
    cgstPaise: Number(entry.cgstPaise),
    sgstPaise: Number(entry.sgstPaise),
    igstPaise: Number(entry.igstPaise),
    cessPaise: Number(entry.cessPaise),
    totalTaxPaise: Number(entry.totalTaxPaise),
  }));

  return {
    isTaxableDocument: treatment.isTaxableDocument,
    isInterState: treatment.isInterState,
    isReverseCharge: Boolean(isReverseCharge),
    placeOfSupplyState: treatment.placeOfSupplyState,
    items: computedItems,
    taxSummary,
    subtotalPaise: Number(subtotalPaise),
    itemDiscountPaise: Number(totalItemDiscountPaise),
    invoiceDiscountType: invDiscType,
    invoiceDiscountValue: invDiscType === 'PERCENTAGE' ? rawInvDiscVal : Number(totalInvoiceDiscount),
    invoiceDiscountPaise: Number(totalInvoiceDiscount),
    taxablePaise: Number(totalTaxablePaise),
    cgstPaise: Number(totalCgstPaise),
    sgstPaise: Number(totalSgstPaise),
    igstPaise: Number(totalIgstPaise),
    cessPaise: Number(totalCessPaise),
    shippingPaise: Number(shipBig),
    otherChargesPaise: Number(otherBig),
    roundOffPaise: Number(roundOffPaise),
    grandTotalPaise: Number(grandTotalPaise),
  };
}

module.exports = {
  calculateInvoice,
  determineSupplyTreatment,
};
