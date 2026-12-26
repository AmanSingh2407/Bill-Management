const { v4: uuidv4 } = require('uuid');
const db = require('../../config/db');
const { BadRequestError, ConflictError, NotFoundError } = require('../../shared/errors');
const { writeAuditLog } = require('../../shared/audit');
const { saveBusinessAsset } = require('../../shared/storage');
const { toCsv, parseCsv } = require('../../shared/csv');

const VALID_GST_RATES_BPS = new Set([0, 25, 100, 150, 300, 500, 600, 1200, 1800, 2800]);

function mapBarcode(b) {
  return {
    id: b.id,
    productId: b.product_id,
    barcode: b.barcode,
    barcodeType: b.barcode_format,
    isPrimary: Boolean(b.is_primary),
    createdAt: b.created_at,
  };
}

function mapProduct(row, barcodes = []) {
  const primary = barcodes.find((b) => b.isPrimary) || barcodes[0] || null;
  return {
    id: row.id,
    businessId: row.business_id,
    categoryId: row.category_id,
    categoryName: row.category_name || null,
    unitId: row.unit_id,
    unitCode: row.unit_code || null,
    unitName: row.unit_name || null,
    taxRateId: row.tax_rate_id,
    itemType: row.item_type || 'PRODUCT',
    name: row.name,
    description: row.description,
    sku: row.sku,
    hsnSac: row.hsn_sac,
    imageUrl: row.image_url,
    purchasePricePaise: Number(row.purchase_price_paise || 0),
    sellingPricePaise: Number(row.selling_price_paise || 0),
    mrpPaise: row.mrp_paise !== null && row.mrp_paise !== undefined ? Number(row.mrp_paise) : null,
    discountBps: Number(row.discount_bps || 0),
    gstRateBps: Number(row.gst_rate_bps ?? row.tax_rate_bps ?? 0),
    isTaxInclusive: Boolean(row.is_tax_inclusive),
    trackInventory: Boolean(row.track_inventory),
    stockQty: Number(row.stock_qty || 0),
    minStockAlert: Number(row.min_stock_alert || 0),
    primaryBarcode: primary?.barcode || null,
    barcodes,
    isActive: Boolean(row.is_active),
    version: Number(row.version || 1),
    createdAt: row.created_at,
    updatedAt: row.updated_at,
    deletedAt: row.deleted_at,
  };
}

function normalizeBarcodesInput(input) {
  const list = Array.isArray(input.barcodes) ? [...input.barcodes] : [];
  if (input.barcode && input.barcode.trim()) {
    const code = input.barcode.trim();
    if (!list.some((b) => b.barcode === code)) {
      list.unshift({
        barcode: code,
        barcodeType: input.barcodeType || 'CODE128',
        isPrimary: true,
      });
    }
  }
  return list;
}

async function listProducts(businessId, query = {}) {
  const page = Math.max(1, Number(query.page || 1));
  const limit = Math.min(100, Math.max(1, Number(query.limit || 25)));
  const offset = (page - 1) * limit;

  const where = ['p.business_id = ?'];
  const params = [businessId];

  if (query.isActive !== undefined && query.isActive !== 'all') {
    where.push('p.is_active = ?');
    params.push(query.isActive === 'false' || query.isActive === false ? 0 : 1);
  } else if (query.isActive === undefined) {
    where.push('p.is_active = 1');
  }

  if (query.categoryId) {
    where.push('p.category_id = ?');
    params.push(query.categoryId);
  }

  if (query.itemType && ['PRODUCT', 'SERVICE'].includes(query.itemType)) {
    where.push('p.item_type = ?');
    params.push(query.itemType);
  }

  if (query.gstRateBps !== undefined && query.gstRateBps !== '') {
    where.push('p.gst_rate_bps = ?');
    params.push(Number(query.gstRateBps));
  }

  if (query.search && query.search.trim()) {
    const term = `%${query.search.trim()}%`;
    where.push(
      `(p.name LIKE ? OR p.sku LIKE ? OR p.hsn_sac LIKE ? OR EXISTS (
        SELECT 1 FROM product_barcodes pb WHERE pb.product_id = p.id AND pb.business_id = p.business_id AND pb.barcode LIKE ?
      ))`
    );
    params.push(term, term, term, term);
  }

  let orderBy = 'p.name ASC';
  if (query.sortBy === 'name_desc') orderBy = 'p.name DESC';
  else if (query.sortBy === 'price_asc') orderBy = 'p.selling_price_paise ASC, p.name ASC';
  else if (query.sortBy === 'price_desc') orderBy = 'p.selling_price_paise DESC, p.name ASC';
  else if (query.sortBy === 'stock_asc') orderBy = 'p.stock_qty ASC, p.name ASC';
  else if (query.sortBy === 'recent') orderBy = 'p.updated_at DESC';

  const whereSql = where.join(' AND ');
  const countRows = await db.query(
    `SELECT COUNT(*) AS total FROM products p WHERE ${whereSql}`,
    params
  );
  const total = Number(countRows[0]?.total || 0);

  const rows = await db.query(
    `SELECT p.*, c.name AS category_name, u.code AS unit_code, u.name AS unit_name, t.rate_bps AS tax_rate_bps
     FROM products p
     LEFT JOIN product_categories c ON c.id = p.category_id AND c.business_id = p.business_id
     LEFT JOIN units u ON u.id = p.unit_id
     LEFT JOIN tax_rates t ON t.id = p.tax_rate_id
     WHERE ${whereSql}
     ORDER BY ${orderBy}
     LIMIT ? OFFSET ?`,
    [...params, limit, offset]
  );

  const productIds = rows.map((r) => r.id);
  const barcodesByProduct = new Map();
  if (productIds.length > 0) {
    const placeholders = productIds.map(() => '?').join(',');
    const bRows = await db.query(
      `SELECT * FROM product_barcodes WHERE business_id = ? AND product_id IN (${placeholders}) ORDER BY is_primary DESC, created_at ASC`,
      [businessId, ...productIds]
    );
    for (const b of bRows) {
      const list = barcodesByProduct.get(b.product_id) || [];
      list.push(mapBarcode(b));
      barcodesByProduct.set(b.product_id, list);
    }
  }

  return {
    items: rows.map((r) => mapProduct(r, barcodesByProduct.get(r.id) || [])),
    pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
  };
}

async function getProductDetail(businessId, productId) {
  const rows = await db.query(
    `SELECT p.*, c.name AS category_name, u.code AS unit_code, u.name AS unit_name, t.rate_bps AS tax_rate_bps
     FROM products p
     LEFT JOIN product_categories c ON c.id = p.category_id AND c.business_id = p.business_id
     LEFT JOIN units u ON u.id = p.unit_id
     LEFT JOIN tax_rates t ON t.id = p.tax_rate_id
     WHERE p.id = ? AND p.business_id = ?
     LIMIT 1`,
    [productId, businessId]
  );
  if (!rows[0]) throw new NotFoundError('Product not found');

  const bRows = await db.query(
    'SELECT * FROM product_barcodes WHERE business_id = ? AND product_id = ? ORDER BY is_primary DESC, created_at ASC',
    [businessId, productId]
  );

  return mapProduct(rows[0], bRows.map(mapBarcode));
}

async function lookupByBarcode(businessId, barcode) {
  const code = (barcode || '').trim();
  if (!code) throw new BadRequestError('Barcode is required');

  const rows = await db.query(
    `SELECT pb.product_id
     FROM product_barcodes pb
     INNER JOIN products p ON p.id = pb.product_id AND p.business_id = pb.business_id
     WHERE pb.business_id = ? AND pb.barcode = ? AND p.is_active = 1
     LIMIT 1`,
    [businessId, code]
  );
  if (!rows[0]) {
    throw new NotFoundError(`No product found for barcode "${code}"`, 'BARCODE_NOT_FOUND');
  }
  return getProductDetail(businessId, rows[0].product_id);
}

async function insertBarcodes(conn, businessId, productId, barcodes) {
  for (let i = 0; i < barcodes.length; i += 1) {
    const b = barcodes[i];
    const code = b.barcode.trim();
    const [dup] = await conn.execute(
      'SELECT product_id FROM product_barcodes WHERE business_id = ? AND barcode = ? LIMIT 1',
      [businessId, code]
    );
    if (dup.length > 0 && dup[0].product_id !== productId) {
      throw new ConflictError(
        `Barcode "${code}" is already assigned to another product`,
        { existingProductId: dup[0].product_id },
        'DUPLICATE_BARCODE'
      );
    }
    if (dup.length === 0) {
      await conn.execute(
        `INSERT INTO product_barcodes (id, business_id, product_id, barcode, barcode_format, is_primary)
         VALUES (?, ?, ?, ?, ?, ?)`,
        [
          b.id || uuidv4(),
          businessId,
          productId,
          code,
          (b.barcodeType || 'CODE128').toUpperCase(),
          b.isPrimary || i === 0 ? 1 : 0,
        ]
      );
    }
  }
}

async function createProduct(businessId, actorUserId, input, ipAddress = null) {
  const gstRateBps = Number(input.gstRateBps ?? 0);
  if (!VALID_GST_RATES_BPS.has(gstRateBps)) {
    throw new BadRequestError(
      'Invalid GST rate. Supported rates: 0%, 0.25%, 1%, 1.5%, 3%, 5%, 12%, 18%, 28%',
      null,
      'INVALID_GST_RATE'
    );
  }

  const productId = input.id || uuidv4();
  const barcodes = normalizeBarcodesInput(input);
  const trackInv = input.itemType === 'SERVICE' ? false : Boolean(input.trackInventory ?? true);

  await db.withTransaction(async (conn) => {
    if (input.sku && input.sku.trim()) {
      const [dupSku] = await conn.execute(
        'SELECT id, name FROM products WHERE business_id = ? AND sku = ? AND is_active = 1 LIMIT 1',
        [businessId, input.sku.trim()]
      );
      if (dupSku.length > 0) {
        throw new ConflictError(
          `SKU "${input.sku.trim()}" is already used by "${dupSku[0].name}"`,
          { existingProductId: dupSku[0].id },
          'DUPLICATE_SKU'
        );
      }
    }

    await conn.execute(
      `INSERT INTO products (
         id, business_id, category_id, unit_id, tax_rate_id, item_type,
         name, description, sku, hsn_sac,
         purchase_price_paise, selling_price_paise, mrp_paise, discount_bps, gst_rate_bps,
         is_tax_inclusive, track_inventory, stock_qty, min_stock_alert
       ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        productId,
        businessId,
        input.categoryId || null,
        input.unitId || null,
        input.taxRateId || null,
        input.itemType || 'PRODUCT',
        input.name,
        input.description || null,
        input.sku ? input.sku.trim() : null,
        input.hsnSac ? input.hsnSac.trim() : null,
        Number(input.purchasePricePaise || 0),
        Number(input.sellingPricePaise || 0),
        input.mrpPaise !== undefined && input.mrpPaise !== null ? Number(input.mrpPaise) : null,
        Number(input.discountBps || 0),
        gstRateBps,
        input.isTaxInclusive ? 1 : 0,
        trackInv ? 1 : 0,
        trackInv ? Number(input.stockQty || 0) : 0,
        trackInv ? Number(input.minStockAlert || 0) : 0,
      ]
    );

    if (barcodes.length > 0) {
      await insertBarcodes(conn, businessId, productId, barcodes);
    }

    await writeAuditLog(conn, {
      businessId,
      actorUserId,
      action: 'PRODUCT_CREATED',
      entityType: 'product',
      entityId: productId,
      after: { name: input.name, sku: input.sku, gstRateBps },
      ipAddress,
    });
  });

  return getProductDetail(businessId, productId);
}

async function updateProduct(businessId, productId, actorUserId, input, ipAddress = null) {
  if (input.gstRateBps !== undefined && !VALID_GST_RATES_BPS.has(Number(input.gstRateBps))) {
    throw new BadRequestError('Invalid GST rate', null, 'INVALID_GST_RATE');
  }

  await db.withTransaction(async (conn) => {
    const [rows] = await conn.execute(
      'SELECT * FROM products WHERE id = ? AND business_id = ? LIMIT 1',
      [productId, businessId]
    );
    const current = rows[0];
    if (!current) throw new NotFoundError('Product not found');

    if (input.baseVersion !== undefined && Number(current.version) !== Number(input.baseVersion)) {
      throw new ConflictError(
        'Product was updated on another device',
        { serverSnapshot: mapProduct(current) },
        'VERSION_CONFLICT'
      );
    }

    if (input.sku !== undefined && input.sku && input.sku.trim() !== current.sku) {
      const [dupSku] = await conn.execute(
        'SELECT id FROM products WHERE business_id = ? AND sku = ? AND id != ? AND is_active = 1 LIMIT 1',
        [businessId, input.sku.trim(), productId]
      );
      if (dupSku.length > 0) {
        throw new ConflictError(`SKU "${input.sku.trim()}" already exists`, null, 'DUPLICATE_SKU');
      }
    }

    const fields = [];
    const params = [];
    const colMap = {
      categoryId: 'category_id',
      unitId: 'unit_id',
      taxRateId: 'tax_rate_id',
      itemType: 'item_type',
      name: 'name',
      description: 'description',
      sku: 'sku',
      hsnSac: 'hsn_sac',
      purchasePricePaise: 'purchase_price_paise',
      sellingPricePaise: 'selling_price_paise',
      mrpPaise: 'mrp_paise',
      discountBps: 'discount_bps',
      gstRateBps: 'gst_rate_bps',
      stockQty: 'stock_qty',
      minStockAlert: 'min_stock_alert',
    };
    for (const [key, col] of Object.entries(colMap)) {
      if (input[key] !== undefined) {
        fields.push(`${col} = ?`);
        params.push(input[key]);
      }
    }
    if (input.isTaxInclusive !== undefined) {
      fields.push('is_tax_inclusive = ?');
      params.push(input.isTaxInclusive ? 1 : 0);
    }
    if (input.trackInventory !== undefined) {
      fields.push('track_inventory = ?');
      params.push(input.trackInventory ? 1 : 0);
    }

    fields.push('version = version + 1');
    params.push(productId, businessId);
    await conn.execute(
      `UPDATE products SET ${fields.join(', ')} WHERE id = ? AND business_id = ?`,
      params
    );

    if (input.barcodes !== undefined) {
      await conn.execute(
        'DELETE FROM product_barcodes WHERE business_id = ? AND product_id = ?',
        [businessId, productId]
      );
      await insertBarcodes(conn, businessId, productId, input.barcodes);
    }

    await writeAuditLog(conn, {
      businessId,
      actorUserId,
      action: 'PRODUCT_UPDATED',
      entityType: 'product',
      entityId: productId,
      before: { name: current.name, version: current.version },
      after: input,
      ipAddress,
    });
  });

  return getProductDetail(businessId, productId);
}

async function deactivateProduct(businessId, productId, actorUserId, ipAddress = null) {
  const rows = await db.query(
    'SELECT id FROM products WHERE id = ? AND business_id = ? LIMIT 1',
    [productId, businessId]
  );
  if (!rows[0]) throw new NotFoundError('Product not found');

  await db.query(
    'UPDATE products SET is_active = 0, deleted_at = NOW(3), version = version + 1 WHERE id = ? AND business_id = ?',
    [productId, businessId]
  );
  await writeAuditLog(null, {
    businessId,
    actorUserId,
    action: 'PRODUCT_DEACTIVATED',
    entityType: 'product',
    entityId: productId,
    ipAddress,
  });
  return { deactivated: true, id: productId };
}

async function restoreProduct(businessId, productId, actorUserId, ipAddress = null) {
  const rows = await db.query(
    'SELECT id FROM products WHERE id = ? AND business_id = ? LIMIT 1',
    [productId, businessId]
  );
  if (!rows[0]) throw new NotFoundError('Product not found');

  await db.query(
    'UPDATE products SET is_active = 1, deleted_at = NULL, version = version + 1 WHERE id = ? AND business_id = ?',
    [productId, businessId]
  );
  await writeAuditLog(null, {
    businessId,
    actorUserId,
    action: 'PRODUCT_RESTORED',
    entityType: 'product',
    entityId: productId,
    ipAddress,
  });
  return getProductDetail(businessId, productId);
}

async function listProductBarcodes(businessId, productId) {
  const exists = await db.query(
    'SELECT id FROM products WHERE id = ? AND business_id = ? LIMIT 1',
    [productId, businessId]
  );
  if (!exists[0]) throw new NotFoundError('Product not found');
  const rows = await db.query(
    'SELECT * FROM product_barcodes WHERE business_id = ? AND product_id = ? ORDER BY is_primary DESC, created_at ASC',
    [businessId, productId]
  );
  return rows.map(mapBarcode);
}

async function addProductBarcode(businessId, productId, input) {
  const exists = await db.query(
    'SELECT id FROM products WHERE id = ? AND business_id = ? LIMIT 1',
    [productId, businessId]
  );
  if (!exists[0]) throw new NotFoundError('Product not found');

  const code = input.barcode.trim();
  const dup = await db.query(
    'SELECT id, product_id FROM product_barcodes WHERE business_id = ? AND barcode = ? LIMIT 1',
    [businessId, code]
  );
  if (dup.length > 0) {
    throw new ConflictError(
      `Barcode "${code}" already exists in this business`,
      { existingProductId: dup[0].product_id },
      'DUPLICATE_BARCODE'
    );
  }

  const barcodeId = input.id || uuidv4();
  await db.withTransaction(async (conn) => {
    if (input.isPrimary) {
      await conn.execute(
        'UPDATE product_barcodes SET is_primary = 0 WHERE business_id = ? AND product_id = ?',
        [businessId, productId]
      );
    }
    await conn.execute(
      `INSERT INTO product_barcodes (id, business_id, product_id, barcode, barcode_format, is_primary)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [barcodeId, businessId, productId, code, (input.barcodeType || 'CODE128').toUpperCase(), input.isPrimary ? 1 : 0]
    );
    await conn.execute(
      'UPDATE products SET version = version + 1 WHERE id = ? AND business_id = ?',
      [productId, businessId]
    );
  });

  const rows = await db.query('SELECT * FROM product_barcodes WHERE id = ?', [barcodeId]);
  return mapBarcode(rows[0]);
}

async function deleteProductBarcode(businessId, productId, barcodeId) {
  const res = await db.query(
    'DELETE FROM product_barcodes WHERE id = ? AND product_id = ? AND business_id = ?',
    [barcodeId, productId, businessId]
  );
  if (res.affectedRows === 0) {
    throw new NotFoundError('Barcode not found for this product');
  }
  await db.query('UPDATE products SET version = version + 1 WHERE id = ? AND business_id = ?', [
    productId,
    businessId,
  ]);
  return { deleted: true, id: barcodeId };
}

async function uploadProductImage(businessId, productId, buffer) {
  const rows = await db.query(
    'SELECT id FROM products WHERE id = ? AND business_id = ? LIMIT 1',
    [productId, businessId]
  );
  if (!rows[0]) throw new NotFoundError('Product not found');

  const saved = await saveBusinessAsset({ businessId, folder: 'products', buffer });
  await db.query(
    'UPDATE products SET image_url = ?, version = version + 1 WHERE id = ? AND business_id = ?',
    [saved.url, productId, businessId]
  );
  return saved;
}

async function bulkImportProducts(businessId, actorUserId, { csv, rows }, ipAddress) {
  const parsed = csv ? parseCsv(csv) : rows || [];
  if (parsed.length === 0) throw new BadRequestError('No product rows found to import');

  const created = [];
  const errors = [];

  for (let i = 0; i < parsed.length; i += 1) {
    const r = parsed[i];
    try {
      const name = (r.name || r.product_name || '').trim();
      if (!name) throw new BadRequestError('Missing product name');
      const sellingPaise = Math.round(Number(r.selling_price || r.price || 0) * 100);
      const purchasePaise = Math.round(Number(r.purchase_price || 0) * 100);
      const gstBps = Math.round(Number(r.gst_rate || r.gst || 0) * 100);

      const item = await createProduct(
        businessId,
        actorUserId,
        {
          name,
          itemType: (r.product_type || r.item_type || 'PRODUCT').toUpperCase() === 'SERVICE' ? 'SERVICE' : 'PRODUCT',
          sku: r.sku || null,
          hsnSac: r.hsn_sac || r.hsn || null,
          barcode: r.barcode || null,
          purchasePricePaise: purchasePaise,
          sellingPricePaise: sellingPaise,
          gstRateBps: gstBps,
          stockQty: Number(r.stock_quantity || r.stock || 0),
          minStockAlert: Number(r.minimum_stock || 0),
          isTaxInclusive: String(r.tax_inclusive || '').toLowerCase() === 'true',
        },
        ipAddress
      );
      created.push(item.id);
    } catch (err) {
      errors.push({ row: i + 1, message: err.message });
    }
  }

  return { importedCount: created.length, errorCount: errors.length, errors };
}

async function exportProductsCsv(businessId) {
  const rows = await db.query(
    `SELECT p.*, c.name AS category_name, u.code AS unit_code,
            (SELECT pb.barcode FROM product_barcodes pb WHERE pb.product_id = p.id AND pb.business_id = p.business_id ORDER BY pb.is_primary DESC LIMIT 1) AS primary_barcode
     FROM products p
     LEFT JOIN product_categories c ON c.id = p.category_id AND c.business_id = p.business_id
     LEFT JOIN units u ON u.id = p.unit_id
     WHERE p.business_id = ?
     ORDER BY p.name ASC`,
    [businessId]
  );

  return toCsv(
    [
      { label: 'name', key: 'name' },
      { label: 'item_type', key: 'item_type' },
      { label: 'sku', key: 'sku' },
      { label: 'barcode', key: 'primary_barcode' },
      { label: 'category', key: 'category_name' },
      { label: 'unit', key: 'unit_code' },
      { label: 'hsn_sac', key: 'hsn_sac' },
      { label: 'purchase_price_inr', get: (r) => (Number(r.purchase_price_paise || 0) / 100).toFixed(2) },
      { label: 'selling_price_inr', get: (r) => (Number(r.selling_price_paise || 0) / 100).toFixed(2) },
      { label: 'gst_rate_percent', get: (r) => (Number(r.gst_rate_bps || 0) / 100).toFixed(2) },
      { label: 'stock_quantity', key: 'stock_qty' },
      { label: 'active', get: (r) => (r.is_active ? 'true' : 'false') },
    ],
    rows
  );
}

module.exports = {
  listProducts,
  getProductDetail,
  lookupByBarcode,
  createProduct,
  updateProduct,
  deactivateProduct,
  restoreProduct,
  listProductBarcodes,
  addProductBarcode,
  deleteProductBarcode,
  uploadProductImage,
  bulkImportProducts,
  exportProductsCsv,
};
