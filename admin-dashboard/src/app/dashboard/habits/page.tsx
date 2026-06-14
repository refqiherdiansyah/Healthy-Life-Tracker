'use client';

import { useEffect, useState } from 'react';
import { Search, Download } from 'lucide-react';
import { api } from '../../../lib/api';
import { DataTable, Badge } from '../../../components/StatCard';

interface Habit {
  id:            string;
  name:          string;
  habit_type:    string;
  frequency:     string;
  category_name: string;
  category_color:string;
  is_active:     boolean;
  created_at:    string;
}

export default function HabitsPage() {
  const [habits,  setHabits]  = useState<Habit[]>([]);
  const [query,   setQuery]   = useState('');
  const [typeFilter, setTypeFilter] = useState('all');
  const [loading, setLoading] = useState(true);
  const [error,   setError]   = useState('');

  useEffect(() => {
    api.get('/habits')
      .then((r) => setHabits(r.data))
      .catch((e) => setError(e.message))
      .finally(() => setLoading(false));
  }, []);

  const filtered = habits.filter((h) => {
    const matchQ    = h.name.toLowerCase().includes(query.toLowerCase()) ||
                      (h.category_name ?? '').toLowerCase().includes(query.toLowerCase());
    const matchType = typeFilter === 'all' || h.habit_type === typeFilter;
    return matchQ && matchType;
  });

  const exportCSV = () => {
    const header = 'Name,Type,Frequency,Category,Active,Created\n';
    const rows   = filtered.map((h) =>
      `"${h.name}","${h.habit_type}","${h.frequency}","${h.category_name ?? ''}",${h.is_active},"${new Date(h.created_at).toLocaleDateString()}"`
    ).join('\n');
    const blob = new Blob([header + rows], { type: 'text/csv' });
    const url  = URL.createObjectURL(blob);
    const a    = document.createElement('a');
    a.href = url; a.download = `habits_${Date.now()}.csv`; a.click();
  };

  const columns = [
    {
      key: 'name',
      label: 'Habit',
      render: (row: Habit) => (
        <div className="flex items-center gap-3">
          <div className="w-2 h-8 rounded-full" style={{ backgroundColor: row.category_color || '#e53935' }} />
          <div>
            <p className="text-white font-medium text-sm">{row.name}</p>
            <p className="text-white/40 text-xs">{row.category_name ?? 'Uncategorized'}</p>
          </div>
        </div>
      ),
    },
    {
      key: 'habit_type',
      label: 'Type',
      render: (row: Habit) => (
        <Badge
          label={row.habit_type === 'regular' ? 'Regular' : 'One-Time'}
          color={row.habit_type === 'regular' ? 'blue' : 'orange'}
        />
      ),
    },
    {
      key: 'frequency',
      label: 'Frequency',
      render: (row: Habit) => (
        <span className="text-white/60 text-sm capitalize">{row.frequency}</span>
      ),
    },
    {
      key: 'is_active',
      label: 'Status',
      render: (row: Habit) => (
        <Badge label={row.is_active ? 'Active' : 'Inactive'} color={row.is_active ? 'green' : 'default'} />
      ),
    },
    {
      key: 'created_at',
      label: 'Created',
      render: (row: Habit) => (
        <span className="text-white/40 text-xs">
          {new Date(row.created_at).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' })}
        </span>
      ),
    },
  ];

  const typeOptions = ['all', 'regular', 'one_time'];
  const typeLabels: Record<string, string> = { all: 'All', regular: 'Regular', one_time: 'One-Time' };

  return (
    <div className="p-8">
      {/* Header */}
      <div className="flex items-center justify-between mb-6">
        <div>
          <h1 className="text-2xl font-bold text-white">Habits</h1>
          <p className="text-white/40 text-sm">{filtered.length} of {habits.length} habits</p>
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

      {/* Filters row */}
      <div className="flex flex-col sm:flex-row gap-3 mb-6">
        <div className="relative flex-1">
          <Search className="absolute left-4 top-1/2 -translate-y-1/2 text-white/30" size={16} />
          <input
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Search habits or categories…"
            className="w-full bg-white/5 border border-white/10 rounded-xl pl-10 pr-4 py-3
                       text-white placeholder-white/30 text-sm focus:outline-none focus:border-red-500/50 transition"
          />
        </div>
        <div className="flex gap-2">
          {typeOptions.map((t) => (
            <button
              key={t}
              onClick={() => setTypeFilter(t)}
              className={`px-4 py-2 rounded-xl text-sm font-medium transition ${
                typeFilter === t
                  ? 'bg-gradient-to-r from-red-600 to-orange-500 text-white'
                  : 'bg-white/5 border border-white/10 text-white/60 hover:bg-white/10'
              }`}
            >
              {typeLabels[t]}
            </button>
          ))}
        </div>
      </div>

      {/* Summary cards */}
      <div className="grid grid-cols-3 gap-4 mb-6">
        {[
          { label: 'Total',    value: habits.length,                                         color: 'blue'    },
          { label: 'Regular',  value: habits.filter((h) => h.habit_type === 'regular').length, color: 'blue'   },
          { label: 'One-Time', value: habits.filter((h) => h.habit_type === 'one_time').length, color: 'orange' },
        ].map((s) => (
          <div key={s.label} className="bg-white/5 border border-white/10 rounded-xl p-4">
            <p className="text-white/40 text-xs uppercase tracking-wider">{s.label}</p>
            <p className="text-white text-2xl font-bold mt-1">{s.value}</p>
          </div>
        ))}
      </div>

      {/* Table */}
      <div className="bg-white/5 border border-white/10 rounded-2xl overflow-hidden">
        <DataTable columns={columns} data={filtered} loading={loading} />
      </div>
    </div>
  );
}
