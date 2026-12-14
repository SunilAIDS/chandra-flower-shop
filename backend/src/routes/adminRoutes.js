const express = require('express');
const { pool } = require('../db');
const auth = require('../middleware/auth');
const admin = require('../middleware/admin');

const router = express.Router();

// Sales & revenue stats (admin only)
router.get('/stats', auth, admin, async (req, res) => {
  try {
    const salesResult = await pool.query(
      `SELECT COUNT(*) AS total_sales, COALESCE(SUM(total_amount), 0) AS total_revenue
       FROM orders`
    );
    const ordersResult = await pool.query(
      `SELECT COUNT(*) AS pending_orders FROM orders WHERE status = 'pending'`
    );

    const stats = {
      totalSales: Number(salesResult.rows[0].total_sales) || 0,
      totalRevenue: Number(salesResult.rows[0].total_revenue) || 0,
      pendingOrders: Number(ordersResult.rows[0].pending_orders) || 0,
    };

    res.json(stats);
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// All orders (admin only)
router.get('/orders', auth, admin, async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT o.id, o.total_amount, o.status, o.created_at, u.name AS customer_name, u.email AS customer_email,
              oi.id AS item_id, oi.product_id, p.name AS product_name, p.price, p.image_url AS product_image, oi.quantity
       FROM orders o
       JOIN users u ON u.id = o.user_id
       JOIN order_items oi ON oi.order_id = o.id
       JOIN products p ON p.id = oi.product_id
       ORDER BY o.created_at DESC`
    );

    const orders = [];
    let current = null;
    for (const row of result.rows) {
      if (!current || current.id !== row.id) {
        current = {
          id: row.id,
          totalAmount: Number(row.total_amount),
          status: row.status,
          createdAt: row.created_at,
          customerName: row.customer_name,
          customerEmail: row.customer_email,
          items: [],
        };
        orders.push(current);
      }
      current.items.push({
        productId: row.product_id,
        productName: row.product_name,
        price: Number(row.price),
        quantity: row.quantity,
        imageUrl: row.product_image || null,
      });
    }

    res.json({ orders });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// All products (admin only)
router.get('/products', auth, admin, async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM products ORDER BY id');
    res.json({ products: result.rows });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Create a product (admin only)
router.post('/products', auth, admin, async (req, res) => {
  const { name, description, price, stock, sizeType, location, imageUrl } = req.body;
  if (!name || price === undefined || !sizeType) {
    return res.status(400).json({ error: 'name, price and sizeType are required' });
  }
  if (!['small', 'big', 'bulk'].includes(sizeType)) {
    return res.status(400).json({ error: 'sizeType must be small, big or bulk' });
  }
  try {
    const result = await pool.query(
      `INSERT INTO products (name, description, price, stock, size_type, location, image_url)
       VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING *`,
      [name, description || null, price, stock || 0, sizeType, location || 'salem', imageUrl || null]
    );
    res.status(201).json({ product: result.rows[0] });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Update a product (admin only)
router.put('/products/:id', auth, admin, async (req, res) => {
  const { name, description, price, stock, sizeType, location, imageUrl } = req.body;
  try {
    const result = await pool.query(
      `UPDATE products SET name = $1, description = $2, price = $3, stock = $4, size_type = $5, location = $6, image_url = $7
       WHERE id = $8 RETURNING *`,
      [name, description || null, price, stock || 0, sizeType, location || 'salem', imageUrl || null, req.params.id]
    );
    res.json({ product: result.rows[0] });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Delete a product (admin only)
router.delete('/products/:id', auth, admin, async (req, res) => {
  try {
    await pool.query('DELETE FROM products WHERE id = $1', [req.params.id]);
    res.json({ message: 'Product deleted' });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

module.exports = router;
