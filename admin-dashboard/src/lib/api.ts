import axios from 'axios';
import Cookies from 'js-cookie';

const BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'https://healthy-life-tracker-production-6bb5.up.railway.app/api';

export const api = axios.create({
  baseURL: BASE_URL,
  headers: { 'Content-Type': 'application/json' },
});

// Attach token from cookie on every request
api.interceptors.request.use((config) => {
  const token = Cookies.get('admin_token');
  if (token) config.headers.Authorization = `Bearer ${token}`;
  return config;
});

// Redirect to login on 401
api.interceptors.response.use(
  (res) => res,
  (err) => {
    if (err.response?.status === 401 && typeof window !== 'undefined') {
      Cookies.remove('admin_token');
      window.location.href = '/';
    }
    return Promise.reject(err);
  }
);

// ── Auth ──────────────────────────────────────────────────────
export const loginAdmin = async (email: string, password: string) => {
  const { data } = await api.post('/auth/login', { email, password });
  if (!data.user.is_admin) throw new Error('Admin access required.');
  Cookies.set('admin_token', data.token, { expires: 7, secure: true, sameSite: 'strict' });
  return data;
};

export const logoutAdmin = () => {
  Cookies.remove('admin_token');
};

// ── Stats ─────────────────────────────────────────────────────
export const fetchAdminStats = async () => {
  const { data } = await api.get('/stats/admin');
  return data;
};

// ── Users ─────────────────────────────────────────────────────
export const fetchAdminUsers = async () => {
  const { data } = await api.get('/admin/users');
  return data;
};

// ── Habits ───────────────────────────────────────────────────
export const fetchAllHabits = async () => {
  // Admin can fetch all habits (extend backend if needed)
  const { data } = await api.get('/habits');
  return data;
};

// ── Challenges ────────────────────────────────────────────────
export const fetchAllChallenges = async () => {
  const { data } = await api.get('/challenges');
  return data;
};

// ── Export ────────────────────────────────────────────────────
export const downloadGlobalCSV = () => {
  const token = Cookies.get('admin_token');
  const url   = `${BASE_URL}/export/all`;
  const a     = document.createElement('a');
  a.href      = url;
  // pass token via query for file downloads
  a.href      = `${url}?token=${token}`;
  a.download  = '';
  a.click();
};

export const isAuthenticated = () => !!Cookies.get('admin_token');
