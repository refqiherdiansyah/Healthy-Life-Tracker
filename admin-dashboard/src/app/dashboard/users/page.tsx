'use client';

import { useEffect, useState } from 'react';
import { Search, Download, UserCircle } from 'lucide-react';
import { fetchAdminUsers } from '../../../lib/api';
import { DataTable, Badge } from '../../../components/StatCard';

interface AdminUser {
  id:              string;
  full_name:       string;
  email:           string;
  created_at:      string;
  current_streak:  number;
  total_completed: number;
  habit_count:     number;
}

export default function UsersPage() {
  const [users,   setUsers]   = useState<AdminUser[]>([]);
  const [query,   setQuery]   = useState('');
  const [loading, setLoading] = useState(true);
  const [error,   setError]   = useState('');

  useEffect(() => {
    fetchAdminUsers()
      .then(setUsers)
      .catch((e) => setError(e.message))
      .finally(() => setLoading(false));
  }, []);

  const filtered = users.filter(
    (u) =>
      u.full_name.toLowerCase().includes(query.toLowerCase()) ||
      u.email.toLowerCase().includes(query.toLowerCase())
  );

  const exportCSV = () => {
    const header = 'Name,Email,Habits,Streak,Completions,Joined\n';
    const rows   = filtered
      .map((u) =>
        `"${u.full_name}","${u.email}",${u.habit_count},${u.current_streak},${u.total_completed},"${new Date(u.created_at).toLocaleDateString()}"`
      )
      .join('\n');
    const blob = new Blob([header + rows], { type: 'text/csv' });
    const url  = URL.createObjectURL(blob);
    const a    = document.createElement('a');
    a.href     = url;
    a.download = `users_${Date.now()}.csv`;
    a.click();
  };

  const columns = [
    {
      key: 'full_name',
      label: 'User',
      render: (row: AdminUser) => (
        <div className="flex items-center gap-3">
          <div className="w-8 h-8 rounded-full bg-gradient-to-br from-red-500 to-orange-500
                          flex items-center justify-center text-white text-xs font-bold flex-shrink-0">
            {row.full_name[0]?.toUpperCase()}
          </div>
          <div>
            <p className="text-white font-medium text-sm">{row.full_name}</p>
            <p className="text-white/40 text-xs">{row.email}</p>
          </div>
        </div>
      ),
    },
    {
      key: 'habit_count',
      label: 'Habits',
      render: (row: AdminUser) => (
        <Badge label={`${row.habit_count} habits`} color="blue" />
      ),
    },
    {
      key: 'current_streak',
      label: 'Streak',
      render: (row: AdminUser) => (
        <span className="font-bold text-orange-400">
          {row.current_streak}🔥
        </span>
      ),
    },
    {
      key: 'total_completed',
      label: 'Completions',
      render: (row: AdminUser) => (
        <Badge
          label={`${row.total_completed}`}
          color={row.total_completed > 50 ? 'green' : row.total_completed > 10 ? 'orange' : 'default'}
        />
      ),
    },
    {
      key: 'created_at',
      label: 'Joined',
      render: (row: AdminUser) => (
        <span className="text-white/50 text-xs">
          {new Date(row.created_at).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' })}
        </span>
      ),
    },
  ];

  return (
    <div className="p-8">
      <div className="flex items-center justify-between mb-6">
        <div>
          <h1 className="text-2xl font-bold text-white">Users</h1>
          <p className="text-white/40 text-sm">{filtered.length} of {users.length} total users</p>
        </div>
        <button
          onClick={exportCSV}
          className="flex items-center gap-2 px-4 py-2 rounded-xl bg-white/10 border border-white/10
                     text-white/70 text-sm font-medium hover:bg-white/15 transition"
        >
          <Download size={16} />
          Export CSV
        </button>
      </div>

      {error && (
        <div className="bg-red-900/30 border border-red-500/40 rounded-xl p-4 text-red-300 mb-6">
          {error}
        </div>
      )}

      {/* Search */}
      <div className="relative mb-6">
        <Search className="absolute left-4 top-1/2 -translate-y-1/2 text-white/30" size={16} />
        <input
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder="Search by name or email…"
          className="w-full bg-white/5 border border-white/10 rounded-xl pl-10 pr-4 py-3
                     text-white placeholder-white/30 text-sm focus:outline-none focus:border-red-500/50 transition"
        />
      </div>

      {/* Table */}
      <div className="bg-white/5 border border-white/10 rounded-2xl overflow-hidden">
        <DataTable columns={columns} data={filtered} loading={loading} />
      </div>

      {/* Summary row */}
      {!loading && (
        <div className="grid grid-cols-3 gap-4 mt-6">
          {[
            { label: 'Total Users',   value: users.length },
            { label: 'Avg Streak',    value: `${Math.round(users.reduce((a, u) => a + u.current_streak, 0) / (users.length || 1))}d` },
            { label: 'Total Habits',  value: users.reduce((a, u) => a + u.habit_count, 0) },
          ].map((s) => (
            <div key={s.label} className="bg-white/5 border border-white/10 rounded-xl p-4">
              <p className="text-white/40 text-xs uppercase tracking-wider">{s.label}</p>
              <p className="text-white text-2xl font-bold mt-1">{s.value}</p>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
