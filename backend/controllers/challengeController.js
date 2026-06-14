const { query } = require('../db/connection');

// GET /api/challenges
const getChallenges = async (req, res) => {
  try {
    const { rows } = await query(
      `SELECT ch.*,
              c.name AS category_name,
              uc.id          AS user_challenge_id,
              uc.started_at,
              uc.progress,
              uc.is_completed
       FROM challenges ch
       LEFT JOIN categories c ON c.id = ch.category_id
       LEFT JOIN user_challenges uc ON uc.challenge_id=ch.id AND uc.user_id=$1
       ORDER BY ch.id ASC`,
      [req.user.id]
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// POST /api/challenges/:id/join
const joinChallenge = async (req, res) => {
  try {
    const { id } = req.params;

    const ch = await query('SELECT * FROM challenges WHERE id=$1', [id]);
    if (!ch.rows.length) return res.status(404).json({ error: 'Challenge not found.' });

    const result = await query(
      `INSERT INTO user_challenges (user_id, challenge_id)
       VALUES ($1,$2)
       ON CONFLICT (user_id, challenge_id) DO NOTHING
       RETURNING *`,
      [req.user.id, id]
    );

    if (!result.rows.length) {
      return res.status(409).json({ message: 'Already joined this challenge.' });
    }
    res.status(201).json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// PATCH /api/challenges/:id/progress
const updateProgress = async (req, res) => {
  try {
    const { progress } = req.body;
    if (progress === undefined) return res.status(400).json({ error: 'progress required.' });

    const ch = await query('SELECT duration_days FROM challenges WHERE id=$1', [req.params.id]);
    if (!ch.rows.length) return res.status(404).json({ error: 'Challenge not found.' });

    const isCompleted = progress >= ch.rows[0].duration_days;

    const result = await query(
      `UPDATE user_challenges SET progress=$1, is_completed=$2, completed_at=$3
       WHERE challenge_id=$4 AND user_id=$5 RETURNING *`,
      [progress, isCompleted, isCompleted ? new Date() : null, req.params.id, req.user.id]
    );
    if (!result.rows.length) return res.status(404).json({ error: 'User challenge not found.' });
    res.json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// GET /api/challenges/leaderboard/:id
const getLeaderboard = async (req, res) => {
  try {
    const { rows } = await query(
      `SELECT u.full_name, u.avatar_url, uc.progress, uc.is_completed, uc.started_at
       FROM user_challenges uc
       JOIN users u ON u.id = uc.user_id
       WHERE uc.challenge_id=$1
       ORDER BY uc.progress DESC, uc.started_at ASC
       LIMIT 20`,
      [req.params.id]
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

module.exports = { getChallenges, joinChallenge, updateProgress, getLeaderboard };
