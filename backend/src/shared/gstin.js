const GSTIN_CHARS = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';
const GSTIN_REGEX = /^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$/;

function computeGstinChecksum(first14) {
  let factor = 1;
  let sum = 0;
  for (let i = 0; i < 14; i += 1) {
    const codePoint = GSTIN_CHARS.indexOf(first14[i]);
    if (codePoint === -1) return null;
    const digit = factor * codePoint;
    const quotient = Math.floor(digit / 36);
    const remainder = digit % 36;
    sum += quotient + remainder;
    factor = factor === 2 ? 1 : 2;
  }
  const checkCodePoint = (36 - (sum % 36)) % 36;
  return GSTIN_CHARS[checkCodePoint];
}

function validateGstin(gstin) {
  if (!gstin || typeof gstin !== 'string') {
    return { valid: false, reason: 'GSTIN is required' };
  }
  const normalized = gstin.trim().toUpperCase();
  if (!GSTIN_REGEX.test(normalized)) {
    return { valid: false, reason: 'GSTIN format is invalid' };
  }
  const stateNum = Number(normalized.slice(0, 2));
  if (stateNum < 1 || stateNum > 38) {
    return { valid: false, reason: 'Invalid GSTIN state code' };
  }
  const expected = computeGstinChecksum(normalized.slice(0, 14));
  if (expected !== normalized[14]) {
    return { valid: false, reason: 'GSTIN checksum mismatch' };
  }
  return {
    valid: true,
    normalized,
    stateCode: normalized.slice(0, 2),
    pan: normalized.slice(2, 12),
  };
}

function getFinancialYearLabel(date = new Date(), startMonth = 4) {
  const year = date.getUTCFullYear();
  const month = date.getUTCMonth() + 1;
  const fyStart = month >= startMonth ? year : year - 1;
  const fyEndShort = String((fyStart + 1) % 100).padStart(2, '0');
  return `${String(fyStart).slice(-2)}-${fyEndShort}`;
}

module.exports = {
  validateGstin,
  computeGstinChecksum,
  getFinancialYearLabel,
};
