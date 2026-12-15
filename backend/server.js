const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');

dotenv.config();

const authRoutes = require('./src/routes/authRoutes');
const productRoutes = require('./src/routes/productRoutes');
const orderRoutes = require('./src/routes/orderRoutes');
const adminRoutes = require('./src/routes/adminRoutes');

const app = express();
app.use(cors({
  origin: true, // reflect request origin (Vercel web app + localhost dev)
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));
app.use(express.json());

app.get('/api/health', (req, res) => {
  res.json({ ok: true, service: 'flower-shop-backend' });
});

app.use('/api/auth', authRoutes);
app.use('/api/products', productRoutes);
app.use('/api/orders', orderRoutes);
app.use('/api/admin', adminRoutes);

app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ error: 'Internal server error' });
});

const PORT = process.env.PORT || 5000;

// Apply the idempotent schema at boot (Render's free plan drops preDeployCommand,
// so this guarantees new tables/columns exist after every deploy).
async function ensureSchema() {
  try {
    const fs = require('fs');
    const path = require('path');
    const { pool } = require('./src/db');
    const sql = fs.readFileSync(path.join(__dirname, 'src/db/schema.sql'), 'utf8');
    await pool.query(sql);
    console.log('Schema ensured.');
  } catch (e) {
    console.warn('Schema ensure failed (continuing):', e.message);
  }
}

ensureSchema().then(() => {
  app.listen(PORT, () => {
    console.log(`Flower shop backend running on port ${PORT}`);
  });
});
