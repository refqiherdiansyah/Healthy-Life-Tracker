'use client';

import { useEffect, useState } from 'react';
import {
  AreaChart, Area, BarChart, Bar, PieChart, Pie, Cell,
  XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer,
} from 'recharts';
import { fetchAdminStats } from '../../../lib/api';

const GRADIENT_COLORS = ['#e53935', '#ef5350', '#ff7043', '#ff8a65', '#ffb74d', '#ffd54f'];

interface DailyActive { date: string; active_users: number }
interface PopularHabit { name: string; completions: number }

export default function StatsPage() {
  const [stats,   setStats]   = useState<any>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchAdminStats().then(setStats).finally(() => setLoading(false));
  }, []);

  if (loading) {
    return (
      <div className="flex items-center justify-center h-screen">
        <div className="w-10 h-10 border-2 border-white/20 border-t-red-500 rounded-full animate-spin" />
      </div>
    );
  }

  const completionData = [
    { name: 'Completed', value: parseInt(stats.total_completed) },
    { name: 'Missed',    value: parseInt(stats.total_tasks) - parseInt(stats.total_completed) },
  ];

  return (
    <div className="p-8">
      <h1 className="text-2xl font-bold text-white mb-1">Platform Stats</h1>
      <p className="text-white/40 text-sm mb-8">Aggregate analytics across all users</p>

      {/* KPI strip */}
      <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-8">
        {[
          { label: 'Total Users',     value: stats?.total_users,       icon: '👥' },
          { label: 'Completion Rate', value: `${stats?.completion_rate}%`, icon: '📊' },
          { label: 'Avg Streak',      value: `${stats?.avg_streak}d`,  icon: '🔥' },
          { label: 'Max Streak',      value: `${stats?.max_streak}d`,  icon: '⭐' },
        ].map((k) => (
          <div key={k.label} className="bg-white/5 border border-white/10 rounded-2xl p-5">
            <div className="flex items-center justify-between">
              <p className="text-white/40 text-xs uppercase tracking-wider">{k.label}</p>
              <span className="text-2xl">{k.icon}</span>
            </div>
            <p className="text-3xl font-bold text-white mt-2">{k.value}</p>
          </div>
        ))}
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6 mb-6">
        {/* Overall Completion Donut */}
        <div className="bg-white/5 border border-white/10 rounded-2xl p-6">
          <h3 className="text-white font-bold mb-4">Overall Completion</h3>
          <ResponsiveContainer width="100%" height={200}>
            <PieChart>
              <Pie data={completionData} cx="50%" cy="50%" innerRadius={55} outerRadius={80}
                   dataKey="value" paddingAngle={4}>
                <Cell fill="#e53935" />
                <Cell fill="#ffffff15" />
              </Pie>
              <Tooltip
                contentStyle={{ backgroundColor: '#1a0000', border: '1px solid rgba(255,255,255,0.1)', borderRadius: 10 }}
                itemStyle={{ color: '#ff8a65' }}
              />
              <Legend formatter={(v) => <span className="text-white/60 text-xs">{v}</span>} />
            </PieChart>
          </ResponsiveContainer>
          <p className="text-center text-3xl font-bold text-white -mt-4">
            {stats.completion_rate}%
          </p>
        </div>

        {/* Daily Active Users – last 30 days */}
        <div className="lg:col-span-2 bg-white/5 border border-white/10 rounded-2xl p-6">
          <h3 className="text-white font-bold mb-1">Daily Active Users</h3>
          <p className="text-white/40 text-xs mb-4">Last 30 days</p>
          <ResponsiveContainer width="100%" height={200}>
            <AreaChart data={stats.daily_active} margin={{ left: 0, right: 0, top: 0, bottom: 0 }}>
              <defs>
                <linearGradient id="areaGrad" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%"  stopColor="#e53935" stopOpacity={0.5} />
                  <stop offset="95%" stopColor="#e53935" stopOpacity={0}   />
                </linearGradient>
              </defs>
              <CartesianGrid strokeDasharray="3 3" stroke="rgba(255,255,255,0.05)" />
              <XAxis dataKey="date" tick={{ fill: 'rgba(255,255,255,0.3)', fontSize: 10 }}
                     tickFormatter={(v) => { const d = new Date(v); return `${d.getMonth()+1}/${d.getDate()}`; }}
                     interval={6} axisLine={false} tickLine={false} />
              <YAxis tick={{ fill: 'rgba(255,255,255,0.3)', fontSize: 11 }} axisLine={false} tickLine={false} />
              <Tooltip
                contentStyle={{ backgroundColor: '#1a0000', border: '1px solid rgba(255,255,255,0.1)', borderRadius: 10 }}
                itemStyle={{ color: '#ff8a65' }}
              />
              <Area type="monotone" dataKey="active_users" stroke="#ef5350" strokeWidth={2.5}
                    fill="url(#areaGrad)" dot={false} />
            </AreaChart>
          </ResponsiveContainer>
        </div>
      </div>

      {/* Top habits horizontal bar */}
      <div className="bg-white/5 border border-white/10 rounded-2xl p-6">
        <h3 className="text-white font-bold mb-1">Top 10 Habits</h3>
        <p className="text-white/40 text-xs mb-4">Ranked by total completions</p>
        <ResponsiveContainer width="100%" height={280}>
          <BarChart data={stats.popular_habits.slice(0, 10)} layout="vertical"
                    margin={{ left: 20, right: 20, top: 0, bottom: 0 }}>
            <CartesianGrid strokeDasharray="3 3" stroke="rgba(255,255,255,0.05)" horizontal={false} />
            <XAxis type="number" tick={{ fill: 'rgba(255,255,255,0.4)', fontSize: 11 }} axisLine={false} tickLine={false} />
            <YAxis type="category" dataKey="name" width={120}
                   tick={{ fill: 'rgba(255,255,255,0.6)', fontSize: 11 }} axisLine={false} tickLine={false} />
            <Tooltip
              contentStyle={{ backgroundColor: '#1a0000', border: '1px solid rgba(255,255,255,0.1)', borderRadius: 10 }}
              itemStyle={{ color: '#ff8a65' }}
            />
            <Bar dataKey="completions" radius={[0, 6, 6, 0]}>
              {stats.popular_habits.slice(0,10).map((_: any, i: number) => (
                <Cell key={i} fill={GRADIENT_COLORS[i % GRADIENT_COLORS.length]} />
              ))}
            </Bar>
          </BarChart>
        </ResponsiveContainer>
      </div>
    </div>
  );
}
