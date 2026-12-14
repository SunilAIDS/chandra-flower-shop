const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const crypto = require('crypto');
const { pool } = require('../db');
const auth = require('../middleware/auth');
const { sendSms, twilioConfig } = require('../lib/sms');
const { mirrorOtp } = require('../lib/supabase');

const router = express.Router();

const signToken = (user) =>
  jwt.sign(
    {
      userId: user.id,
      email: user.email,
      role: user.role,
      location: user.location,
    },
    process.env.JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
  );

const publicUser = (u) => ({
  id: u.id,
  name: u.name,
  email: u.email,
  phone: u.phone || null,
  role: u.role,
  location: u.location,
});

// Register a new customer
router.post('/register', async (req, res) => {
  const { name, email, password, location = 'salem' } = req.body;

  if (!name || !email || !password) {
    return res.status(400).json({ error: 'name, email and password are required' });
  }

  try {
    const existing = await pool.query('SELECT id FROM users WHERE email = $1', [email]);
    if (existing.rows.length > 0) {
      return res.status(409).json({ error: 'Email already exists. Please login instead.' });
    }

    const hash = await bcrypt.hash(password, 10);
    const result = await pool.query(
      `INSERT INTO users (name, email, password_hash, role, location)
       VALUES ($1, $2, $3, 'customer', $4) RETURNING *`,
      [name, email, hash, location]
    );

    const user = result.rows[0];
    res.status(201).json({ token: signToken(user), user: publicUser(user) });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Login (customers and admins)
router.post('/login', async (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({ error: 'email and password are required' });
  }

  try {
    const result = await pool.query('SELECT * FROM users WHERE email = $1', [email]);
    const user = result.rows[0];

    if (!user) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    const valid = await bcrypt.compare(password, user.password_hash);
    if (!valid) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    const token = signToken(user);
    res.json({ token, user: publicUser(user) });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// ---------- Phone OTP login (Twilio SMS + Supabase mirror) ----------
const OTP_TTL_MIN = 10;
const OTP_RESEND_SEC = 60;
const OTP_MAX_ATTEMPTS = 5;

function normalizePhone(raw) {
  const digits = String(raw || '').replace(/[^\d+]/g, '');
  if (/^\d{10}$/.test(digits)) return `+91${digits}`;
  if (/^\+\d{10,15}$/.test(digits)) return digits;
  if (/^91\d{10}$/.test(digits)) return `+${digits}`;
  return null;
}

const hashOtp = (phone, code) =>
  crypto.createHash('sha256').update(`${phone}:${code}`).digest('hex');

// Step 1: request an OTP for a phone number
router.post('/otp/request', async (req, res) => {
  const phone = normalizePhone(req.body.phone);
  if (!phone) {
    return res.status(400).json({ error: 'Enter a valid phone number (10 digits or +91...)' });
  }
  try {
    const last = await pool.query(
      `SELECT created_at FROM phone_otps WHERE phone = $1 ORDER BY created_at DESC LIMIT 1`,
      [phone]
    );
    if (last.rows.length) {
      const wait = OTP_RESEND_SEC - Math.floor((Date.now() - new Date(last.rows[0].created_at).getTime()) / 1000);
      if (wait > 0) {
        return res.status(429).json({ error: `Please wait ${wait}s before requesting a new OTP` });
      }
    }

    const code = String(crypto.randomInt(100000, 1000000));
    await pool.query(
      `INSERT INTO phone_otps (phone, code_hash, expires_at) VALUES ($1, $2, NOW() + ($3 || ' minutes')::interval)`,
      [phone, hashOtp(phone, code), String(OTP_TTL_MIN)]
    );
    mirrorOtp(phone, 'requested');

    const sms = await sendSms(phone, `Your Chandra Flower Shop OTP is ${code}. Valid for ${OTP_TTL_MIN} minutes.`);
    if (!sms.sent) console.warn(`[otp] SMS not sent to ${phone}: ${sms.error}`);

    const body = {
      message: sms.sent ? 'OTP sent via SMS' : 'OTP generated (SMS not configured — dev mode)',
      phone,
      expiresInMinutes: OTP_TTL_MIN,
      smsSent: sms.sent,
      twilioConfigured: twilioConfig().configured,
    };
    // Dev/testing fallback: while Twilio is not fully configured, return the code
    // so the flow can be tested end-to-end. Never returned once SMS is configured.
    if (!sms.sent) body.devCode = code;
    res.json(body);
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Step 2: verify OTP -> login (auto-register new phone users)
router.post('/otp/verify', async (req, res) => {
  const phone = normalizePhone(req.body.phone);
  const code = String(req.body.code || '').trim();
  if (!phone || !/^\d{6}$/.test(code)) {
    return res.status(400).json({ error: 'Phone and 6-digit OTP are required' });
  }
  try {
    const otpRes = await pool.query(
      `SELECT * FROM phone_otps WHERE phone = $1 AND consumed_at IS NULL ORDER BY created_at DESC LIMIT 1`,
      [phone]
    );
    const otp = otpRes.rows[0];
    if (!otp) return res.status(400).json({ error: 'No OTP requested for this number' });
    if (new Date(otp.expires_at).getTime() < Date.now()) {
      return res.status(400).json({ error: 'OTP expired. Please request a new one.' });
    }
    if (Number(otp.attempts) >= OTP_MAX_ATTEMPTS) {
      return res.status(429).json({ error: 'Too many wrong attempts. Request a new OTP.' });
    }
    if (hashOtp(phone, code) !== otp.code_hash) {
      await pool.query('UPDATE phone_otps SET attempts = attempts + 1 WHERE id = $1', [otp.id]);
      return res.status(401).json({ error: 'Incorrect OTP' });
    }
    await pool.query('UPDATE phone_otps SET consumed_at = NOW() WHERE id = $1', [otp.id]);
    mirrorOtp(phone, 'verified');

    let userRes = await pool.query('SELECT * FROM users WHERE phone = $1', [phone]);
    let user = userRes.rows[0];
    if (!user) {
      const name = (req.body.name || '').trim() || 'Flower Customer';
      const location = req.body.location || 'salem';
      const email = `${phone.replace('+', '')}@phone.chandra.local`;
      const hash = await bcrypt.hash(crypto.randomBytes(32).toString('hex'), 10);
      userRes = await pool.query(
        `INSERT INTO users (name, email, phone, password_hash, role, location)
         VALUES ($1, $2, $3, $4, 'customer', $5) RETURNING *`,
        [name, email, phone, hash, location]
      );
      user = userRes.rows[0];
    }
    res.json({ token: signToken(user), user: publicUser(user) });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Get current user
router.get('/me', auth, async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT id, name, email, phone, role, location FROM users WHERE id = $1',
      [req.user.userId]
    );
    const user = result.rows[0];
    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }
    res.json({ user: publicUser(user) });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Update own profile (name / location)
router.put('/profile', auth, async (req, res) => {
  const { name, location } = req.body;
  if (!name) {
    return res.status(400).json({ error: 'name is required' });
  }
  try {
    const result = await pool.query(
      `UPDATE users SET name = $1, location = $2 WHERE id = $3 RETURNING id, name, email, role, location`,
      [name, location || 'salem', req.user.userId]
    );
    const user = result.rows[0];
    res.json({ user: publicUser(user) });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Change password
router.put('/password', auth, async (req, res) => {
  const { oldPassword, newPassword } = req.body;
  if (!oldPassword || !newPassword) {
    return res.status(400).json({ error: 'oldPassword and newPassword are required' });
  }
  try {
    const result = await pool.query('SELECT * FROM users WHERE id = $1', [req.user.userId]);
    const user = result.rows[0];
    const valid = await bcrypt.compare(oldPassword, user.password_hash);
    if (!valid) {
      return res.status(400).json({ error: 'Old password is incorrect' });
    }
    const hash = await bcrypt.hash(newPassword, 10);
    await pool.query('UPDATE users SET password_hash = $1 WHERE id = $2', [hash, req.user.userId]);
    res.json({ message: 'Password updated successfully' });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

module.exports = router;
