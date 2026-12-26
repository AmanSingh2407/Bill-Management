const express = require('express');
const authJwt = require('../../middleware/authJwt');
const validate = require('../../middleware/validate');
const authController = require('../auth/auth.controller');
const { updateProfileSchema } = require('../auth/auth.validation');

const router = express.Router();

router.get('/me', authJwt, authController.me);
router.patch('/me', authJwt, validate(updateProfileSchema), authController.updateMe);

module.exports = router;
