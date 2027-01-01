const crypto = require('crypto');
const { v4: uuidv4 } = require('uuid');
const db = require('../../config/db');
const { BadRequestError, ForbiddenError, NotFoundError } = require('../../shared/errors');

function parseJsonSafe(val, fallback) {
  if (val == null) return fallback;
  if (typeof val === 'object') return val;
  try {
    return JSON.parse(val);
  } catch (_) {
    return fallback;
  }
}

function mapPlan(row) {
  return {
    id: row.id,
    code: row.code,
    name: row.name,
    description: row.description,
    priceMonthlyPaise: Number(row.price_monthly_paise || 0),
    priceYearlyPaise: Number(row.price_yearly_paise || 0),
    limits: {
      maxBusinesses: Number(row.max_businesses || 1),
      maxDevices: Number(row.max_devices || 1),
      maxBranches: Number(row.max_branches || 1),
      maxWarehouses: Number(row.max_warehouses || 1),
      maxStaff: Number(row.max_staff || 2),
      maxProducts: row.max_products != null ? Number(row.max_products) : null,
      maxTemplates: row.max_templates != null ? Number(row.max_templates) : null,
      maxMonthlyInvoices: row.max_monthly_invoices != null ? Number(row.max_monthly_invoices) : null,
      storageMb: Number(row.storage_mb || 250),
    },
    trialDays: Number(row.trial_days || 14),
    graceDays: Number(row.grace_days || 7),
    features: parseJsonSafe(row.features_json, {}),
    isActive: Boolean(row.is_active),
  };
}

async function listPlans() {
  const rows = await db.query(
    'SELECT * FROM subscription_plans WHERE is_active = 1 ORDER BY price_monthly_paise ASC'
  );
  return rows.map(mapPlan);
}

async function computeUsage(userId, businessId = null) {
  const periodYm = new Date().toISOString().slice(0, 7);
  const [bizRows, prodRows, invRows, staffRows, tplRows] = await Promise.all([
    db.query('SELECT COUNT(*) AS cnt FROM businesses WHERE owner_id = ? AND is_active = 1', [userId]),
    businessId
      ? db.query('SELECT COUNT(*) AS cnt FROM products WHERE business_id = ? AND deleted_at IS NULL', [businessId])
      : Promise.resolve([{ cnt: 0 }]),
    businessId
      ? db.query(
          "SELECT COUNT(*) AS cnt FROM invoices WHERE business_id = ? AND deleted_at IS NULL AND DATE_FORMAT(created_at, '%Y-%m') = ?",
          [businessId, periodYm]
        )
      : Promise.resolve([{ cnt: 0 }]),
    businessId
      ? db.query("SELECT COUNT(*) AS cnt FROM business_members WHERE business_id = ? AND status = 'ACTIVE'", [businessId])
      : Promise.resolve([{ cnt: 0 }]),
    businessId
      ? db.query('SELECT COUNT(*) AS cnt FROM invoice_templates WHERE business_id = ? AND deleted_at IS NULL', [businessId])
      : Promise.resolve([{ cnt: 0 }]),
  ]);

  return {
    periodYm,
    businesses: Number(bizRows[0]?.cnt || 0),
    products: Number(prodRows[0]?.cnt || 0),
    monthlyInvoices: Number(invRows[0]?.cnt || 0),
    staff: Number(staffRows[0]?.cnt || 0),
    templates: Number(tplRows[0]?.cnt || 0),
  };
}

async function getSubscriptionContext(userId, businessId = null) {
  const subRows = await db.query(
    `SELECT s.*, p.code AS plan_code, p.name AS plan_name, p.description AS plan_description,
            p.price_monthly_paise, p.price_yearly_paise, p.max_businesses, p.max_devices,
            p.max_branches, p.max_warehouses, p.max_staff, p.max_products, p.max_templates,
            p.max_monthly_invoices, p.storage_mb, p.trial_days, p.grace_days, p.features_json
     FROM subscriptions s
     INNER JOIN subscription_plans p ON p.id = s.plan_id
     WHERE s.user_id = ?
     ORDER BY FIELD(s.status, 'ACTIVE', 'TRIAL', 'PAST_DUE', 'CANCELLED', 'EXPIRED'), s.created_at DESC
     LIMIT 1`,
    [userId]
  );

  let sub = subRows[0] || null;
  if (!sub) {
    const freeRows = await db.query("SELECT * FROM subscription_plans WHERE code = 'FREE' LIMIT 1");
    const freePlan = freeRows[0];
    if (freePlan) {
      sub = {
        id: null,
        user_id: userId,
        plan_id: freePlan.id,
        status: 'ACTIVE',
        billing_cycle: 'MONTHLY',
        starts_at: new Date(),
        ends_at: null,
        grace_until: null,
        auto_renew: 0,
        offline_grace_hours: 72,
        plan_code: freePlan.code,
        plan_name: freePlan.name,
        plan_description: freePlan.description,
        price_monthly_paise: freePlan.price_monthly_paise,
        price_yearly_paise: freePlan.price_yearly_paise,
        max_businesses: freePlan.max_businesses,
        max_devices: freePlan.max_devices,
        max_branches: freePlan.max_branches,
        max_warehouses: freePlan.max_warehouses,
        max_staff: freePlan.max_staff,
        max_products: freePlan.max_products,
        max_templates: freePlan.max_templates,
        max_monthly_invoices: freePlan.max_monthly_invoices,
        storage_mb: freePlan.storage_mb,
        trial_days: freePlan.trial_days,
        grace_days: freePlan.grace_days,
        features_json: freePlan.features_json,
      };
    }
  }

  const now = new Date();
  const isGrace = sub?.grace_until ? new Date(sub.grace_until) > now : false;
  const isExpired = sub?.status === 'EXPIRED' && !isGrace;
  const effectiveFeatures = parseJsonSafe(sub?.features_json, {});

  // Apply explicit overrides if present
  const overrides = await db.query(
    `SELECT entitlement_key, is_enabled, limit_override, expires_at
     FROM saas_entitlement_overrides
     WHERE user_id = ? AND (business_id IS NULL OR business_id = ?)`,
    [userId, businessId]
  );
  for (const ov of overrides) {
    if (ov.expires_at && new Date(ov.expires_at) <= now) continue;
    effectiveFeatures[ov.entitlement_key] = Boolean(ov.is_enabled);
  }

  const usage = await computeUsage(userId, businessId);
  const limits = {
    maxBusinesses: Number(sub?.max_businesses ?? 1),
    maxDevices: Number(sub?.max_devices ?? 1),
    maxBranches: Number(sub?.max_branches ?? 1),
    maxWarehouses: Number(sub?.max_warehouses ?? 1),
    maxStaff: Number(sub?.max_staff ?? 2),
    maxProducts: sub?.max_products != null ? Number(sub.max_products) : null,
    maxTemplates: sub?.max_templates != null ? Number(sub.max_templates) : null,
    maxMonthlyInvoices: sub?.max_monthly_invoices != null ? Number(sub.max_monthly_invoices) : null,
    storageMb: Number(sub?.storage_mb ?? 250),
  };

  return {
    subscription: {
      id: sub?.id || null,
      planId: sub?.plan_id || null,
      planCode: sub?.plan_code || 'FREE',
      planName: sub?.plan_name || 'Starter Free',
      status: isExpired ? 'EXPIRED' : (sub?.status || 'ACTIVE'),
      inGracePeriod: isGrace,
      billingCycle: sub?.billing_cycle || 'MONTHLY',
      startsAt: sub?.starts_at || null,
      endsAt: sub?.ends_at || null,
      graceUntil: sub?.grace_until || null,
      autoRenew: Boolean(sub?.auto_renew),
      offlineGraceHours: Number(sub?.offline_grace_hours ?? 72),
    },
    entitlements: isExpired ? { 'billing.basic': true, 'sync.cloud': true } : effectiveFeatures,
    limits,
    usage,
  };
}

async function hasEntitlement(userId, entitlementKey, businessId = null) {
  const ctx = await getSubscriptionContext(userId, businessId);
  return {
    allowed: Boolean(ctx.entitlements[entitlementKey]),
    context: ctx,
  };
}

async function enforceQuota(userId, metricKey, businessId = null) {
  const ctx = await getSubscriptionContext(userId, businessId);
  const map = {
    businesses: [ctx.usage.businesses, ctx.limits.maxBusinesses, 'Business limit reached for your plan'],
    products: [ctx.usage.products, ctx.limits.maxProducts, 'Product catalog limit reached for your plan'],
    monthlyInvoices: [ctx.usage.monthlyInvoices, ctx.limits.maxMonthlyInvoices, 'Monthly invoice quota reached for your plan'],
    staff: [ctx.usage.staff, ctx.limits.maxStaff, 'Staff seat limit reached for your plan'],
    templates: [ctx.usage.templates, ctx.limits.maxTemplates, 'Custom template limit reached for your plan'],
  };
  const entry = map[metricKey];
  if (entry && entry[1] != null && entry[0] >= entry[1]) {
    throw new ForbiddenError(`${entry[2]} (${entry[0]}/${entry[1]}). Upgrade plan to continue.`, 'PLAN_LIMIT_EXCEEDED');
  }
  return ctx;
}

async function changeSubscriptionPlan(userId, { planCode, billingCycle = 'MONTHLY', couponCode = null, startTrial = false }) {
  const planRows = await db.query(
    'SELECT * FROM subscription_plans WHERE code = ? AND is_active = 1 LIMIT 1',
    [String(planCode || '').toUpperCase()]
  );
  const plan = planRows[0];
  if (!plan) throw new NotFoundError('Subscription plan not found');

  const rawPrice = billingCycle === 'YEARLY'
    ? Number(plan.price_yearly_paise || 0)
    : Number(plan.price_monthly_paise || 0);

  let discountPaise = 0;
  let validCoupon = null;
  if (couponCode) {
    const cRows = await db.query(
      'SELECT * FROM saas_coupons WHERE code = ? AND is_active = 1 LIMIT 1',
      [String(couponCode).trim().toUpperCase()]
    );
    validCoupon = cRows[0];
    if (!validCoupon) throw new BadRequestError('Invalid or inactive coupon code');
    if (validCoupon.max_redemptions && validCoupon.redemption_count >= validCoupon.max_redemptions) {
      throw new BadRequestError('Coupon redemption limit exhausted');
    }
    if (validCoupon.discount_type === 'PERCENTAGE') {
      discountPaise = Math.round((rawPrice * Number(validCoupon.discount_value)) / 10000);
    } else {
      discountPaise = Math.min(rawPrice, Number(validCoupon.discount_value));
    }
  }

  const finalAmountPaise = Math.max(0, rawPrice - discountPaise);
  const durationDays = startTrial ? Number(plan.trial_days || 14) : (billingCycle === 'YEARLY' ? 365 : 30);
  const now = new Date();
  const endsAt = plan.code === 'FREE' ? null : new Date(now.getTime() + durationDays * 86400000);
  const graceUntil = endsAt ? new Date(endsAt.getTime() + Number(plan.grace_days || 7) * 86400000) : null;
  const nextStatus = startTrial && plan.code !== 'FREE' ? 'TRIAL' : (finalAmountPaise === 0 || plan.code === 'FREE' ? 'ACTIVE' : 'ACTIVE');

  let subId;
  await db.withTransaction(async (conn) => {
    const [existing] = await conn.execute(
      'SELECT * FROM subscriptions WHERE user_id = ? ORDER BY created_at DESC LIMIT 1',
      [userId]
    );
    const prev = existing[0];
    if (prev) {
      subId = prev.id;
      await conn.execute(
        `UPDATE subscriptions
         SET plan_id = ?, status = ?, billing_cycle = ?, starts_at = ?, ends_at = ?, grace_until = ?, coupon_code = ?
         WHERE id = ?`,
        [plan.id, nextStatus, billingCycle, now, endsAt, graceUntil, validCoupon?.code || null, subId]
      );
      await conn.execute(
        `INSERT INTO saas_subscription_history (id, subscription_id, user_id, from_plan_id, to_plan_id, event_type, notes)
         VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [uuidv4(), subId, userId, prev.plan_id, plan.id, startTrial ? 'TRIAL_STARTED' : 'PLAN_CHANGED', `Changed to ${plan.code} (${billingCycle})`]
      );
    } else {
      subId = uuidv4();
      await conn.execute(
        `INSERT INTO subscriptions (id, user_id, plan_id, status, billing_cycle, starts_at, ends_at, grace_until, coupon_code, auto_renew)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 1)`,
        [subId, userId, plan.id, nextStatus, billingCycle, now, endsAt, graceUntil, validCoupon?.code || null]
      );
      await conn.execute(
        `INSERT INTO saas_subscription_history (id, subscription_id, user_id, from_plan_id, to_plan_id, event_type, notes)
         VALUES (?, ?, ?, NULL, ?, ?, ?)`,
        [uuidv4(), subId, userId, plan.id, 'SUBSCRIBED', `Subscribed to ${plan.code}`]
      );
    }

    if (validCoupon) {
      await conn.execute(
        'UPDATE saas_coupons SET redemption_count = redemption_count + 1 WHERE id = ?',
        [validCoupon.id]
      );
    }

    await conn.execute(
      `INSERT INTO saas_subscription_payments (id, subscription_id, user_id, provider, amount_paise, status, webhook_verified)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [
        uuidv4(),
        subId,
        userId,
        finalAmountPaise === 0 ? 'FREE_TIER' : 'INTERNAL_SANDBOX',
        finalAmountPaise,
        'VERIFIED',
        finalAmountPaise === 0 ? 1 : 0,
      ]
    );
  });

  return getSubscriptionContext(userId);
}

async function cancelSubscription(userId) {
  await db.query(
    "UPDATE subscriptions SET status = 'CANCELLED', auto_renew = 0 WHERE user_id = ? AND status IN ('ACTIVE', 'TRIAL')",
    [userId]
  );
  return getSubscriptionContext(userId);
}

async function listSubscriptionHistory(userId) {
  const [history, payments] = await Promise.all([
    db.query('SELECT * FROM saas_subscription_history WHERE user_id = ? ORDER BY created_at DESC LIMIT 50', [userId]),
    db.query('SELECT * FROM saas_subscription_payments WHERE user_id = ? ORDER BY created_at DESC LIMIT 50', [userId]),
  ]);
  return { history, payments };
}

function verifyWebhookSignature(provider, rawBody, signature, secret) {
  if (!secret || !signature) return false;
  const expected = crypto.createHmac('sha256', secret).update(rawBody).digest('hex');
  return crypto.timingSafeEqual(Buffer.from(expected), Buffer.from(String(signature)));
}

module.exports = {
  listPlans,
  getSubscriptionContext,
  hasEntitlement,
  enforceQuota,
  changeSubscriptionPlan,
  cancelSubscription,
  listSubscriptionHistory,
  verifyWebhookSignature,
};
