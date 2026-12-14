const express = require('express');
const { pool } = require('../db');
const auth = require('../middleware/auth');

const router = express.Router();

// Get current user orders (with items)
router.get('/', auth, async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT o.id, o.total_amount, o.status, o.created_at, oi.id AS item_id, oi.product_id,
              p.name AS product_name, p.price, p.image_url AS product_image, oi.quantity
       FROM orders o
       JOIN order_items oi ON oi.order_id = o.id
       JOIN products p ON p.id = oi.product_id
       WHERE o.user_id = $1
       ORDER BY o.created_at DESC`,
      [req.user.userId]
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

// Create an order from cart items (validates stock and reduces it)
router.post('/', auth, async (req, res) => {
  const userId = req.user.userId;
  const { items, discount } = req.body;

  if (!items || !Array.isArray(items) || items.length === 0) {
    return res.status(400).json({ error: 'items array is required' });
  }

  // Optional coupon discount: fraction 0..0.5 (max 50%)
  const disc = Number(discount) || 0;
  if (disc < 0 || disc > 0.5) {
    return res.status(400).json({ error: 'discount must be between 0 and 0.5' });
  }

  const client = await pool.connect();
  try {
    await client.query('BEGIN');

    let total = 0;
    const insertedItems = [];

    for (const item of items) {
      const productId = item.productId || item.product_id;
      const quantity = item.quantity || 1;

      const productResult = await client.query(
        'SELECT * FROM products WHERE id = $1 FOR UPDATE',
        [productId]
      );
      const product = productResult.rows[0];

      if (!product) {
        await client.query('ROLLBACK');
        return res.status(404).json({ error: `Product ${productId} not found` });
      }

      if (Number(product.stock) < quantity) {
        await client.query('ROLLBACK');
        return res.status(400).json({ error: `Insufficient stock for ${product.name}` });
      }

      const lineTotal = Number(product.price) * quantity;
      total += lineTotal;

      await client.query('UPDATE products SET stock = stock - $1 WHERE id = $2', [quantity, product.id]);
      insertedItems.push({ productId, quantity, price: Number(product.price) });
    }

    // Apply coupon discount (round to 2 decimals)
    const payable = disc > 0 ? Math.round(total * (1 - disc) * 100) / 100 : total;

    const orderResult = await client.query(
      `INSERT INTO orders (user_id, total_amount, status, location) VALUES ($1, $2, 'pending', $3) RETURNING *`,
      [userId, payable, req.user.location || 'salem']
    );
    const orderId = orderResult.rows[0].id;

    for (const it of insertedItems) {
      await client.query(
        'INSERT INTO order_items (order_id, product_id, quantity, price) VALUES ($1, $2, $3, $4)',
        [orderId, it.productId, it.quantity, it.price]
      );
    }

    await client.query('COMMIT');
    res.status(201).json({ order: { id: orderId, totalAmount: payable, subtotal: total, discount: disc, status: 'pending' } });
  } catch (e) {
    await client.query('ROLLBACK');
    res.status(500).json({ error: e.message });
  } finally {
    client.release();
  }
});

module.exports = router;
