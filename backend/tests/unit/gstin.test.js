const { describe, it } = require('node:test');
const assert = require('node:assert/strict');
const { validateGstin, getFinancialYearLabel } = require('../../src/shared/gstin');

describe('GSTIN validation and financial year utilities', () => {
  it('validates a structurally valid GSTIN with correct Mod-36 checksum', () => {
    const res = validateGstin('27AAPFU0939F1ZV');
    assert.equal(res.valid, true);
    assert.equal(res.stateCode, '27');
    assert.equal(res.pan, 'AAPFU0939F');
  });

  it('rejects a GSTIN with bad checksum', () => {
    const res = validateGstin('27AAPFU0939F1ZA');
    assert.equal(res.valid, false);
  });

  it('rejects invalid state code 99', () => {
    const res = validateGstin('99AAPFU0939F1ZV');
    assert.equal(res.valid, false);
  });

  it('computes Indian financial year label accurately across April boundary', () => {
    assert.equal(getFinancialYearLabel(new Date('2026-03-31T00:00:00Z'), 4), '25-26');
    assert.equal(getFinancialYearLabel(new Date('2026-04-01T00:00:00Z'), 4), '26-27');
    assert.equal(getFinancialYearLabel(new Date('2026-12-25T00:00:00Z'), 4), '26-27');
  });
});
