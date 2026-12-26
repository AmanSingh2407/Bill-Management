const crypto = require('crypto');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { v4: uuidv4 } = require('uuid');
const db = require('../../config/db');
const env = require('../../config/env');
const {
  BadRequestError,
  ConflictError,
  NotFoundError,
  UnauthorizedError,
} = require('../../shared/errors');

function hashToken(rawToken) {
  return crypto.createHash('sha256').update(rawToken).digest('hex');
}

function hashOtp(otp, identifier, purpose) {
  return crypto
    .createHmac('sha256', env.otp.hmacSecret)
    .update(`${identifier}:${purpose}:${otp}`)
    .digest('hex');
}

function generateSixDigitOtp() {
  return String(crypto.randomInt(100000, 1000000));
}

function signAccessToken({ user, sessionId }) {
  return jwt.sign(
    {
      sub: user.id,
      sid: sessionId,
      email: user.email || null,
      phone: user.phone || null,
      type: 'access',
    },
    env.jwt.accessSecret,
    { expiresIn: env.jwt.accessExpiresIn }
  );
}

function signRefreshToken({ userId, sessionId, familyId }) {
  return jwt.sign(
    {
      sub: userId,
      sid: sessionId,
      fid: familyId,
      jti: uuidv4(),
      type: 'refresh',
    },
    env.jwt.refreshSecret,
    { expiresIn: `${env.jwt.refreshExpiresDays}d` }
  );
}

function sanitizeUser(user) {
  return {
    id: user.id,
    fullName: user.full_name,
    email: user.email,
    phone: user.phone,
    isEmailVerified: Boolean(user.is_email_verified),
    isPhoneVerified: Boolean(user.is_phone_verified),
    avatarUrl: user.avatar_url,
    lastLoginAt: user.last_login_at,
    createdAt: user.created_at,
  };
}

async function upsertDevice(conn, userId, device) {
  if (!device || !device.deviceUuid) {
    return null;
  }
  const [existing] = await conn.execute(
    'SELECT id FROM device_registry WHERE user_id = ? AND device_uuid = ? LIMIT 1',
    [userId, device.deviceUuid]
  );

  if (existing.length > 0) {
    const deviceId = existing[0].id;
    await conn.execute(
      `UPDATE device_registry
       SET device_name = COALESCE(?, device_name),
           platform = COALESCE(?, platform),
           app_version = COALESCE(?, app_version),
           fcm_token = COALESCE(?, fcm_token),
           last_seen_at = NOW(3),
           is_active = 1
       WHERE id = ?`,
      [
        device.deviceName || null,
        device.platform || null,
        device.appVersion || null,
        device.fcmToken || null,
        deviceId,
      ]
    );
    return deviceId;
  }

  const deviceId = uuidv4();
  await conn.execute(
    `INSERT INTO device_registry (id, user_id, device_uuid, device_name, platform, app_version, fcm_token)
     VALUES (?, ?, ?, ?, ?, ?, ?)`,
    [
      deviceId,
      userId,
      device.deviceUuid,
      device.deviceName || null,
      device.platform || 'ANDROID',
      device.appVersion || null,
      device.fcmToken || null,
    ]
  );
  return deviceId;
}

async function issueSessionTokens(conn, { user, deviceId = null, familyId = null, ipAddress = null, userAgent = null }) {
  const sessionId = uuidv4();
  const tokenFamilyId = familyId || uuidv4();
  const accessToken = signAccessToken({ user, sessionId });
  const refreshToken = signRefreshToken({ userId: user.id, sessionId, familyId: tokenFamilyId });
  const refreshHash = hashToken(refreshToken);
  const expiresAt = new Date(Date.now() + env.jwt.refreshExpiresDays * 24 * 60 * 60 * 1000);

  await conn.execute(
    `INSERT INTO user_sessions (id, user_id, device_id, token_family_id, refresh_token_hash, ip_address, user_agent, expires_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
    [sessionId, user.id, deviceId, tokenFamilyId, refreshHash, ipAddress, userAgent ? userAgent.slice(0, 500) : null, expiresAt]
  );

  return {
    sessionId,
    accessToken,
    refreshToken,
    expiresIn: env.jwt.accessExpiresIn,
  };
}

async function register({ fullName, email, phone, password, device, ipAddress, userAgent }) {
  const normalizedEmail = email ? email.toLowerCase() : null;
  const normalizedPhone = phone || null;

  return db.withTransaction(async (conn) => {
    if (normalizedEmail) {
      const [dupEmail] = await conn.execute('SELECT id FROM users WHERE email = ? LIMIT 1', [normalizedEmail]);
      if (dupEmail.length > 0) {
        throw new ConflictError('An account with this email already exists', null, 'EMAIL_EXISTS');
      }
    }
    if (normalizedPhone) {
      const [dupPhone] = await conn.execute('SELECT id FROM users WHERE phone = ? LIMIT 1', [normalizedPhone]);
      if (dupPhone.length > 0) {
        throw new ConflictError('An account with this phone number already exists', null, 'PHONE_EXISTS');
      }
    }

    const userId = uuidv4();
    const passwordHash = await bcrypt.hash(password, 12);

    await conn.execute(
      `INSERT INTO users (id, full_name, email, phone, password_hash, last_login_at)
       VALUES (?, ?, ?, ?, ?, NOW(3))`,
      [userId, fullName, normalizedEmail, normalizedPhone, passwordHash]
    );

    const [freePlans] = await conn.execute("SELECT id FROM subscription_plans WHERE code = 'FREE' LIMIT 1");
    if (freePlans.length > 0) {
      await conn.execute(
        `INSERT INTO subscriptions (id, user_id, plan_id, status, billing_cycle, starts_at)
         VALUES (?, ?, ?, 'TRIAL', 'MONTHLY', NOW(3))`,
        [uuidv4(), userId, freePlans[0].id]
      );
    }

    const deviceId = await upsertDevice(conn, userId, device);
    const [users] = await conn.execute('SELECT * FROM users WHERE id = ?', [userId]);
    const user = users[0];
    const tokens = await issueSessionTokens(conn, { user, deviceId, ipAddress, userAgent });

    return {
      user: sanitizeUser(user),
      deviceId,
      tokens,
    };
  });
}

async function login({ identifier, password, device, ipAddress, userAgent }) {
  const normalized = identifier.includes('@') ? identifier.toLowerCase() : identifier;

  return db.withTransaction(async (conn) => {
    const [rows] = await conn.execute(
      'SELECT * FROM users WHERE (email = ? OR phone = ?) LIMIT 1',
      [normalized, normalized]
    );
    const user = rows[0];
    if (!user || !user.is_active) {
      throw new UnauthorizedError('Invalid credentials', 'INVALID_CREDENTIALS');
    }

    const valid = await bcrypt.compare(password, user.password_hash);
    if (!valid) {
      throw new UnauthorizedError('Invalid credentials', 'INVALID_CREDENTIALS');
    }

    await conn.execute('UPDATE users SET last_login_at = NOW(3) WHERE id = ?', [user.id]);
    const deviceId = await upsertDevice(conn, user.id, device);
    const tokens = await issueSessionTokens(conn, { user, deviceId, ipAddress, userAgent });

    return {
      user: sanitizeUser(user),
      deviceId,
      tokens,
    };
  });
}

async function sendOtp({ identifier, channel, purpose }) {
  const normalized = channel === 'EMAIL' ? identifier.toLowerCase() : identifier;
  const users = await db.query('SELECT id FROM users WHERE email = ? OR phone = ? LIMIT 1', [normalized, normalized]);
  const userId = users[0]?.id || null;

  if (purpose === 'RESET_PASSWORD' && !userId) {
    // Prevent account enumeration while keeping consistent API shape.
    return { sent: true, expiresInMinutes: env.otp.expiresMinutes };
  }

  const otp = generateSixDigitOtp();
  const otpHash = hashOtp(otp, normalized, purpose);
  const expiresAt = new Date(Date.now() + env.otp.expiresMinutes * 60 * 1000);

  await db.query(
    `INSERT INTO otp_verifications (id, user_id, identifier, channel, purpose, otp_hash, expires_at)
     VALUES (?, ?, ?, ?, ?, ?, ?)`,
    [uuidv4(), userId, normalized, channel, purpose, otpHash, expiresAt]
  );

  return {
    sent: true,
    expiresInMinutes: env.otp.expiresMinutes,
    ...(env.nodeEnv !== 'production' ? { devOtp: otp } : {}),
  };
}

async function verifyOtp({ identifier, purpose, otp, device, ipAddress, userAgent }) {
  const normalized = identifier.includes('@') ? identifier.toLowerCase() : identifier;

  return db.withTransaction(async (conn) => {
    const [records] = await conn.execute(
      `SELECT * FROM otp_verifications
       WHERE identifier = ? AND purpose = ? AND consumed_at IS NULL
       ORDER BY created_at DESC LIMIT 1`,
      [normalized, purpose]
    );

    const record = records[0];
    if (!record || new Date(record.expires_at) < new Date()) {
      throw new BadRequestError('OTP is invalid or expired', null, 'OTP_INVALID');
    }
    if (record.attempts >= 5) {
      throw new BadRequestError('Maximum OTP attempts exceeded', null, 'OTP_LOCKED');
    }

    const expectedHash = hashOtp(otp, normalized, purpose);
    const matched = crypto.timingSafeEqual(Buffer.from(expectedHash), Buffer.from(record.otp_hash));

    if (!matched) {
      await conn.execute('UPDATE otp_verifications SET attempts = attempts + 1 WHERE id = ?', [record.id]);
      throw new BadRequestError('Incorrect OTP code', null, 'OTP_MISMATCH');
    }

    await conn.execute('UPDATE otp_verifications SET consumed_at = NOW(3) WHERE id = ?', [record.id]);

    if (record.user_id) {
      if (record.channel === 'EMAIL') {
        await conn.execute('UPDATE users SET is_email_verified = 1 WHERE id = ?', [record.user_id]);
      } else {
        await conn.execute('UPDATE users SET is_phone_verified = 1 WHERE id = ?', [record.user_id]);
      }

      if (purpose === 'LOGIN') {
        const [users] = await conn.execute('SELECT * FROM users WHERE id = ?', [record.user_id]);
        const user = users[0];
        if (!user || !user.is_active) {
          throw new UnauthorizedError('User account inactive');
        }
        const deviceId = await upsertDevice(conn, user.id, device);
        const tokens = await issueSessionTokens(conn, { user, deviceId, ipAddress, userAgent });
        return { verified: true, user: sanitizeUser(user), tokens };
      }
    }

    return { verified: true };
  });
}

async function resetPassword({ identifier, otp, newPassword }) {
  const normalized = identifier.includes('@') ? identifier.toLowerCase() : identifier;

  return db.withTransaction(async (conn) => {
    const [records] = await conn.execute(
      `SELECT * FROM otp_verifications
       WHERE identifier = ? AND purpose = 'RESET_PASSWORD' AND consumed_at IS NULL
       ORDER BY created_at DESC LIMIT 1`,
      [normalized]
    );
    const record = records[0];
    if (!record || new Date(record.expires_at) < new Date() || record.attempts >= 5) {
      throw new BadRequestError('OTP is invalid or expired', null, 'OTP_INVALID');
    }

    const expectedHash = hashOtp(otp, normalized, 'RESET_PASSWORD');
    const matched = crypto.timingSafeEqual(Buffer.from(expectedHash), Buffer.from(record.otp_hash));
    if (!matched) {
      await conn.execute('UPDATE otp_verifications SET attempts = attempts + 1 WHERE id = ?', [record.id]);
      throw new BadRequestError('Incorrect OTP code', null, 'OTP_MISMATCH');
    }

    const passwordHash = await bcrypt.hash(newPassword, 12);
    await conn.execute('UPDATE otp_verifications SET consumed_at = NOW(3) WHERE id = ?', [record.id]);
    await conn.execute('UPDATE users SET password_hash = ? WHERE id = ?', [passwordHash, record.user_id]);
    await conn.execute(
      "UPDATE user_sessions SET revoked_at = NOW(3), revoked_reason = 'PASSWORD_RESET' WHERE user_id = ? AND revoked_at IS NULL",
      [record.user_id]
    );

    return { reset: true };
  });
}

async function refreshSession({ refreshToken, ipAddress, userAgent }) {
  let payload;
  try {
    payload = jwt.verify(refreshToken, env.jwt.refreshSecret);
  } catch (err) {
    throw new UnauthorizedError('Invalid or expired refresh token', 'REFRESH_INVALID');
  }

  if (payload.type !== 'refresh') {
    throw new UnauthorizedError('Invalid token type', 'REFRESH_INVALID');
  }

  const presentedHash = hashToken(refreshToken);

  return db.withTransaction(async (conn) => {
    const [sessions] = await conn.execute(
      'SELECT * FROM user_sessions WHERE id = ? LIMIT 1',
      [payload.sid]
    );
    const session = sessions[0];
    if (!session) {
      throw new UnauthorizedError('Session not found', 'REFRESH_INVALID');
    }

    // Reuse detection: if session was already revoked or token hash mismatches, revoke whole token family.
    if (session.revoked_at || session.refresh_token_hash !== presentedHash) {
      await conn.execute(
        "UPDATE user_sessions SET revoked_at = NOW(3), revoked_reason = 'TOKEN_REUSE_DETECTED' WHERE token_family_id = ? AND revoked_at IS NULL",
        [session.token_family_id]
      );
      throw new UnauthorizedError('Refresh token reuse detected; session family revoked', 'TOKEN_REUSE_DETECTED');
    }

    if (new Date(session.expires_at) < new Date()) {
      throw new UnauthorizedError('Refresh token expired', 'REFRESH_EXPIRED');
    }

    const [users] = await conn.execute('SELECT * FROM users WHERE id = ? AND is_active = 1 LIMIT 1', [session.user_id]);
    const user = users[0];
    if (!user) {
      throw new UnauthorizedError('User not active');
    }

    await conn.execute(
      "UPDATE user_sessions SET revoked_at = NOW(3), revoked_reason = 'ROTATED' WHERE id = ?",
      [session.id]
    );

    const tokens = await issueSessionTokens(conn, {
      user,
      deviceId: session.device_id,
      familyId: session.token_family_id,
      ipAddress,
      userAgent,
    });

    return {
      user: sanitizeUser(user),
      tokens,
    };
  });
}

async function logout({ sessionId, allSessions = false, userId }) {
  if (allSessions) {
    await db.query(
      "UPDATE user_sessions SET revoked_at = NOW(3), revoked_reason = 'LOGOUT_ALL' WHERE user_id = ? AND revoked_at IS NULL",
      [userId]
    );
  } else if (sessionId) {
    await db.query(
      "UPDATE user_sessions SET revoked_at = NOW(3), revoked_reason = 'LOGOUT' WHERE id = ? AND user_id = ?",
      [sessionId, userId]
    );
  }
  return { loggedOut: true };
}

async function getProfile(userId) {
  const rows = await db.query('SELECT * FROM users WHERE id = ? LIMIT 1', [userId]);
  if (!rows[0]) {
    throw new NotFoundError('User not found');
  }
  return sanitizeUser(rows[0]);
}

async function updateProfile(userId, updates) {
  const fields = [];
  const params = [];
  if (updates.fullName !== undefined) {
    fields.push('full_name = ?');
    params.push(updates.fullName);
  }
  if (updates.email !== undefined) {
    fields.push('email = ?, is_email_verified = 0');
    params.push(updates.email.toLowerCase());
  }
  if (updates.phone !== undefined) {
    fields.push('phone = ?, is_phone_verified = 0');
    params.push(updates.phone);
  }
  if (fields.length > 0) {
    params.push(userId);
    await db.query(`UPDATE users SET ${fields.join(', ')} WHERE id = ?`, params);
  }
  return getProfile(userId);
}

async function registerDevice(userId, device) {
  return db.withTransaction(async (conn) => {
    const deviceId = await upsertDevice(conn, userId, device);
    const [rows] = await conn.execute('SELECT * FROM device_registry WHERE id = ?', [deviceId]);
    return rows[0];
  });
}

module.exports = {
  register,
  login,
  sendOtp,
  verifyOtp,
  resetPassword,
  refreshSession,
  logout,
  getProfile,
  updateProfile,
  registerDevice,
};
