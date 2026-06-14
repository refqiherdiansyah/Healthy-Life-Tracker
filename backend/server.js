require('dotenv').config();
const express    = require('express');
const cors       = require('cors');
const helmet     = require('helmet');
const rateLimit  = require('express-rate-limit');

const authRoutes         = require('./routes/auth');
const habitRoutes        = require('./routes/habits');
const categoryRoutes     = require('./routes/categories');
const taskRoutes         = require('./routes/tasks');
const statsRoutes        = require('./routes/stats');
const challengeRoutes    = require('./routes/challenges');
const notificationRoutes = require('./routes/notifications');
const exportRoutes       = require('./routes/export');
const profileRoutes      = require('./routes/profile');
const adminRoutes        = require('./routes/admin');

const app  = express();
const PORT = process.env.PORT || 3001;

// ─── Security ──────────────────────────────────────────────
app.use(helmet());

const allowedOrigins = (process.env.ALLOWED_ORIGINS || 'http://localhost:3000')
  .split(',').map(s => s.trim());

app.use(cors({
  origin: (origin, cb) => {
    if (!origin || allowedOrigins.includes(origin)) return cb(null, true);
    cb(new Error('CORS: origin not allowed'));
  },
  credentials: true,
}));

// ─── Rate Limiter ───────────────────────────────────────────
const limiter = rateLimit({
  windowMs: parseInt(process.env.RATE_LIMIT_WINDOW_MS || '900000'),
  max:      parseInt(process.env.RATE_LIMIT_MAX       || '100'),
  message:  { error: 'Too many requests. Please try again later.' },
});
app.use('/api/', limiter);

// ─── Body Parser ────────────────────────────────────────────
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// ─── Routes ─────────────────────────────────────────────────
app.use('/api/auth',          authRoutes);
app.use('/api/habits',        habitRoutes);
app.use('/api/categories',    categoryRoutes);
app.use('/api/tasks',         taskRoutes);
app.use('/api/stats',         statsRoutes);
app.use('/api/challenges',    challengeRoutes);
app.use('/api/notifications', notificationRoutes);
app.use('/api/export',        exportRoutes);
app.use('/api/profile',       profileRoutes);
app.use('/api/admin',         adminRoutes);

// ─── Health check ───────────────────────────────────────────
app.get('/health', (_req, res) => res.json({ status: 'ok', ts: new Date() }));

// ─── Global Error Handler ───────────────────────────────────
app.use((err, _req, res, _next) => {
  console.error('[ERROR]', err.message);
  res.status(err.status || 500).json({ error: err.message || 'Internal server error' });
});

app.listen(PORT, () =>
  console.log(`✅  Backend running → http://localhost:${PORT}`)
);

module.exports = app;
// Note: admin routes are already wired above as /api/admin
