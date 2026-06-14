const bcrypt  = require('bcryptjs');
const jwt     = require('jsonwebtoken');
const { query } = require('../db/connection');

const signToken = (payload) =>
  jwt.sign(payload, process.env.JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRES_IN || '7d',
  });

// POST /api/auth/register
const register = async (req, res) => {
  try {
    const { full_name, email, phone, password } = req.body;

    if (!full_name || !email || !password)
      return res.status(400).json({ error: 'full_name, email and password are required.' });

    const exists = await query('SELECT id FROM users WHERE email = $1', [email]);
    if (exists.rows.length) return res.status(409).json({ error: 'Email already registered.' });

    const password_hash = await bcrypt.hash(password, 12);

    const result = await query(
      `INSERT INTO users (full_name, email, phone, password_hash)
       VALUES ($1,$2,$3,$4) RETURNING id, full_name, email, is_admin`,
      [full_name, email, phone || null, password_hash]
    );
    const user = result.rows[0];

    // Seed user_stats row
    await query('INSERT INTO user_stats (user_id) VALUES ($1) ON CONFLICT DO NOTHING', [user.id]);

    const token = signToken({ id: user.id, email: user.email, is_admin: user.is_admin });
    res.status(201).json({ token, user });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// POST /api/auth/login
const login = async (req, res) => {
  try {
    const { email, password } = req.body;
    if (!email || !password) return res.status(400).json({ error: 'email and password required.' });

    const result = await query(
      'SELECT id, full_name, email, password_hash, is_admin, avatar_url FROM users WHERE email=$1',
      [email]
    );
    const user = result.rows[0];
    if (!user) return res.status(401).json({ error: 'Invalid credentials.' });

    const valid = await bcrypt.compare(password, user.password_hash);
    if (!valid) return res.status(401).json({ error: 'Invalid credentials.' });

    const { password_hash: _ph, ...safe } = user;
    const token = signToken({ id: user.id, email: user.email, is_admin: user.is_admin });
    res.json({ token, user: safe });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// POST /api/auth/logout  (client should discard the token)
const logout = (_req, res) => {
  res.json({ message: 'Logged out successfully.' });
};

// GET /api/auth/me
const me = async (req, res) => {
  try {
    const result = await query(
      'SELECT id, full_name, email, phone, avatar_url, is_admin, created_at FROM users WHERE id=$1',
      [req.user.id]
    );
    if (!result.rows.length) return res.status(404).json({ error: 'User not found.' });
    res.json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

module.exports = { register, login, logout, me };
