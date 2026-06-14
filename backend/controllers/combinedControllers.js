// ─── notificationController.js ──────────────────────────────
const { query } = require('../db/connection');
const { Parser } = require('json2csv');

// ── Notifications ──────────────────────────────────────────
const getNotifications = async (req, res) => {
  try {
    const { rows } = await query(
      `SELECT n.*, h.name AS habit_name FROM notifications n
       LEFT JOIN habits h ON h.id = n.habit_id
       WHERE n.user_id=$1 ORDER BY n.created_at DESC LIMIT 50`,
      [req.user.id]
    );
    res.json(rows);
  } catch (err) { res.status(500).json({ error: err.message }); }
};

const createNotification = async (req, res) => {
  try {
    const { title, message, habit_id, scheduled_at } = req.body;
    if (!title) return res.status(400).json({ error: 'title required.' });
    const result = await query(
      `INSERT INTO notifications (user_id, habit_id, title, message, scheduled_at)
       VALUES ($1,$2,$3,$4,$5) RETURNING *`,
      [req.user.id, habit_id || null, title, message || null, scheduled_at || null]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) { res.status(500).json({ error: err.message }); }
};

const markRead = async (req, res) => {
  try {
    await query(
      'UPDATE notifications SET is_read=TRUE WHERE id=$1 AND user_id=$2',
      [req.params.id, req.user.id]
    );
    res.json({ message: 'Marked as read.' });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

const markAllRead = async (req, res) => {
  try {
    await query('UPDATE notifications SET is_read=TRUE WHERE user_id=$1', [req.user.id]);
    res.json({ message: 'All notifications marked as read.' });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

const deleteNotification = async (req, res) => {
  try {
    await query('DELETE FROM notifications WHERE id=$1 AND user_id=$2', [req.params.id, req.user.id]);
    res.json({ message: 'Notification deleted.' });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// ── Export ──────────────────────────────────────────────────
const exportUserCSV = async (req, res) => {
  try {
    const { rows } = await query(
      `SELECT h.name, h.habit_type, h.frequency, c.name AS category,
              t.scheduled_date, t.is_completed, t.completed_at, t.notes
       FROM tasks t
       JOIN habits h ON h.id = t.habit_id
       LEFT JOIN categories c ON c.id = h.category_id
       WHERE t.user_id=$1 ORDER BY t.scheduled_date DESC`,
      [req.user.id]
    );
    const parser = new Parser({ fields: ['name','habit_type','frequency','category','scheduled_date','is_completed','completed_at','notes'] });
    const csv = parser.parse(rows);
    res.header('Content-Type', 'text/csv');
    res.header('Content-Disposition', `attachment; filename="my_habits_${Date.now()}.csv"`);
    res.send(csv);
  } catch (err) { res.status(500).json({ error: err.message }); }
};

const exportAllCSV = async (req, res) => {
  try {
    // Admin only (enforced at route level)
    const { rows } = await query(
      `SELECT u.full_name, u.email, h.name AS habit, c.name AS category,
              t.scheduled_date, t.is_completed, us.current_streak
       FROM tasks t
       JOIN users u  ON u.id = t.user_id
       JOIN habits h ON h.id = t.habit_id
       LEFT JOIN categories c  ON c.id = h.category_id
       LEFT JOIN user_stats us ON us.user_id = u.id
       ORDER BY u.full_name, t.scheduled_date DESC`
    );
    const parser = new Parser();
    const csv = parser.parse(rows);
    res.header('Content-Type', 'text/csv');
    res.header('Content-Disposition', `attachment; filename="all_habits_${Date.now()}.csv"`);
    res.send(csv);
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// ── Profile ─────────────────────────────────────────────────
const getProfile = async (req, res) => {
  try {
    const { rows } = await query(
      `SELECT u.id, u.full_name, u.email, u.phone, u.avatar_url, u.created_at,
              us.current_streak, us.longest_streak, us.total_completed
       FROM users u LEFT JOIN user_stats us ON us.user_id=u.id WHERE u.id=$1`,
      [req.user.id]
    );
    if (!rows.length) return res.status(404).json({ error: 'User not found.' });
    res.json(rows[0]);
  } catch (err) { res.status(500).json({ error: err.message }); }
};

const updateProfile = async (req, res) => {
  try {
    const { full_name, phone, avatar_url } = req.body;
    const result = await query(
      `UPDATE users SET full_name=COALESCE($1,full_name), phone=COALESCE($2,phone),
        avatar_url=COALESCE($3,avatar_url) WHERE id=$4
       RETURNING id, full_name, email, phone, avatar_url`,
      [full_name || null, phone || null, avatar_url || null, req.user.id]
    );
    res.json(result.rows[0]);
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// ── Categories ───────────────────────────────────────────────
const getCategories = async (_req, res) => {
  try {
    const { rows } = await query('SELECT * FROM categories ORDER BY id');
    res.json(rows);
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// ── Tasks ────────────────────────────────────────────────────
const getTasks = async (req, res) => {
  try {
    const date = req.query.date || new Date().toISOString().split('T')[0];
    const { rows } = await query(
      `SELECT t.*, h.name AS habit_name, h.description, c.name AS category, c.icon
       FROM tasks t
       JOIN habits h ON h.id = t.habit_id
       LEFT JOIN categories c ON c.id = h.category_id
       WHERE t.user_id=$1 AND t.scheduled_date=$2 ORDER BY t.scheduled_time ASC NULLS LAST`,
      [req.user.id, date]
    );
    res.json(rows);
  } catch (err) { res.status(500).json({ error: err.message }); }
};

const createTask = async (req, res) => {
  try {
    const { habit_id, scheduled_date, scheduled_time, notes } = req.body;
    if (!habit_id || !scheduled_date) return res.status(400).json({ error: 'habit_id and scheduled_date required.' });
    const result = await query(
      `INSERT INTO tasks (habit_id, user_id, scheduled_date, scheduled_time, notes)
       VALUES ($1,$2,$3,$4,$5) RETURNING *`,
      [habit_id, req.user.id, scheduled_date, scheduled_time || null, notes || null]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// ── Admin — users list ───────────────────────────────────────
const getAdminUsers = async (_req, res) => {
  try {
    const { rows } = await query(
      `SELECT u.id, u.full_name, u.email, u.is_admin, u.created_at,
              us.current_streak, us.total_completed,
              COUNT(h.id) AS habit_count
       FROM users u
       LEFT JOIN user_stats us ON us.user_id=u.id
       LEFT JOIN habits h ON h.user_id=u.id AND h.is_active=TRUE
       WHERE u.is_admin=FALSE
       GROUP BY u.id, us.current_streak, us.total_completed
       ORDER BY u.created_at DESC`
    );
    res.json(rows);
  } catch (err) { res.status(500).json({ error: err.message }); }
};

module.exports = {
  getNotifications, createNotification, markRead, markAllRead, deleteNotification,
  exportUserCSV, exportAllCSV,
  getProfile, updateProfile,
  getCategories,
  getTasks, createTask,
  getAdminUsers,
};
