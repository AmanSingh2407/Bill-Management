const businessService = require('./businesses.service');

async function list(req, res, next) {
  try {
    const businesses = await businessService.listUserBusinesses(req.user.id);
    res.json({ success: true, data: businesses });
  } catch (err) {
    next(err);
  }
}

async function create(req, res, next) {
  try {
    const business = await businessService.createBusiness(req.user.id, req.body, req.ip);
    res.status(201).json({ success: true, data: business });
  } catch (err) {
    next(err);
  }
}

async function getOne(req, res, next) {
  try {
    const business = await businessService.getBusinessDetail(req.tenant.businessId, req.tenant);
    res.json({ success: true, data: business });
  } catch (err) {
    next(err);
  }
}

async function switchBusiness(req, res, next) {
  try {
    const business = await businessService.getBusinessDetail(req.tenant.businessId, req.tenant);
    res.json({
      success: true,
      data: {
        activeBusiness: business,
        role: req.tenant.role,
        permissions: req.tenant.permissions,
      },
    });
  } catch (err) {
    next(err);
  }
}

async function update(req, res, next) {
  try {
    const business = await businessService.updateBusiness(
      req.tenant.businessId,
      req.user.id,
      req.tenant,
      req.body,
      req.ip
    );
    res.json({ success: true, data: business });
  } catch (err) {
    next(err);
  }
}

function uploadAsset(assetType) {
  return async (req, res, next) => {
    try {
      const saved = await businessService.uploadBusinessImage(
        req.tenant.businessId,
        req.user.id,
        assetType,
        req.file?.buffer,
        req.ip
      );
      res.json({ success: true, data: saved });
    } catch (err) {
      next(err);
    }
  };
}

async function listMembers(req, res, next) {
  try {
    const members = await businessService.listMembers(req.tenant.businessId);
    res.json({ success: true, data: members });
  } catch (err) {
    next(err);
  }
}

async function addMember(req, res, next) {
  try {
    const member = await businessService.addMember(req.tenant.businessId, req.user.id, req.body, req.ip);
    res.status(201).json({ success: true, data: member });
  } catch (err) {
    next(err);
  }
}

async function updateMember(req, res, next) {
  try {
    const member = await businessService.updateMember(
      req.tenant.businessId,
      req.params.memberId,
      req.user.id,
      req.tenant.role,
      req.body,
      req.ip
    );
    res.json({ success: true, data: member });
  } catch (err) {
    next(err);
  }
}

async function removeMember(req, res, next) {
  try {
    const result = await businessService.removeMember(
      req.tenant.businessId,
      req.params.memberId,
      req.user.id,
      req.ip
    );
    res.json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
}

async function listAuditLogs(req, res, next) {
  try {
    const logs = await businessService.listAuditLogs(
      req.tenant.businessId,
      req.query.limit || 50,
      req.query.offset || 0
    );
    res.json({ success: true, data: logs });
  } catch (err) {
    next(err);
  }
}

module.exports = {
  list,
  create,
  getOne,
  switchBusiness,
  update,
  uploadAsset,
  listMembers,
  addMember,
  updateMember,
  removeMember,
  listAuditLogs,
};
