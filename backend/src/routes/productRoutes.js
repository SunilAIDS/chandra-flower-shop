const express = require('express');
const { pool } = require('../db');
const auth = require('../middleware/auth');
const admin = require('../middleware/admin');

const router = express.Router();

// Get products.
// Customers only see products matching their own location (e.g. salem).
// Admins can pass ?location=... to see products of any city.
router.get('/', auth, async (req, res) => {
  const { size, location, category } = req.query;
  const loc = req.user.role === 'admin' ? (location || 'salem') : req.user.location || 'salem';

  const conditions = ['location = $1'];
  const values = [loc];
  if (size) {
    values.push(size);
    conditions.push(`size_type = $${values.length}`);
  }
  if (category) {
    values.push(category);
    conditions.push(`LOWER(category) = LOWER($${values.length})`);
  }

  try {
    const result = await pool.query(
      `SELECT * FROM products WHERE ${conditions.join(' AND ')} ORDER BY id`,
      values
    );
    res.json({ products: result.rows });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Distinct categories with product counts for the given location
router.get('/categories', auth, async (req, res) => {
  const loc = req.user.role === 'admin' ? (req.query.location || 'salem') : req.user.location || 'salem';
  try {
    const result = await pool.query(
      `SELECT category, COUNT(*)::int AS count
       FROM products
       WHERE location = $1
       GROUP BY category
       ORDER BY category`,
      [loc]
    );
    res.json({ categories: result.rows });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Get single product, customers can only view products of their location
router.get('/:id', auth, async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM products WHERE id = $1', [req.params.id]);
    const product = result.rows[0];
    if (!product) {
      return res.status(404).json({ error: 'Product not found' });
    }
    if (req.user.role !== 'admin' && product.location !== req.user.location) {
      return res.status(403).json({ error: 'You are not allowed to view this product' });
    }
    res.json({ product });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

module.exports = router;
