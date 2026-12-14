// Applies schema.sql (idempotent) and runs the seed.
// Used locally (`npm run migrate`) and on Render as the release command.
const fs = require('fs');
const path = require('path');
const { pool } = require('../db');

async function migrate() {
  console.log('Applying schema...');
  const schemaPath = path.join(__dirname, 'schema.sql');
  const sql = fs.readFileSync(schemaPath, 'utf8');
  await pool.query(sql);
  console.log('Schema applied.');

  // Seed is a separate module run after schema.
  const { seed } = require('./seed');
  await seed();
  console.log('Migration complete.');
  await pool.end();
}

migrate().catch((e) => {
  console.error('Migration failed:', e.message);
  process.exit(1);
});
