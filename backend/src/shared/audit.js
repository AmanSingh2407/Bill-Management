const { v4: uuidv4 } = require('uuid');
const db = require('../config/db');

async function writeAuditLog(executor, {
  businessId = null,
  actorUserId = null,
  action,
  entityType,
  entityId = null,
  before = null,
  after = null,
  ipAddress = null,
}) {
  const runner = executor || db.getPool();
  await runner.execute(
    `INSERT INTO audit_logs (id, business_id, actor_user_id, action, entity_type, entity_id, before_json, after_json, ip_address)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      uuidv4(),
      businessId,
      actorUserId,
      action,
      entityType,
      entityId,
      before ? JSON.stringify(before) : null,
      after ? JSON.stringify(after) : null,
      ipAddress,
    ]
  );
}

module.exports = { writeAuditLog };
