const service = require('./products.service');

async function list(req, res, next) {
  try {
    const result = await service.listProducts(req.tenant.businessId, req.query);
    res.json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
}

async function getOne(req, res, next) {
  try {
    const item = await service.getProductDetail(req.tenant.businessId, req.params.id);
    res.json({ success: true, data: item });
  } catch (err) {
    next(err);
  }
}

async function lookupBarcode(req, res, next) {
  try {
    const item = await service.lookupByBarcode(req.tenant.businessId, req.params.barcode);
    res.json({ success: true, data: item });
  } catch (err) {
    next(err);
  }
}

async function create(req, res, next) {
  try {
    const item = await service.createProduct(req.tenant.businessId, req.user.id, req.body, req.ip);
    res.status(201).json({ success: true, data: item });
  } catch (err) {
    next(err);
  }
}

async function update(req, res, next) {
  try {
    const item = await service.updateProduct(
      req.tenant.businessId,
      req.params.id,
      req.user.id,
      req.body,
      req.ip
    );
    res.json({ success: true, data: item });
  } catch (err) {
    next(err);
  }
}

async function remove(req, res, next) {
  try {
    const result = await service.deactivateProduct(
      req.tenant.businessId,
      req.params.id,
      req.user.id,
      req.ip
    );
    res.json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
}

async function restore(req, res, next) {
  try {
    const item = await service.restoreProduct(
      req.tenant.businessId,
      req.params.id,
      req.user.id,
      req.ip
    );
    res.json({ success: true, data: item });
  } catch (err) {
    next(err);
  }
}

async function listBarcodes(req, res, next) {
  try {
    const items = await service.listProductBarcodes(req.tenant.businessId, req.params.id);
    res.json({ success: true, data: items });
  } catch (err) {
    next(err);
  }
}

async function addBarcode(req, res, next) {
  try {
    const item = await service.addProductBarcode(req.tenant.businessId, req.params.id, req.body);
    res.status(201).json({ success: true, data: item });
  } catch (err) {
    next(err);
  }
}

async function deleteBarcode(req, res, next) {
  try {
    const result = await service.deleteProductBarcode(
      req.tenant.businessId,
      req.params.id,
      req.params.barcodeId
    );
    res.json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
}

async function uploadImage(req, res, next) {
  try {
    const saved = await service.uploadProductImage(
      req.tenant.businessId,
      req.params.id,
      req.file?.buffer
    );
    res.json({ success: true, data: saved });
  } catch (err) {
    next(err);
  }
}

async function bulkImport(req, res, next) {
  try {
    const result = await service.bulkImportProducts(
      req.tenant.businessId,
      req.user.id,
      req.body,
      req.ip
    );
    res.status(201).json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
}

async function exportCsv(req, res, next) {
  try {
    const csv = await service.exportProductsCsv(req.tenant.businessId);
    res.setHeader('Content-Type', 'text/csv; charset=utf-8');
    res.setHeader('Content-Disposition', 'attachment; filename="products.csv"');
    res.send(csv);
  } catch (err) {
    next(err);
  }
}

module.exports = {
  list,
  getOne,
  lookupBarcode,
  create,
  update,
  remove,
  restore,
  listBarcodes,
  addBarcode,
  deleteBarcode,
  uploadImage,
  bulkImport,
  exportCsv,
};
