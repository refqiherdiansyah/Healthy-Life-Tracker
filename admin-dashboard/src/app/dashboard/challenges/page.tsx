'use client';

import { useEffect, useState } from 'react';
import { Trophy, Users, Calendar, CheckCircle } from 'lucide-react';
import { fetchAllChallenges } from '../../../lib/api';
import { Badge } from '../../../components/StatCard';

interface Challenge {
  id:            number;
  title:         string;
  description:   string;
  duration_days: number;
  category_name: string;
  icon:          string;
  // user_challenges aggregates would come from extended backend
}

const ICON_MAP: Record<string, string> = {
  water_drop:       '💧',
  wb_sunny:         '☀️',
  fitness_center:   '🏋️',
  self_improvement: '🧘',
  menu_book:        '📖',
};

const DURATION_COLOR = (days: number) =>
  days <= 7 ? 'green' : days <= 14 ? 'orange' : 'red';

export default function ChallengesPage() {
  const [challenges, setChallenges] = useState<Challenge[]>([]);
  const [loading,    setLoading]    = useState(true);
  const [error,      setError]      = useState('');

  useEffect(() => {
    fetchAllChallenges()
      .then(setChallenges)
      .catch((e) => setError(e.message))
      .finally(() => setLoading(false));
  }, []);

  if (loading) {
    return (
      <div className="flex items-center justify-center h-screen">
        <div className="w-10 h-10 border-2 border-white/20 border-t-red-500 rounded-full animate-spin" />
      </div>
    );
  }

  return (
    <div className="p-8">
      {/* Header */}
      <div className="flex items-center justify-between mb-8">
        <div>
          <h1 className="text-2xl font-bold text-white">Challenges</h1>
          <p className="text-white/40 text-sm">{challenges.length} active challenges</p>
        </div>
        <div className="flex items-center gap-2 text-amber-400">
          <Trophy size={20} />
          <span className="font-semibold text-sm">Challenge Management</span>
        </div>
      </div>

      {error && (
        <div className="bg-red-900/30 border border-red-500/40 rounded-xl p-4 text-red-300 mb-6">
          {error}
        </div>
      )}

      {/* Summary strip */}
      <div className="grid grid-cols-3 gap-4 mb-8">
        <div className="bg-white/5 border border-white/10 rounded-xl p-4">
          <p className="text-white/40 text-xs uppercase tracking-wider">Total Challenges</p>
          <p className="text-3xl font-bold text-white mt-1">{challenges.length}</p>
        </div>
        <div className="bg-white/5 border border-white/10 rounded-xl p-4">
          <p className="text-white/40 text-xs uppercase tracking-wider">Shortest</p>
          <p className="text-3xl font-bold text-white mt-1">
            {Math.min(...challenges.map((c) => c.duration_days))}d
          </p>
        </div>
        <div className="bg-white/5 border border-white/10 rounded-xl p-4">
          <p className="text-white/40 text-xs uppercase tracking-wider">Longest</p>
          <p className="text-3xl font-bold text-white mt-1">
            {Math.max(...challenges.map((c) => c.duration_days))}d
          </p>
        </div>
      </div>

      {/* Challenge Cards Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-5">
        {challenges.map((ch) => (
          <ChallengeCard key={ch.id} challenge={ch} />
        ))}
      </div>
    </div>
  );
}

function ChallengeCard({ challenge }: { challenge: Challenge }) {
  const emoji = ICON_MAP[challenge.icon] ?? '🎯';

  return (
    <div className="bg-white/5 border border-white/10 rounded-2xl p-5 hover:border-red-500/30 transition-all">
      <div className="flex items-start gap-4">
        <div className="w-14 h-14 flex-shrink-0 rounded-2xl bg-gradient-to-br from-red-600 to-orange-500
                        flex items-center justify-center text-2xl shadow-lg shadow-red-900/30">
          {emoji}
        </div>
        <div className="flex-1 min-w-0">
          <h3 className="text-white font-bold text-sm leading-tight">{challenge.title}</h3>
          <p className="text-white/40 text-xs mt-1 truncate">{challenge.category_name ?? 'General'}</p>
        </div>
      </div>

      <p className="text-white/60 text-xs mt-3 leading-relaxed line-clamp-2">
        {challenge.description}
      </p>

      <div className="flex items-center gap-3 mt-4">
        <div className="flex items-center gap-1.5 text-white/50 text-xs">
          <Calendar size={13} />
          <span>{challenge.duration_days} days</span>
        </div>

        <Badge
          label={`${challenge.duration_days}d`}
          color={DURATION_COLOR(challenge.duration_days) as any}
        />
      </div>

      {/* Progress bar placeholder - would use real participant data */}
      <div className="mt-4">
        <div className="flex justify-between text-xs text-white/40 mb-1.5">
          <span>Participants</span>
          <span>—</span>
        </div>
        <div className="h-1.5 bg-white/10 rounded-full overflow-hidden">
          <div
            className="h-full bg-gradient-to-r from-red-500 to-orange-400 rounded-full"
            style={{ width: '60%' }}
          />
        </div>
      </div>
    </div>
  );
}
