const express = require('express');
const authJwt = require('../../middleware/authJwt');
const validate = require('../../middleware/validate');
const { authLimiter } = require('../../middleware/rateLimiter');
const controller = require('./auth.controller');
const schemas = require('./auth.validation');

const router = express.Router();

/**
 * @swagger
 * tags:
 *   name: Auth
 *   description: Authentication, OTP verification, JWT refresh rotation, and device registration
 */

/**
 * @swagger
 * /auth/register:
 *   post:
 *     summary: Register a new user via email and/or mobile phone
 *     tags: [Auth]
 *     security: []
 *     responses:
 *       201:
 *         description: User registered and session tokens issued
 */
router.post('/register', authLimiter, validate(schemas.registerSchema), controller.register);

/**
 * @swagger
 * /auth/login:
 *   post:
 *     summary: Login with email or phone and password
 *     tags: [Auth]
 *     security: []
 *     responses:
 *       200:
 *         description: Authenticated session tokens
 */
router.post('/login', authLimiter, validate(schemas.loginSchema), controller.login);

router.post('/otp/send', authLimiter, validate(schemas.sendOtpSchema), controller.sendOtp);
router.post('/otp/verify', authLimiter, validate(schemas.verifyOtpSchema), controller.verifyOtp);
router.post('/forgot-password', authLimiter, validate(schemas.forgotPasswordSchema), controller.forgotPassword);
router.post('/reset-password', authLimiter, validate(schemas.resetPasswordSchema), controller.resetPassword);
router.post('/refresh', authLimiter, validate(schemas.refreshSchema), controller.refresh);

router.post('/logout', authJwt, controller.logout);
router.get('/me', authJwt, controller.me);
router.patch('/me', authJwt, validate(schemas.updateProfileSchema), controller.updateMe);
router.post('/devices', authJwt, validate(schemas.registerDeviceSchema), controller.registerDevice);

module.exports = router;
