const ONES = [
  '',
  'One',
  'Two',
  'Three',
  'Four',
  'Five',
  'Six',
  'Seven',
  'Eight',
  'Nine',
  'Ten',
  'Eleven',
  'Twelve',
  'Thirteen',
  'Fourteen',
  'Fifteen',
  'Sixteen',
  'Seventeen',
  'Eighteen',
  'Nineteen',
];

const TENS = [
  '',
  '',
  'Twenty',
  'Thirty',
  'Forty',
  'Fifty',
  'Sixty',
  'Seven'.concat('ty'),
  'Eighty',
  'Ninety',
];

function twoDigitsToWords(n) {
  if (n === 0) return '';
  if (n < 20) return ONES[n];
  const t = Math.floor(n / 10);
  const o = n % 10;
  return o === 0 ? TENS[t] : `${TENS[t]} ${ONES[o]}`;
}

function threeDigitsToWords(n) {
  if (n === 0) return '';
  const h = Math.floor(n / 100);
  const rest = n % 100;
  const parts = [];
  if (h > 0) parts.push(`${ONES[h]} Hundred`);
  if (rest > 0) parts.push(twoDigitsToWords(rest));
  return parts.join(' ');
}

function indianIntegerToWords(num) {
  if (num === 0) return 'Zero';
  const parts = [];
  let n = Math.floor(num);

  const crore = Math.floor(n / 10000000);
  n %= 10000000;
  if (crore > 0) {
    parts.push(`${indianIntegerToWords(crore)} Crore`);
  }

  const lakh = Math.floor(n / 100000);
  n %= 100000;
  if (lakh > 0) {
    parts.push(`${twoDigitsToWords(lakh)} Lakh`);
  }

  const thousand = Math.floor(n / 1000);
  n %= 1000;
  if (thousand > 0) {
    parts.push(`${twoDigitsToWords(thousand)} Thousand`);
  }

  if (n > 0) {
    parts.push(threeDigitsToWords(n));
  }

  return parts.join(' ').trim();
}

function amountInWordsInr(paiseInput) {
  const paiseInt = Math.round(Number(paiseInput || 0));
  const isNegative = paiseInt < 0;
  const absPaise = Math.abs(paiseInt);
  const rupees = Math.floor(absPaise / 100);
  const remPaise = absPaise % 100;

  const rupeeWords = indianIntegerToWords(rupees);
  const prefix = isNegative ? 'Minus ' : '';
  if (remPaise === 0) {
    return `${prefix}Rupees ${rupeeWords} Only.`;
  }
  const paiseWords = twoDigitsToWords(remPaise);
  if (rupees === 0) {
    return `${prefix}${paiseWords} Paise Only.`;
  }
  return `${prefix}Rupees ${rupeeWords} and ${paiseWords} Paise Only.`;
}

module.exports = {
  indianIntegerToWords,
  amountInWordsInr,
};
