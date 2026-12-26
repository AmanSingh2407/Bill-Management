const { describe, it } = require('node:test');
const assert = require('node:assert/strict');
const { calculateInvoice, determineSupplyTreatment } = require('../../src/modules/gst/gst.engine');
const { amountInWordsInr, indianIntegerToWords } = require('../../src/shared/amountInWords');

describe('Phase 4 GST Calculation Engine & Indian Amount-in-Words', () => {
  it('computes intra-state CGST + SGST accurately without floating point drift', () => {
    const res = calculateInvoice({
      invoiceType: 'GST_TAX_INVOICE',
      isGstEnabled: true,
      supplierStateCode: '27',
      placeOfSupplyState: '27',
      items: [
        { itemName: 'Laptop', quantity: 1, unitPricePaise: 1000000, gstRateBps: 1800 }, // Rs 10,000
      ],
    });
    assert.equal(res.isInterState, false);
    assert.equal(res.taxablePaise, 1000000);
    assert.equal(res.cgstPaise, 90000); // Rs 900
    assert.equal(res.sgstPaise, 90000); // Rs 900
    assert.equal(res.igstPaise, 0);
    assert.equal(res.grandTotalPaise, 1180000); // Rs 11,800
  });

  it('computes inter-state IGST accurately based on Place of Supply', () => {
    const res = calculateInvoice({
      invoiceType: 'GST_TAX_INVOICE',
      isGstEnabled: true,
      supplierStateCode: '27',
      placeOfSupplyState: '09',
      items: [
        { itemName: 'Printer', quantity: 1, unitPricePaise: 2000000, gstRateBps: 1800 }, // Rs 20,000
      ],
    });
    assert.equal(res.isInterState, true);
    assert.equal(res.cgstPaise, 0);
    assert.equal(res.sgstPaise, 0);
    assert.equal(res.igstPaise, 360000); // Rs 3,600
    assert.equal(res.grandTotalPaise, 2360000);
  });

  it('handles tax-inclusive pricing with half-up paise rounding', () => {
    const res = calculateInvoice({
      invoiceType: 'GST_TAX_INVOICE',
      isGstEnabled: true,
      supplierStateCode: '29',
      placeOfSupplyState: '29',
      isTaxInclusive: true,
      items: [
        {
          itemName: 'Retail Item',
          quantity: 1,
          unitPricePaise: 118000, // Rs 1,180 inclusive of 18%
          isTaxInclusive: true,
          gstRateBps: 1800,
        },
      ],
    });
    assert.equal(res.taxablePaise, 100000);
    assert.equal(res.cgstPaise, 9000);
    assert.equal(res.sgstPaise, 9000);
    assert.equal(res.grandTotalPaise, 118000);
  });

  it('handles item percentage discounts, proportional invoice discount, multiple GST slabs & exempt items', () => {
    const res = calculateInvoice({
      invoiceType: 'GST_TAX_INVOICE',
      isGstEnabled: true,
      supplierStateCode: '27',
      placeOfSupplyState: '27',
      invoiceDiscountType: 'PERCENTAGE',
      invoiceDiscountValue: 1000, // 10%
      enableRoundOff: false,
      items: [
        {
          itemName: 'Electronics',
          quantity: 2,
          unitPricePaise: 50000, // gross 1000.00
          discountType: 'PERCENTAGE',
          discountValue: 1000, // 10% item disc => net 900.00, 10% inv disc => 810.00 taxable @18%
          gstRateBps: 1800,
        },
        {
          itemName: 'Book (Exempt)',
          quantity: 1,
          unitPricePaise: 20000, // net 200.00, 10% inv disc => 180.00 @0%
          isExempt: true,
          gstRateBps: 1800,
        },
      ],
    });
    assert.equal(res.subtotalPaise, 120000);
    assert.equal(res.itemDiscountPaise, 10000);
    assert.equal(res.invoiceDiscountPaise, 11000);
    assert.equal(res.taxablePaise, 99000); // 810.00 + 180.00
    // 18% of 81000 = 14580 -> CGST 7290 + SGST 7290
    assert.equal(res.cgstPaise, 7290);
    assert.equal(res.sgstPaise, 7290);
    assert.equal(res.grandTotalPaise, 113580);
  });

  it('suppresses GST on Bill of Supply, Non-GST Invoice, and Unregistered businesses', () => {
    const t1 = determineSupplyTreatment({
      invoiceType: 'BILL_OF_SUPPLY',
      isGstEnabled: true,
      supplierStateCode: '27',
    });
    assert.equal(t1.isTaxableDocument, false);

    const t2 = determineSupplyTreatment({
      invoiceType: 'GST_TAX_INVOICE',
      isGstEnabled: false,
      registrationType: 'UNREGISTERED',
    });
    assert.equal(t2.isTaxableDocument, false);
  });

  it('formats Indian currency amounts into words across thousands, lakhs, crores and paise', () => {
    assert.equal(indianIntegerToWords(0), 'Zero');
    assert.equal(amountInWordsInr(125000), 'Rupees One Thousand Two Hundred Fifty Only.');
    assert.equal(
      amountInWordsInr(2560050),
      'Rupees Twenty Five Thousand Six Hundred and Fifty Paise Only.'
    );
    assert.equal(amountInWordsInr(105000000), 'Rupees Ten Lakh Fifty Thousand Only.');
    assert.equal(amountInWordsInr(1000000000), 'Rupees One Crore Only.');
  });
});
