const express = require('express');
const multer = require('multer');
const { z } = require('zod');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const { requireEntitlement, enforceQuotaLimit } = require('../../middleware/entitlementGuard');
const validate = require('../../middleware/validate');
const { PERMISSIONS } = require('../../shared/permissions');
const templatesService = require('./templates.service');

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 5 * 1024 * 1024 },
});

const router = express.Router();
router.use(authJwt, tenantGuard);

const duplicateSchema = z.object({
  name: z.string().min(1).max(120).optional(),
});

/**
 * @swagger
 * tags:
 *   name: Templates
 *   description: Custom visual invoice designer, presets, versioning, assets, and live preview
 */

router.get('/', requirePermission(PERMISSIONS.TEMPLATES_READ), async (req, res, next) => {
  try {
    const items = await templatesService.listTemplates(req.tenant.businessId);
    res.json({ success: true, data: { items, presets: templatesService.listPresets() } });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/',
  requirePermission(PERMISSIONS.TEMPLATES_WRITE),
  requireEntitlement('invoice.custom_designer'),
  enforceQuotaLimit('templates'),
  async (req, res, next) => {
  try {
    const created = await templatesService.createTemplate(
      req.tenant.businessId,
      req.user.id,
      req.body,
      req.ip
    );
    res.status(201).json({ success: true, data: created });
  } catch (err) {
    next(err);
  }
});

router.post('/validate', requirePermission(PERMISSIONS.TEMPLATES_READ), (req, res, next) => {
  try {
    const validated = templatesService.validateAndNormalizeTemplate(req.body);
    res.json({ success: true, data: { valid: true, config: validated } });
  } catch (err) {
    next(err);
  }
});

router.post('/preview', requirePermission(PERMISSIONS.TEMPLATES_READ), (req, res, next) => {
  try {
    const result = templatesService.previewTemplate(req.body?.config || req.body, req.body?.sampleInvoice || null);
    res.json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/assets',
  requirePermission(PERMISSIONS.TEMPLATES_WRITE),
  upload.single('file'),
  async (req, res, next) => {
    try {
      const saved = await templatesService.uploadTemplateAsset(
        req.tenant.businessId,
        req.user.id,
        req.body?.assetType || 'LOGO',
        req.body?.templateId || null,
        req.file?.buffer,
        req.ip
      );
      res.status(201).json({ success: true, data: saved });
    } catch (err) {
      next(err);
    }
  }
);

router.get('/:id', requirePermission(PERMISSIONS.TEMPLATES_READ), async (req, res, next) => {
  try {
    const tpl = await templatesService.getTemplateById(req.tenant.businessId, req.params.id);
    res.json({ success: true, data: tpl });
  } catch (err) {
    next(err);
  }
});

router.put('/:id', requirePermission(PERMISSIONS.TEMPLATES_WRITE), async (req, res, next) => {
  try {
    const updated = await templatesService.updateTemplate(
      req.tenant.businessId,
      req.params.id,
      req.user.id,
      req.body,
      req.ip
    );
    res.json({ success: true, data: updated });
  } catch (err) {
    next(err);
  }
});

router.delete('/:id', requirePermission(PERMISSIONS.TEMPLATES_WRITE), async (req, res, next) => {
  try {
    const result = await templatesService.deleteTemplate(
      req.tenant.businessId,
      req.params.id,
      req.user.id,
      req.ip
    );
    res.json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
});

router.post(
  '/:id/duplicate',
  requirePermission(PERMISSIONS.TEMPLATES_WRITE),
  validate(duplicateSchema),
  async (req, res, next) => {
    try {
      const dup = await templatesService.duplicateTemplate(
        req.tenant.businessId,
        req.params.id,
        req.user.id,
        req.body?.name,
        req.ip
      );
      res.status(201).json({ success: true, data: dup });
    } catch (err) {
      next(err);
    }
  }
);

router.post(
  '/:id/set-default',
  requirePermission(PERMISSIONS.TEMPLATES_WRITE),
  async (req, res, next) => {
    try {
      const updated = await templatesService.setDefaultTemplate(
        req.tenant.businessId,
        req.params.id,
        req.user.id,
        req.ip
      );
      res.json({ success: true, data: updated });
    } catch (err) {
      next(err);
    }
  }
);

router.get('/:id/versions', requirePermission(PERMISSIONS.TEMPLATES_READ), async (req, res, next) => {
  try {
    const versions = await templatesService.listTemplateVersions(req.tenant.businessId, req.params.id);
    res.json({ success: true, data: versions });
  } catch (err) {
    next(err);
  }
});

router.post('/:id/versions', requirePermission(PERMISSIONS.TEMPLATES_WRITE), async (req, res, next) => {
  try {
    const updated = await templatesService.createTemplateVersion(
      req.tenant.businessId,
      req.params.id,
      req.user.id,
      req.body,
      req.ip
    );
    res.status(201).json({ success: true, data: updated });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
