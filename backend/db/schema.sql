-- ============================================================
--  Healthy Life Tracker — PostgreSQL Schema
-- ============================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ─────────────────────────────────────────────────────────────
-- 1. USERS
-- ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS users (
  id            UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
  full_name     VARCHAR(255) NOT NULL,
  email         VARCHAR(255) UNIQUE NOT NULL,
  phone         VARCHAR(30),
  password_hash VARCHAR(255) NOT NULL,
  avatar_url    TEXT,
  is_admin      BOOLEAN      DEFAULT FALSE,
  created_at    TIMESTAMPTZ  DEFAULT NOW(),
  updated_at    TIMESTAMPTZ  DEFAULT NOW()
);

-- ─────────────────────────────────────────────────────────────
-- 2. CATEGORIES
-- ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS categories (
  id          SERIAL       PRIMARY KEY,
  name        VARCHAR(100) NOT NULL,
  icon        VARCHAR(80),
  color       VARCHAR(20)  DEFAULT '#E53935',
  description TEXT,
  created_at  TIMESTAMPTZ  DEFAULT NOW()
);

INSERT INTO categories (name, icon, color, description) VALUES
  ('Trending Habits',   'trending_up',       '#E53935', 'Most popular habits among users'),
  ('Staying at Home',   'home',              '#FF7043', 'Productive habits you can do indoors'),
  ('Preventive Care',   'health_and_safety', '#E91E63', 'Habits to keep you healthy'),
  ('Must-Have Habits',  'star',              '#9C27B0', 'Essential daily habits for everyone'),
  ('Fitness',           'fitness_center',    '#F44336', 'Physical exercise and movement'),
  ('Mental Health',     'psychology',        '#3F51B5', 'Mindfulness and wellbeing habits')
ON CONFLICT DO NOTHING;

-- ─────────────────────────────────────────────────────────────
-- 3. HABITS
-- ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS habits (
  id            UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       UUID         REFERENCES users(id) ON DELETE CASCADE,
  category_id   INTEGER      REFERENCES categories(id),
  name          VARCHAR(255) NOT NULL,
  description   TEXT,
  habit_type    VARCHAR(20)  CHECK (habit_type IN ('regular','one_time')) DEFAULT 'regular',
  frequency     VARCHAR(50)  DEFAULT 'daily',
  reminder_time TIME,
  target_value  INTEGER      DEFAULT 1,
  unit          VARCHAR(50),
  is_active     BOOLEAN      DEFAULT TRUE,
  created_at    TIMESTAMPTZ  DEFAULT NOW(),
  updated_at    TIMESTAMPTZ  DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_habits_user_id     ON habits(user_id);
CREATE INDEX IF NOT EXISTS idx_habits_category_id ON habits(category_id);

-- ─────────────────────────────────────────────────────────────
-- 4. TASKS  (per-day habit completion records)
-- ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS tasks (
  id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  habit_id        UUID        REFERENCES habits(id) ON DELETE CASCADE,
  user_id         UUID        REFERENCES users(id)  ON DELETE CASCADE,
  scheduled_date  DATE        NOT NULL,
  scheduled_time  TIME,
  is_completed    BOOLEAN     DEFAULT FALSE,
  completed_at    TIMESTAMPTZ,
  notes           TEXT,
  created_at      TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_tasks_user_date ON tasks(user_id, scheduled_date);
CREATE INDEX IF NOT EXISTS idx_tasks_habit_id  ON tasks(habit_id);

-- ─────────────────────────────────────────────────────────────
-- 5. USER STATS (denormalised for fast streak reads)
-- ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS user_stats (
  id                 UUID   PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id            UUID   UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  current_streak     INTEGER DEFAULT 0,
  longest_streak     INTEGER DEFAULT 0,
  total_completed    INTEGER DEFAULT 0,
  last_activity_date DATE,
  updated_at         TIMESTAMPTZ DEFAULT NOW()
);

-- ─────────────────────────────────────────────────────────────
-- 6. CHALLENGES
-- ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS challenges (
  id            SERIAL       PRIMARY KEY,
  title         VARCHAR(255) NOT NULL,
  description   TEXT,
  duration_days INTEGER      NOT NULL DEFAULT 7,
  category_id   INTEGER      REFERENCES categories(id),
  icon          VARCHAR(80),
  created_at    TIMESTAMPTZ  DEFAULT NOW()
);

INSERT INTO challenges (title, description, duration_days, category_id, icon) VALUES
  ('7-Day Water Challenge',    'Drink 8 glasses of water every day for 7 days.',     7,  1, 'water_drop'),
  ('14-Day Morning Routine',   'Wake up before 6 AM and complete a morning ritual.', 14, 4, 'wb_sunny'),
  ('30-Day Fitness Challenge', 'Exercise at least 30 minutes daily for 30 days.',    30, 5, 'fitness_center'),
  ('21-Day Mindfulness',       'Meditate or practice mindfulness for 21 days.',      21, 6, 'self_improvement'),
  ('7-Day Study Sprint',       'Study 2 hours daily for 7 consecutive days.',        7,  2, 'menu_book')
ON CONFLICT DO NOTHING;

CREATE TABLE IF NOT EXISTS user_challenges (
  id           UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id      UUID        REFERENCES users(id)       ON DELETE CASCADE,
  challenge_id INTEGER     REFERENCES challenges(id),
  started_at   TIMESTAMPTZ DEFAULT NOW(),
  completed_at TIMESTAMPTZ,
  progress     INTEGER     DEFAULT 0,
  is_completed BOOLEAN     DEFAULT FALSE,
  UNIQUE (user_id, challenge_id)
);

-- ─────────────────────────────────────────────────────────────
-- 7. NOTIFICATIONS
-- ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS notifications (
  id           UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id      UUID         REFERENCES users(id)  ON DELETE CASCADE,
  habit_id     UUID         REFERENCES habits(id) ON DELETE SET NULL,
  title        VARCHAR(255) NOT NULL,
  message      TEXT,
  is_read      BOOLEAN      DEFAULT FALSE,
  scheduled_at TIMESTAMPTZ,
  sent_at      TIMESTAMPTZ,
  created_at   TIMESTAMPTZ  DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id, is_read);

-- ─────────────────────────────────────────────────────────────
-- 8. AUTO-UPDATE TRIGGERS
-- ─────────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION trigger_set_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS set_users_timestamp  ON users;
DROP TRIGGER IF EXISTS set_habits_timestamp ON habits;

CREATE TRIGGER set_users_timestamp
  BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION trigger_set_timestamp();

CREATE TRIGGER set_habits_timestamp
  BEFORE UPDATE ON habits
  FOR EACH ROW EXECUTE FUNCTION trigger_set_timestamp();

-- Unique constraint so ON CONFLICT works in completeHabit
ALTER TABLE tasks DROP CONSTRAINT IF EXISTS tasks_habit_user_date_unique;
ALTER TABLE tasks ADD CONSTRAINT tasks_habit_user_date_unique
  UNIQUE (habit_id, user_id, scheduled_date);
