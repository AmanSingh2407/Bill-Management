const fs = require('fs');
const path = require('path');
const mysql = require('mysql2/promise');
require('dotenv').config({ path: path.resolve(__dirname, '../.env') });

async function runSeeds() {
  const conn = await mysql.createConnection({
    host: process.env.DB_HOST || '127.0.0.1',
    port: Number(process.env.DB_PORT || 3306),
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'smart_billing',
    multipleStatements: true,
    allowPublicKeyRetrieval: true,
  });

  try {
    const seedsDir = path.join(__dirname, 'seeds');
    const files = fs.readdirSync(seedsDir).sort();

    for (const file of files) {
      if (file.endsWith('.sql')) {
        const sql = fs.readFileSync(path.join(seedsDir, file), 'utf8');
        console.log(`[seed] Running SQL: ${file}`);
        await conn.query(sql);
      } else if (file.endsWith('.js')) {
        console.log(`[seed] Running JS: ${file}`);
        const seedFn = require(path.join(seedsDir, file));
        await seedFn(conn);
      }
    }
  } finally {
    await conn.end();
  }
}

runSeeds()
  .then(() => {
    console.log('[seed] Seeding complete.');
    process.exit(0);
  })
  .catch((err) => {
    console.error('[seed] Seed failed:', err.message);
    process.exit(1);
  });
