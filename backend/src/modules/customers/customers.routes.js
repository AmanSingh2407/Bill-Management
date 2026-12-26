const express = require('express');
const authJwt = require('../../middleware/authJwt');
const { tenantGuard, requirePermission } = require('../../middleware/tenantGuard');
const validate = require('../../middleware/validate');
const { PERMISSIONS } = require('../../shared/permissions');
const controller = require('./customers.controller');
const schemas = require('./customers.validation');

const router = express.Router();

router.use(authJwt, tenantGuard);

/**
 * @swagger
 * tags:
 *   name: Customers
 *   description: Multi-tenant customer management, addresses, ledger, and CSV import/export
 */

/**
 * @swagger
 * /customers:
 *   get:
 *     summary: List customers for the active business with search, filter, sort, and pagination
 *     tags: [Customers]
 *     parameters:
 *       - in: header
 *         name: X-Business-Id
 *         required: true
 *         schema:
 *           type: string
 *     responses:
 *       200:
 *         description: Paginated customer list
 */
router.get('/', requirePermission(PERMISSIONS.CUSTOMERS_READ), controller.list);
router.get('/export', requirePermission(PERMISSIONS.CUSTOMERS_READ), controller.exportCsv);
router.post(
  '/bulk-import',
  requirePermission(PERMISSIONS.CUSTOMERS_WRITE),
  validate(schemas.bulkImportSchema),
  controller.bulkImport
);
router.post(
  '/',
  requirePermission(PERMISSIONS.CUSTOMERS_WRITE),
  validate(schemas.createCustomerSchema),
  controller.create
);
router.get('/:id', requirePermission(PERMISSIONS.CUSTOMERS_READ), controller.getOne);
router.put(
  '/:id',
  requirePermission(PERMISSIONS.CUSTOMERS_WRITE),
  validate(schemas.updateCustomerSchema),
  controller.update
);
router.delete('/:id', requirePermission(PERMISSIONS.CUSTOMERS_WRITE), controller.remove);
router.post('/:id/restore', requirePermission(PERMISSIONS.CUSTOMERS_WRITE), controller.restore);
router.get('/:id/ledger', requirePermission(PERMISSIONS.CUSTOMERS_READ), controller.ledger);
router.get('/:id/invoices', requirePermission(PERMISSIONS.INVOICES_READ), controller.invoices);

module.exports = router;
