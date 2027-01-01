const express = require('express');
const multer = require('multer');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const { enforceQuotaLimit } = require('../../middleware/entitlementGuard');
const validate = require('../../middleware/validate');
const { PERMISSIONS } = require('../../shared/permissions');
const controller = require('./businesses.controller');
const schemas = require('./businesses.validation');
const templatesService = require('../templates/templates.service');

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 5 * 1024 * 1024 },
});

const router = express.Router();

router.use(authJwt);

/**
 * @swagger
 * tags:
 *   name: Businesses
 *   description: Multi-business management, tenant switching, settings, and employee RBAC
 */

/**
 * @swagger
 * /businesses:
 *   get:
 *     summary: List all businesses accessible by the authenticated user
 *     tags: [Businesses]
 *     responses:
 *       200:
 *         description: List of user businesses
 */
router.get('/', controller.list);

/**
 * @swagger
 * /businesses:
 *   post:
 *     summary: Create a new business with isolated tenant context
 *     tags: [Businesses]
 *     responses:
 *       201:
 *         description: Created business details
 */
router.post('/', enforceQuotaLimit('businesses'), validate(schemas.createBusinessSchema), controller.create);

router.get('/:id', tenantGuard, requirePermission(PERMISSIONS.BUSINESS_READ), controller.getOne);
router.post('/:id/switch', tenantGuard, requirePermission(PERMISSIONS.BUSINESS_READ), controller.switchBusiness);
router.patch(
  '/:id',
  tenantGuard,
  requirePermission(PERMISSIONS.BUSINESS_WRITE),
  validate(schemas.updateBusinessSchema),
  controller.update
);

router.post(
  '/:id/logo',
  tenantGuard,
  requirePermission(PERMISSIONS.BUSINESS_WRITE),
  upload.single('file'),
  controller.uploadAsset('logo')
);
router.post(
  '/:id/signature',
  tenantGuard,
  requirePermission(PERMISSIONS.SETTINGS_WRITE),
  upload.single('file'),
  controller.uploadAsset('signature')
);
router.post(
  '/:id/stamp',
  tenantGuard,
  requirePermission(PERMISSIONS.SETTINGS_WRITE),
  upload.single('file'),
  controller.uploadAsset('stamp')
);

router.get('/:id/members', tenantGuard, requirePermission(PERMISSIONS.MEMBERS_MANAGE), controller.listMembers);
router.post(
  '/:id/members',
  tenantGuard,
  requirePermission(PERMISSIONS.MEMBERS_MANAGE),
  validate(schemas.addMemberSchema),
  controller.addMember
);
router.patch(
  '/:id/members/:memberId',
  tenantGuard,
  requirePermission(PERMISSIONS.MEMBERS_MANAGE),
  validate(schemas.updateMemberSchema),
  controller.updateMember
);
router.delete(
  '/:id/members/:memberId',
  tenantGuard,
  requirePermission(PERMISSIONS.MEMBERS_MANAGE),
  controller.removeMember
);

router.get('/:id/audit-logs', tenantGuard, requirePermission(PERMISSIONS.AUDIT_READ), controller.listAuditLogs);
router.get('/:id/templates', tenantGuard, requirePermission(PERMISSIONS.TEMPLATES_READ), async (req, res, next) => {
  try {
    const items = await templatesService.listTemplates(req.tenant.businessId);
    res.json({ success: true, data: { items, presets: templatesService.listPresets() } });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
