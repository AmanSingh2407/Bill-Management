const express = require('express');
const authRoutes = require('../modules/auth/auth.routes');
const usersRoutes = require('../modules/users/users.routes');
const businessesRoutes = require('../modules/businesses/businesses.routes');
const customersRoutes = require('../modules/customers/customers.routes');
const productsRoutes = require('../modules/products/products.routes');
const categoriesRoutes = require('../modules/categories/categories.routes');
const unitsRoutes = require('../modules/units/units.routes');
const taxRatesRoutes = require('../modules/gst/taxRates.routes');
const invoicesRoutes = require('../modules/invoices/invoices.routes');
const syncRoutes = require('../modules/synchronization/sync.routes');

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
router.use('/customers', customersRoutes);
router.use('/products', productsRoutes);
router.use('/categories', categoriesRoutes);
router.use('/units', unitsRoutes);
router.use('/tax-rates', taxRatesRoutes);
router.use('/invoices', invoicesRoutes);
router.use('/sync', syncRoutes);

module.exports = router;
