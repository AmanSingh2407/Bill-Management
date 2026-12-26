const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const env = require('../config/env');
const { BadRequestError } = require('./errors');

const ALLOWED_IMAGE_SIGNATURES = [
  { mime: 'image/png', ext: 'png', check: (buf) => buf.length >= 8 && buf[0] === 0x89 && buf[1] === 0x50 && buf[2] === 0x4e && buf[3] === 0x47 },
  { mime: 'image/jpeg', ext: 'jpg', check: (buf) => buf.length >= 3 && buf[0] === 0xff && buf[1] === 0xd8 && buf[2] === 0xff },
  { mime: 'image/webp', ext: 'webp', check: (buf) => buf.length >= 12 && buf.toString('ascii', 0, 4) === 'RIFF' && buf.toString('ascii', 8, 12) === 'WEBP' },
];

function detectImageType(buffer) {
  for (const sig of ALLOWED_IMAGE_SIGNATURES) {
    if (sig.check(buffer)) {
      return sig;
    }
  }
  return null;
}

async function saveBusinessAsset({ businessId, folder, buffer }) {
  if (!buffer || !Buffer.isBuffer(buffer) || buffer.length === 0) {
    throw new BadRequestError('Uploaded file is empty');
  }
  const detected = detectImageType(buffer);
  if (!detected) {
    throw new BadRequestError('Only PNG, JPEG, and WebP images are allowed', null, 'INVALID_FILE_TYPE');
  }

  const key = `businesses/${businessId}/${folder}/${crypto.randomUUID()}.${detected.ext}`;
  const fullPath = path.resolve(env.storage.localUploadDir, key);
  await fs.promises.mkdir(path.dirname(fullPath), { recursive: true });
  await fs.promises.writeFile(fullPath, buffer);

  return {
    storageKey: key,
    url: `/uploads/${key}`,
    mimeType: detected.mime,
    sizeBytes: buffer.length,
  };
}

module.exports = {
  detectImageType,
  saveBusinessAsset,
};
