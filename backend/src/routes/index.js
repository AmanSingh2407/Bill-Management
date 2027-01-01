const express = require('express');
const authRoutes = require('../modules/auth/auth.routes');
const usersRoutes = require('../modules/users/users.routes');
const businessesRoutes = require('../modules/businesses/businesses.routes');
const customersRoutes = require('../modules/customers/customers.routes');
const productsRoutes = require('../modules/products/products.routes');
const categoriesRoutes = require('../modules/categories/categories.routes');
const { categoriesRouter: businessCategoriesRoutes, modulesRouter: businessModulesRoutes } = require('../modules/categories/businessCategories.routes');
const customFieldsRoutes = require('../modules/customFields/customFields.routes');
const expensesRoutes = require('../modules/expenses/expenses.routes');
const reportsRoutes = require('../modules/reports/reports.routes');
const { plansRouter, subscriptionsRouter, entitlementsRouter, usageRouter } = require('../modules/subscriptions/subscriptions.routes');
const unitsRoutes = require('../modules/units/units.routes');
const taxRatesRoutes = require('../modules/gst/taxRates.routes');
const gstRoutes = require('../modules/gst/gst.routes');
const invoicesRoutes = require('../modules/invoices/invoices.routes');
const quotationsRoutes = require('../modules/quotations/quotations.routes');
const templatesRoutes = require('../modules/templates/templates.routes');
const syncRoutes = require('../modules/synchronization/sync.routes');
const suppliersRoutes = require('../modules/suppliers/suppliers.routes');
const inventoryRoutes = require('../modules/inventory/inventory.routes');
const purchasesRoutes = require('../modules/purchases/purchases.routes');
const posRoutes = require('../modules/pos/pos.routes');
const { branchesRouter, warehousesRouter } = require('../modules/branches/branches.routes');
const accountingRoutes = require('../modules/accounting/accounting.routes');
const { loyaltyRouter, notificationsRouter, supportRouter } = require('../modules/engagement/engagement.routes');

const router = express.Router();

router.get('/health', (_req, res) => {
  res.json({
    success: true,
    data: {
      status: 'ok',
      service: 'smart-billing-api',
      timestamp: new Date().toISOString(),
    },
  });
});

router.use('/auth', authRoutes);
router.use('/users', usersRoutes);
router.use('/businesses', businessesRoutes);
router.use('/business-categories', businessCategoriesRoutes);
router.use('/business-modules', businessModulesRoutes);
router.use('/custom-fields', customFieldsRoutes);
router.use('/plans', plansRouter);
router.use('/subscriptions', subscriptionsRouter);
router.use('/entitlements', entitlementsRouter);
router.use('/usage', usageRouter);
router.use('/expenses', expensesRoutes);
router.use('/reports', reportsRoutes);
router.use('/customers', customersRoutes);
router.use('/products', productsRoutes);
router.use('/categories', categoriesRoutes);
router.use('/units', unitsRoutes);
router.use('/tax-rates', taxRatesRoutes);
router.use('/gst', gstRoutes);
router.use('/invoices', invoicesRoutes);
router.use('/quotations', quotationsRoutes);
router.use('/templates', templatesRoutes);
router.use('/sync', syncRoutes);
router.use('/suppliers', suppliersRoutes);
router.use('/inventory', inventoryRoutes);
router.use('/purchases', purchasesRoutes);
router.use('/pos', posRoutes);
router.use('/branches', branchesRouter);
router.use('/warehouses', warehousesRouter);
router.use('/accounting', accountingRoutes);
router.use('/loyalty', loyaltyRouter);
router.use('/notifications', notificationsRouter);
router.use('/support', supportRouter);

module.exports = router;
