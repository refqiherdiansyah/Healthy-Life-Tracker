const { query } = require('../db/connection');

// GET /api/stats/summary
const getSummary = async (req, res) => {
  try {
    const stats = await query(
      'SELECT * FROM user_stats WHERE user_id = $1',
      [req.user.id]
    );
    const habitCount = await query(
      'SELECT COUNT(*) FROM habits WHERE user_id=$1 AND is_active=TRUE', [req.user.id]
    );
    res.json({
      ...( stats.rows[0] || { current_streak: 0, longest_streak: 0, total_completed: 0 }),
      active_habits: parseInt(habitCount.rows[0].count),
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// GET /api/stats/weekly  — last 7 days completion counts
const getWeekly = async (req, res) => {
  try {
    const { rows } = await query(
      `SELECT
         scheduled_date::TEXT AS date,
         COUNT(*) FILTER (WHERE is_completed = TRUE)  AS completed,
         COUNT(*)                                       AS total
       FROM tasks
       WHERE user_id=$1 AND scheduled_date >= CURRENT_DATE - INTERVAL '6 days'
       GROUP BY scheduled_date
       ORDER BY scheduled_date ASC`,
      [req.user.id]
    );

    // Fill in missing days
    const map = {};
    rows.forEach(r => { map[r.date] = r; });
    const result = [];
    for (let i = 6; i >= 0; i--) {
      const d = new Date();
      d.setDate(d.getDate() - i);
      const key = d.toISOString().split('T')[0];
      result.push(map[key] || { date: key, completed: '0', total: '0' });
    }
    res.json(result);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// GET /api/stats/daily?date=YYYY-MM-DD
const getDaily = async (req, res) => {
  try {
    const date = req.query.date || new Date().toISOString().split('T')[0];
    const { rows } = await query(
      `SELECT t.*, h.name AS habit_name, h.description, c.name AS category,
              c.icon AS category_icon
       FROM tasks t
       JOIN habits h ON h.id = t.habit_id
       LEFT JOIN categories c ON c.id = h.category_id
       WHERE t.user_id=$1 AND t.scheduled_date=$2
       ORDER BY t.scheduled_time ASC NULLS LAST`,
      [req.user.id, date]
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// GET /api/stats/productivity — last 30 days, per category breakdown
const getProductivity = async (req, res) => {
  try {
    const { rows } = await query(
      `SELECT c.name AS category, c.color,
              COUNT(*) FILTER (WHERE t.is_completed=TRUE) AS completed,
              COUNT(*)                                      AS total
       FROM tasks t
       JOIN habits h ON h.id = t.habit_id
       LEFT JOIN categories c ON c.id = h.category_id
       WHERE t.user_id=$1 AND t.scheduled_date >= CURRENT_DATE - INTERVAL '29 days'
       GROUP BY c.name, c.color
       ORDER BY completed DESC`,
      [req.user.id]
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// GET /api/stats/admin  (admin only — aggregate data)
const getAdminStats = async (_req, res) => {
  try {
    const [usersR, habitsR, tasksR, streaksR] = await Promise.all([
      query('SELECT COUNT(*) FROM users WHERE is_admin=FALSE'),
      query('SELECT COUNT(*) FROM habits WHERE is_active=TRUE'),
      query('SELECT COUNT(*) FILTER (WHERE is_completed=TRUE) AS completed, COUNT(*) AS total FROM tasks'),
      query('SELECT AVG(current_streak)::NUMERIC(5,1) AS avg_streak, MAX(longest_streak) AS max_streak FROM user_stats'),
    ]);

    const popularHabits = await query(
      `SELECT h.name, COUNT(t.id) AS completions
       FROM tasks t JOIN habits h ON h.id=t.habit_id
       WHERE t.is_completed=TRUE
       GROUP BY h.name ORDER BY completions DESC LIMIT 10`
    );

    const dailyActive = await query(
      `SELECT scheduled_date::TEXT AS date, COUNT(DISTINCT user_id) AS active_users
       FROM tasks WHERE scheduled_date >= CURRENT_DATE - INTERVAL '29 days'
       GROUP BY scheduled_date ORDER BY scheduled_date`
    );

    res.json({
      total_users:     parseInt(usersR.rows[0].count),
      total_habits:    parseInt(habitsR.rows[0].count),
      total_completed: parseInt(tasksR.rows[0].completed),
      total_tasks:     parseInt(tasksR.rows[0].total),
      completion_rate: tasksR.rows[0].total > 0
        ? ((tasksR.rows[0].completed / tasksR.rows[0].total) * 100).toFixed(1)
        : '0',
      avg_streak:      streaksR.rows[0].avg_streak || 0,
      max_streak:      streaksR.rows[0].max_streak || 0,
      popular_habits:  popularHabits.rows,
      daily_active:    dailyActive.rows,
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

module.exports = { getSummary, getWeekly, getDaily, getProductivity, getAdminStats };
