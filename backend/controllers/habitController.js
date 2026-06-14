const { query } = require('../db/connection');

// GET /api/habits
const getHabits = async (req, res) => {
  try {
    const { category_id, type, active } = req.query;
    let sql = `
      SELECT h.*, c.name AS category_name, c.icon AS category_icon, c.color AS category_color
      FROM habits h
      LEFT JOIN categories c ON c.id = h.category_id
      WHERE h.user_id = $1`;
    const params = [req.user.id];
    let idx = 2;

    if (category_id) { sql += ` AND h.category_id = $${idx++}`; params.push(category_id); }
    if (type)        { sql += ` AND h.habit_type  = $${idx++}`; params.push(type); }
    if (active !== undefined) { sql += ` AND h.is_active = $${idx++}`; params.push(active === 'true'); }

    sql += ' ORDER BY h.created_at DESC';
    const result = await query(sql, params);
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// POST /api/habits
const createHabit = async (req, res) => {
  try {
    const { name, description, category_id, habit_type, frequency, reminder_time, target_value, unit } = req.body;
    if (!name) return res.status(400).json({ error: 'name is required.' });

    const result = await query(
      `INSERT INTO habits (user_id, category_id, name, description, habit_type, frequency, reminder_time, target_value, unit)
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) RETURNING *`,
      [req.user.id, category_id || null, name, description || null,
       habit_type || 'regular', frequency || 'daily',
       reminder_time || null, target_value || 1, unit || null]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// PATCH /api/habits/:id
const updateHabit = async (req, res) => {
  try {
    const { id } = req.params;
    const fields = ['name','description','category_id','habit_type','frequency','reminder_time','target_value','unit','is_active'];
    const updates = [];
    const params  = [];
    let   idx     = 1;

    fields.forEach(f => {
      if (req.body[f] !== undefined) {
        updates.push(`${f} = $${idx++}`);
        params.push(req.body[f]);
      }
    });

    if (!updates.length) return res.status(400).json({ error: 'No fields to update.' });

    params.push(id, req.user.id);
    const result = await query(
      `UPDATE habits SET ${updates.join(', ')} WHERE id=$${idx} AND user_id=$${idx+1} RETURNING *`,
      params
    );
    if (!result.rows.length) return res.status(404).json({ error: 'Habit not found.' });
    res.json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// DELETE /api/habits/:id
const deleteHabit = async (req, res) => {
  try {
    const result = await query(
      'DELETE FROM habits WHERE id=$1 AND user_id=$2 RETURNING id',
      [req.params.id, req.user.id]
    );
    if (!result.rows.length) return res.status(404).json({ error: 'Habit not found.' });
    res.json({ message: 'Habit deleted.' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// POST /api/habits/:id/complete  — mark today's task done and update streak
const completeHabit = async (req, res) => {
  try {
    const today = new Date().toISOString().split('T')[0];
    const { notes } = req.body;

    // Upsert the task record
    const taskResult = await query(
      `INSERT INTO tasks (habit_id, user_id, scheduled_date, is_completed, completed_at, notes)
       VALUES ($1,$2,$3,TRUE,NOW(),$4)
       ON CONFLICT (habit_id, user_id, scheduled_date) DO UPDATE
         SET is_completed=TRUE, completed_at=NOW(), notes=EXCLUDED.notes
       RETURNING *`,
      [req.params.id, req.user.id, today, notes || null]
    );

    // Recalculate streak
    await recalcStreak(req.user.id);

    res.json({ task: taskResult.rows[0], message: 'Habit completed for today! 🎉' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// Helper — recalculate and persist streak
const recalcStreak = async (userId) => {
  const { rows } = await query(
    `SELECT DISTINCT scheduled_date FROM tasks
     WHERE user_id=$1 AND is_completed=TRUE
     ORDER BY scheduled_date DESC`,
    [userId]
  );

  let streak = 0;
  let expected = new Date();
  expected.setHours(0,0,0,0);

  for (const row of rows) {
    const d = new Date(row.scheduled_date);
    d.setHours(0,0,0,0);
    if (d.getTime() === expected.getTime()) {
      streak++;
      expected.setDate(expected.getDate() - 1);
    } else {
      break;
    }
  }

  await query(
    `INSERT INTO user_stats (user_id, current_streak, longest_streak, total_completed, last_activity_date, updated_at)
     VALUES ($1,$2,$2,$3,CURRENT_DATE,NOW())
     ON CONFLICT (user_id) DO UPDATE
       SET current_streak  = EXCLUDED.current_streak,
           longest_streak  = GREATEST(user_stats.longest_streak, EXCLUDED.longest_streak),
           total_completed = (SELECT COUNT(*) FROM tasks WHERE user_id=$1 AND is_completed=TRUE),
           last_activity_date = CURRENT_DATE,
           updated_at      = NOW()`,
    [userId, streak, rows.length]
  );
};

module.exports = { getHabits, createHabit, updateHabit, deleteHabit, completeHabit };
