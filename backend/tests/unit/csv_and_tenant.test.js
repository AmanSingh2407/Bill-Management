const { describe, it } = require('node:test');
const assert = require('node:assert/strict');
const { toCsv, parseCsv } = require('../../src/shared/csv');

describe('CSV utility', () => {
  it('round-trips quoted fields and commas cleanly', () => {
    const csv = toCsv(
      [
        { label: 'name', key: 'name' },
        { label: 'notes', key: 'notes' },
      ],
      [{ name: 'Sharma, Traders', notes: 'Line "A"' }]
    );
    const parsed = parseCsv(csv);
    assert.equal(parsed.length, 1);
    assert.equal(parsed[0].name, 'Sharma, Traders');
    assert.equal(parsed[0].notes, 'Line "A"');
  });
});
