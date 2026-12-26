const { z } = require('zod');

const deviceSchema = z
  .object({
    deviceUuid: z.string().min(4).max(100),
    deviceName: z.string().max(150).optional(),
    platform: z.enum(['ANDROID', 'IOS', 'WEB', 'WINDOWS', 'MACOS', 'LINUX']).default('ANDROID'),
    appVersion: z.string().max(40).optional(),
    fcmToken: z.string().max(500).optional(),
  })
  .optional();

const registerSchema = z
  .object({
    fullName: z.string().trim().min(2).max(150),
    email: z.string().trim().email().optional(),
    phone: z
      .string()
      .trim()
      .regex(/^\+?[0-9]{8,15}$/, 'Invalid phone number')
      .optional(),
    password: z.string().min(8).max(128),
    device: deviceSchema,
  })
  .refine((data) => Boolean(data.email || data.phone), {
    message: 'Either email or phone is required',
  });

const loginSchema = z.object({
  identifier: z.string().trim().min(3).max(255),
  password: z.string().min(1).max(128),
  device: deviceSchema,
});

const sendOtpSchema = z.object({
  identifier: z.string().trim().min(3).max(255),
  channel: z.enum(['EMAIL', 'PHONE']),
  purpose: z.enum(['REGISTER', 'LOGIN', 'RESET_PASSWORD', 'VERIFY_CONTACT']),
});

const verifyOtpSchema = z.object({
  identifier: z.string().trim().min(3).max(255),
  purpose: z.enum(['REGISTER', 'LOGIN', 'RESET_PASSWORD', 'VERIFY_CONTACT']),
  otp: z.string().trim().regex(/^[0-9]{6}$/, 'OTP must be 6 digits'),
  device: deviceSchema,
});

const refreshSchema = z.object({
  refreshToken: z.string().min(20),
});

const forgotPasswordSchema = z.object({
  identifier: z.string().trim().min(3).max(255),
  channel: z.enum(['EMAIL', 'PHONE']).default('EMAIL'),
});

const resetPasswordSchema = z.object({
  identifier: z.string().trim().min(3).max(255),
  otp: z.string().trim().regex(/^[0-9]{6}$/),
  newPassword: z.string().min(8).max(128),
});

const updateProfileSchema = z.object({
  fullName: z.string().trim().min(2).max(150).optional(),
  email: z.string().trim().email().optional(),
  phone: z
    .string()
    .trim()
    .regex(/^\+?[0-9]{8,15}$/)
    .optional(),
});

const registerDeviceSchema = z.object({
  deviceUuid: z.string().min(4).max(100),
  deviceName: z.string().max(150).optional(),
  platform: z.enum(['ANDROID', 'IOS', 'WEB', 'WINDOWS', 'MACOS', 'LINUX']).default('ANDROID'),
  appVersion: z.string().max(40).optional(),
  fcmToken: z.string().max(500).optional(),
});

module.exports = {
  registerSchema,
  loginSchema,
  sendOtpSchema,
  verifyOtpSchema,
  refreshSchema,
  forgotPasswordSchema,
  resetPasswordSchema,
  updateProfileSchema,
  registerDeviceSchema,
};
