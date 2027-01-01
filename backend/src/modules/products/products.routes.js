const express = require('express');
const multer = require('multer');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const { enforceQuotaLimit } = require('../../middleware/entitlementGuard');
const validate = require('../../middleware/validate');
const { PERMISSIONS } = require('../../shared/permissions');
const controller = require('./products.controller');
const schemas = require('./products.validation');

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 5 * 1024 * 1024 },
});

const router = express.Router();
router.use(authJwt, tenantGuard);

/**
 * @swagger
 * tags:
 *   name: Products
 *   description: Product & service catalog, multi-barcode lookup, bulk CSV import/export
 */

/**
 * @swagger
 * /products/barcode/{barcode}:
 *   get:
 *     summary: Lookup a product in the active business by barcode
 *     tags: [Products]
 *     parameters:
 *       - in: header
 *         name: X-Business-Id
 *         required: true
 *         schema:
 *           type: string
 *       - in: path
 *         name: barcode
 *         required: true
 *         schema:
 *           type: string
 *     responses:
 *       200:
 *         description: Matching product details
 *       404:
 *         description: Barcode not found
 */
router.get('/barcode/:barcode', requirePermission(PERMISSIONS.PRODUCTS_READ), controller.lookupBarcode);
router.get('/export', requirePermission(PERMISSIONS.PRODUCTS_READ), controller.exportCsv);
router.post(
  '/bulk-import',
  requirePermission(PERMISSIONS.PRODUCTS_WRITE),
  validate(schemas.bulkImportProductsSchema),
  controller.bulkImport
);

router.get('/', requirePermission(PERMISSIONS.PRODUCTS_READ), controller.list);
router.post(
  '/',
  requirePermission(PERMISSIONS.PRODUCTS_WRITE),
  enforceQuotaLimit('products'),
  validate(schemas.createProductSchema),
  controller.create
);
router.get('/:id', requirePermission(PERMISSIONS.PRODUCTS_READ), controller.getOne);
router.put(
  '/:id',
  requirePermission(PERMISSIONS.PRODUCTS_WRITE),
  validate(schemas.updateProductSchema),
  controller.update
);
router.delete('/:id', requirePermission(PERMISSIONS.PRODUCTS_WRITE), controller.remove);
router.post('/:id/restore', requirePermission(PERMISSIONS.PRODUCTS_WRITE), controller.restore);
router.post(
  '/:id/image',
  requirePermission(PERMISSIONS.PRODUCTS_WRITE),
  upload.single('file'),
  controller.uploadImage
);

router.get('/:id/barcodes', requirePermission(PERMISSIONS.PRODUCTS_READ), controller.listBarcodes);
router.post(
  '/:id/barcodes',
  requirePermission(PERMISSIONS.PRODUCTS_WRITE),
  validate(schemas.addBarcodeSchema),
  controller.addBarcode
);
router.delete(
  '/:id/barcodes/:barcodeId',
  requirePermission(PERMISSIONS.PRODUCTS_WRITE),
  controller.deleteBarcode
);

module.exports = router;
