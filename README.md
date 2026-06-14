# 💪 Healthy Life Tracker

A full-stack habit tracking application consisting of:

| Part | Tech | Port |
|------|------|------|
| **Mobile App** | Flutter (Material 3) | — |
| **Backend API** | Node.js + Express + PostgreSQL | 3001 |
| **Admin Dashboard** | Next.js 14 + Tailwind + Recharts | 3002 |

---

## 📁 Project Structure

```
healthy-life-tracker/
├── backend/                  ← Node.js REST API
│   ├── server.js
│   ├── .env.example
│   ├── db/
│   │   ├── connection.js
│   │   └── schema.sql        ← Run this first
│   ├── middleware/auth.js     ← JWT guard
│   ├── controllers/
│   │   ├── authController.js
│   │   ├── habitController.js
│   │   ├── statsController.js
│   │   ├── challengeController.js
│   │   └── combinedControllers.js
│   └── routes/
│       ├── auth.js, habits.js, stats.js
│       ├── challenges.js, notifications.js
│       ├── export.js, profile.js, categories.js
│       └── tasks.js
│
├── flutter_app/              ← Flutter mobile app
│   ├── pubspec.yaml
│   └── lib/
│       ├── main.dart          ← Entry point + routing
│       ├── config/
│       │   ├── theme.dart     ← Red/orange gradient theme
│       │   └── api_config.dart
│       ├── models/app_models.dart
│       ├── providers/
│       │   ├── auth_provider.dart
│       │   └── habit_provider.dart
│       └── screens/
│           ├── welcome_screen.dart
│           ├── auth/{login,signup}_screen.dart
│           ├── home/home_screen.dart
│           ├── activity/today_activity_screen.dart
│           ├── activity/add_habit_bottom_sheet.dart
│           ├── stats/stats_screen.dart
│           ├── challenges/challenges_screen.dart
│           ├── habits/all_habits_screen.dart
│           ├── notifications/notifications_screen.dart
│           └── profile/profile_screen.dart
│
└── admin-dashboard/          ← Next.js admin panel
    ├── package.json
    ├── .env.example
    └── src/
        ├── app/
        │   ├── page.tsx               ← Login
        │   └── dashboard/
        │       ├── page.tsx           ← Overview + charts
        │       ├── users/page.tsx
        │       ├── habits/page.tsx
        │       ├── stats/page.tsx
        │       └── challenges/page.tsx
        ├── components/
        │   ├── Sidebar.tsx
        │   └── StatCard.tsx
        └── lib/api.ts
```

---

## 🚀 Quick Start

### Prerequisites

- **Node.js** ≥ 18
- **PostgreSQL** ≥ 14
- **Flutter** ≥ 3.13 (with Dart ≥ 3.1)
- **npm** or **yarn**

---

## 1️⃣ Backend Setup

```bash
cd backend

# Install dependencies
npm install

# Configure environment
cp .env.example .env
# Edit .env — fill in DB_PASSWORD, JWT_SECRET, etc.

# Create PostgreSQL database
createdb healthy_life_tracker
# Or via psql:
psql -U postgres -c "CREATE DATABASE healthy_life_tracker;"

# Run schema (creates all tables + seed data)
psql -U postgres -d healthy_life_tracker -f db/schema.sql

# Start development server
npm run dev
# → http://localhost:3001

# Start production server
npm start
```

### Backend API Endpoints

| Method | Path | Auth | Description |
|--------|------|------|-------------|
| POST | `/api/auth/register` | ❌ | Register new user |
| POST | `/api/auth/login` | ❌ | Login, returns JWT |
| GET  | `/api/auth/me` | ✅ | Current user info |
| GET  | `/api/habits` | ✅ | List user habits |
| POST | `/api/habits` | ✅ | Create habit |
| PATCH | `/api/habits/:id` | ✅ | Update habit |
| DELETE | `/api/habits/:id` | ✅ | Delete habit |
| POST | `/api/habits/:id/complete` | ✅ | Complete habit today |
| GET  | `/api/categories` | ✅ | List categories |
| GET  | `/api/tasks?date=YYYY-MM-DD` | ✅ | Tasks for a date |
| POST | `/api/tasks` | ✅ | Create task |
| GET  | `/api/stats/summary` | ✅ | User streak + stats |
| GET  | `/api/stats/weekly` | ✅ | 7-day bar chart data |
| GET  | `/api/stats/daily` | ✅ | Daily breakdown |
| GET  | `/api/stats/admin` | ✅ Admin | Platform analytics |
| GET  | `/api/challenges` | ✅ | List challenges |
| POST | `/api/challenges/:id/join` | ✅ | Join a challenge |
| PATCH | `/api/challenges/:id/progress` | ✅ | Update progress |
| GET  | `/api/notifications` | ✅ | User notifications |
| POST | `/api/notifications` | ✅ | Create notification |
| PATCH | `/api/notifications/read-all` | ✅ | Mark all read |
| GET  | `/api/export/me` | ✅ | Download user CSV |
| GET  | `/api/export/all` | ✅ Admin | Download all CSV |
| GET  | `/api/profile` | ✅ | Get profile |
| PATCH | `/api/profile` | ✅ | Update profile |
| GET  | `/api/admin/users` | ✅ Admin | All users list |
| GET  | `/health` | ❌ | Health check |

---

## 2️⃣ Flutter App Setup

```bash
cd flutter_app

# Install Flutter packages
flutter pub get

# Edit API URL (IMPORTANT!)
# Open lib/config/api_config.dart and set baseUrl:
#   Android emulator: http://10.0.2.2:3001/api
#   iOS simulator:    http://localhost:3001/api
#   Physical device:  http://<your-machine-ip>:3001/api

# Run on Android emulator
flutter run

# Run on iOS simulator
flutter run -d iPhone

# Build APK for Android
flutter build apk --release

# Build IPA for iOS
flutter build ios --release
```

### Flutter Screens Overview

| Screen | Route | Description |
|--------|-------|-------------|
| Welcome | `/welcome` | Intro + Get Started |
| Login | `/login` | Email + password auth |
| Sign Up | `/signup` | Account creation |
| Home | `/home` | Dashboard + streak card + menu |
| Today Activity | `/activity` | Calendar + habit list |
| Stats | `/stats` | Charts + streak analytics |
| Challenges | `/challenges` | Join habit challenges |
| All Habits | `/habits` | Filter + swipe-delete |
| Notifications | `/notifications` | Reminders + mark read |
| Profile | `/profile` | Settings + export + logout |

### Flutter Packages Used

| Package | Purpose |
|---------|---------|
| `provider` | State management |
| `http` | API calls |
| `shared_preferences` | JWT token storage |
| `fl_chart` | Bar/line charts |
| `intl` | Date formatting |
| `share_plus` | CSV sharing |

---

## 3️⃣ Admin Dashboard Setup

```bash
cd admin-dashboard

# Install dependencies
npm install

# Configure environment
cp .env.example .env
# Set NEXT_PUBLIC_API_URL=http://localhost:3001/api

# Start development server
npm run dev
# → http://localhost:3002

# Build for production
npm run build
npm start
```

### Admin Login

Use the credentials you configured in the backend `.env`:

```
Email:    admin@healthylife.com
Password: Admin@1234
```

> **Create admin user manually in PostgreSQL:**
> ```sql
> -- First register via API, then elevate:
> UPDATE users SET is_admin = TRUE WHERE email = 'admin@healthylife.com';
> ```

### Admin Dashboard Pages

| Page | Path | Features |
|------|------|---------|
| Overview | `/dashboard` | KPI cards, popular habits bar chart, DAU line chart |
| Users | `/dashboard/users` | Searchable table, streak/completions, CSV export |
| Habits | `/dashboard/habits` | Filter by type/category, status badges, CSV export |
| Stats | `/dashboard/stats` | Donut, area, horizontal bar charts |
| Challenges | `/dashboard/challenges` | Challenge cards, duration badges |

---

## 🗄️ Database Schema Summary

```sql
users           -- id, full_name, email, phone, password_hash, is_admin
categories      -- id, name, icon, color               (6 seeded)
habits          -- id, user_id, category_id, name, habit_type, frequency
tasks           -- id, habit_id, user_id, scheduled_date, is_completed
user_stats      -- user_id, current_streak, longest_streak, total_completed
challenges      -- id, title, duration_days             (5 seeded)
user_challenges -- user_id, challenge_id, progress, is_completed
notifications   -- id, user_id, habit_id, title, is_read
```

---

## 🎨 Design System

| Element | Value |
|---------|-------|
| Primary background | `#8B0000` → `#3B0000` (gradient) |
| Card gradient | `#EF5350` → `#FF8A65` |
| Button gradient | `#E53935` → `#FF7043` |
| Typography | System font (Flutter), Inter (Web) |
| Corner radius | 16–28px |
| Dark mode | Supported (Flutter + toggle in Profile) |

---

## 🔒 Security Notes

- Passwords hashed with **bcrypt** (12 rounds)
- JWT tokens expire in **7 days** (configurable)
- Rate limiting: **100 requests / 15 min** per IP
- CORS restricted to configured `ALLOWED_ORIGINS`
- Helmet.js headers on all responses
- Admin routes protected by `is_admin` flag check

---

## 📦 CSV Export

| Export | Endpoint / Method | Columns |
|--------|----------|---------|
| My habits | `GET /api/export/me` | name, type, frequency, category, date, completed, notes |
| All data (admin) | `GET /api/export/all` | user, email, habit, category, date, completed, streak |
| Users list | Admin dashboard button | name, email, habits, streak, completions, joined |
| Habits list | Admin dashboard button | name, type, frequency, category, active, created |

---

## 🐛 Troubleshooting

| Issue | Fix |
|-------|-----|
| Flutter can't reach API | Set correct `baseUrl` in `api_config.dart` |
| PostgreSQL connection refused | Check `DB_HOST`, `DB_PORT`, `DB_PASSWORD` in `.env` |
| Admin login fails with 403 | Run `UPDATE users SET is_admin=TRUE WHERE email='...'` |
| JWT errors | Make sure `JWT_SECRET` is set and ≥ 32 chars |
| CORS errors in dashboard | Add `http://localhost:3002` to `ALLOWED_ORIGINS` |
| Schema already exists | Add `IF NOT EXISTS` guards (already included) |

---

## 📄 License

MIT — free to use and modify.
