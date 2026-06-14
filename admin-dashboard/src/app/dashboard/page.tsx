'use client';

import { useEffect, useState } from 'react';
import {
  BarChart, Bar, LineChart, Line, XAxis, YAxis, CartesianGrid,
  Tooltip, ResponsiveContainer, Cell,
} from 'recharts';
import { Download } from 'lucide-react';
import { fetchAdminStats, downloadGlobalCSV } from '../../lib/api';
import { StatCard } from '../../components/StatCard';

interface AdminStats {
  total_users:     number;
  total_habits:    number;
  total_completed: number;
  total_tasks:     number;
  completion_rate: string;
  avg_streak:      number;
  max_streak:      number;
  popular_habits:  { name: string; completions: number }[];
  daily_active:    { date: string; active_users: number }[];
}

const COLORS = ['#e53935','#ef5350','#ff7043','#ff8a65','#ffb74d','#ffd54f'];

export default function DashboardPage() {
  const [stats,   setStats]   = useState<AdminStats | null>(null);
  const [loading, setLoading] = useState(true);
  const [error,   setError]   = useState('');

  useEffect(() => {
    fetchAdminStats()
      .then(setStats)
      .catch((e) => setError(e.message))
      .finally(() => setLoading(false));
  }, []);

  const formatDate = (dateStr: string) => {
    const d = new Date(dateStr);
    return `${d.getMonth() + 1}/${d.getDate()}`;
  };

  return (
    <div className="p-8">
      {/* Header */}
      <div className="flex items-center justify-between mb-8">
        <div>
          <h1 className="text-2xl font-bold text-white">Overview</h1>
          <p className="text-white/40 text-sm mt-1">
            {new Date().toLocaleDateString('en-US', { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' })}
          </p>
        </div>
        <button
          onClick={downloadGlobalCSV}
          className="flex items-center gap-2 px-4 py-2 rounded-xl bg-gradient-to-r from-red-600 to-orange-500
                     text-white text-sm font-semibold hover:opacity-90 transition"
        >
          <Download size={16} />
          Export All CSV
        </button>
      </div>

      {error && (
        <div className="bg-red-900/30 border border-red-500/40 rounded-xl p-4 text-red-300 mb-6">
          {error}
        </div>
      )}

      {loading ? (
        <div className="flex items-center justify-center h-64">
          <div className="w-10 h-10 border-2 border-white/20 border-t-red-500 rounded-full animate-spin" />
        </div>
      ) : stats ? (
        <>
          {/* KPI Cards */}
          <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-8">
            <StatCard label="Total Users"      value={stats.total_users}     icon="👥" gradient />
            <StatCard label="Active Habits"    value={stats.total_habits}    icon="✅" />
            <StatCard label="Completions"      value={stats.total_completed} icon="🏆" />
            <StatCard label="Completion Rate"  value={`${stats.completion_rate}%`} icon="📊" gradient />
          </div>

          <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-8">
            <StatCard label="Avg Streak"  value={`${stats.avg_streak}d`} icon="🔥" />
            <StatCard label="Best Streak" value={`${stats.max_streak}d`} icon="⭐" />
            <StatCard label="Total Tasks" value={stats.total_tasks}      icon="📋" />
            <StatCard label="Challenges"  value="5 Active"               icon="🎯" />
          </div>

          {/* Charts row */}
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
            {/* Popular Habits */}
            <div className="bg-white/5 border border-white/10 rounded-2xl p-6">
              <h3 className="text-white font-bold text-base mb-1">🏅 Most Popular Habits</h3>
              <p className="text-white/40 text-xs mb-4">By total completions</p>
              <ResponsiveContainer width="100%" height={220}>
                <BarChart data={stats.popular_habits.slice(0, 8)} layout="vertical"
                          margin={{ left: 20, right: 20, top: 0, bottom: 0 }}>
                  <CartesianGrid strokeDasharray="3 3" stroke="rgba(255,255,255,0.05)" horizontal={false} />
                  <XAxis type="number" tick={{ fill: 'rgba(255,255,255,0.4)', fontSize: 11 }} axisLine={false} tickLine={false} />
                  <YAxis type="category" dataKey="name" width={100}
                         tick={{ fill: 'rgba(255,255,255,0.6)', fontSize: 11 }} axisLine={false} tickLine={false} />
                  <Tooltip
                    contentStyle={{ backgroundColor: '#1a0000', border: '1px solid rgba(255,255,255,0.1)', borderRadius: 12 }}
                    labelStyle={{ color: 'white' }}
                    itemStyle={{ color: '#ff8a65' }}
                  />
                  <Bar dataKey="completions" radius={[0, 6, 6, 0]}>
                    {stats.popular_habits.map((_, i) => (
                      <Cell key={i} fill={COLORS[i % COLORS.length]} />
                    ))}
                  </Bar>
                </BarChart>
              </ResponsiveContainer>
            </div>

            {/* Daily Active Users */}
            <div className="bg-white/5 border border-white/10 rounded-2xl p-6">
              <h3 className="text-white font-bold text-base mb-1">📈 Daily Active Users</h3>
              <p className="text-white/40 text-xs mb-4">Last 30 days</p>
              <ResponsiveContainer width="100%" height={220}>
                <LineChart data={stats.daily_active}
                           margin={{ left: 0, right: 10, top: 0, bottom: 0 }}>
                  <CartesianGrid strokeDasharray="3 3" stroke="rgba(255,255,255,0.05)" />
                  <XAxis
                    dataKey="date"
                    tick={{ fill: 'rgba(255,255,255,0.4)', fontSize: 10 }}
                    tickFormatter={formatDate}
                    axisLine={false}
                    tickLine={false}
                    interval={6}
                  />
                  <YAxis tick={{ fill: 'rgba(255,255,255,0.4)', fontSize: 11 }} axisLine={false} tickLine={false} />
                  <Tooltip
                    contentStyle={{ backgroundColor: '#1a0000', border: '1px solid rgba(255,255,255,0.1)', borderRadius: 12 }}
                    labelStyle={{ color: 'white' }}
                    itemStyle={{ color: '#ff8a65' }}
                    labelFormatter={(v) => formatDate(String(v))}
                  />
                  <Line
                    type="monotone"
                    dataKey="active_users"
                    stroke="#ff7043"
                    strokeWidth={2.5}
                    dot={false}
                    activeDot={{ r: 5, fill: '#ff8a65' }}
                  />
                </LineChart>
              </ResponsiveContainer>
            </div>
          </div>
        </>
      ) : null}
    </div>
  );
}
