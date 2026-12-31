const mysql = require('mysql2/promise');

// Defaults come from the QA Training App deployment guide.
// If your MySQL is different, set these environment variables instead of editing this file.
const settings = {
  host: process.env.DB_HOST || '127.0.0.1',
  port: Number(process.env.DB_PORT || 3306),
  database: process.env.DB_NAME || 'qa_training_app',
  user: process.env.DB_USER || 'qa_user',
  password: process.env.DB_PASSWORD || 'Qa@12345',
};

/**
 * Puts the app back to its first-start state: no categories, plants or sales,
 * and only the default accounts "admin" and "user".
 * The app has no reset API, so this is done directly in the database.
 */
async function resetDatabase() {
  const db = await mysql.createConnection(settings);
  try {
    await db.query('DELETE FROM sales');
    await db.query('DELETE FROM plants');
    await db.query('DELETE FROM categories WHERE parent_id IS NOT NULL');
    await db.query('DELETE FROM categories');
    await db.query('DELETE FROM revoked_tokens');
    await db.query("DELETE FROM users WHERE username NOT IN ('admin', 'user')");
    await db.query("UPDATE users SET status = 'ACTIVE', token_version = 0");
  } finally {
    await db.end();
  }
  return null;
}

module.exports = { resetDatabase };
