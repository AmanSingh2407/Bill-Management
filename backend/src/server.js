const env = require('./config/env');
const createApp = require('./app');
const { getPool } = require('./config/db');

async function startServer() {
  const app = createApp();

  try {
    await getPool().query('SELECT 1');
    console.log('[db] MySQL connection verified');
  } catch (err) {
    console.warn('[db] Warning: MySQL not reachable at startup:', err.message);
  }

  app.listen(env.port, () => {
    console.log(`[server] Smart Billing API listening on http://localhost:${env.port}${env.apiPrefix}`);
    console.log(`[docs] Swagger UI available at http://localhost:${env.port}/api-docs`);
  });
}

startServer();
