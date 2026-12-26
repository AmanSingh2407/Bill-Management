const service = require('./customers.service');

async function list(req, res, next) {
  try {
    const result = await service.listCustomers(req.tenant.businessId, req.query);
    res.json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
}

async function getOne(req, res, next) {
  try {
    const item = await service.getCustomerDetail(req.tenant.businessId, req.params.id);
    res.json({ success: true, data: item });
  } catch (err) {
    next(err);
  }
}

async function create(req, res, next) {
  try {
    const item = await service.createCustomer(req.tenant.businessId, req.user.id, req.body, req.ip);
    res.status(201).json({ success: true, data: item });
  } catch (err) {
    next(err);
  }
}

async function update(req, res, next) {
  try {
    const item = await service.updateCustomer(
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
    const result = await service.deactivateCustomer(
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
    const item = await service.restoreCustomer(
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

async function ledger(req, res, next) {
  try {
    const entries = await service.getCustomerLedger(req.tenant.businessId, req.params.id);
    res.json({ success: true, data: entries });
  } catch (err) {
    next(err);
  }
}

async function invoices(req, res, next) {
  try {
    const list = await service.getCustomerInvoices(req.tenant.businessId, req.params.id);
    res.json({ success: true, data: list });
  } catch (err) {
    next(err);
  }
}

async function bulkImport(req, res, next) {
  try {
    const result = await service.bulkImportCustomers(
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
    const csv = await service.exportCustomersCsv(req.tenant.businessId);
    res.setHeader('Content-Type', 'text/csv; charset=utf-8');
    res.setHeader('Content-Disposition', 'attachment; filename="customers.csv"');
    res.send(csv);
  } catch (err) {
    next(err);
  }
}

module.exports = {
  list,
  getOne,
  create,
  update,
  remove,
  restore,
  ledger,
  invoices,
  bulkImport,
  exportCsv,
};
