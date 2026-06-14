interface StatCardProps {
  label:    string;
  value:    string | number;
  sub?:     string;
  icon?:    string;
  trend?:   number; // positive = green, negative = red
  gradient?: boolean;
}

export function StatCard({ label, value, sub, icon, trend, gradient }: StatCardProps) {
  return (
    <div
      className={`rounded-2xl p-5 ${
        gradient
          ? 'bg-card-gradient'
          : 'bg-white/5 border border-white/10'
      }`}
    >
      <div className="flex items-start justify-between">
        <div>
          <p className="text-white/60 text-xs font-semibold uppercase tracking-wider">{label}</p>
          <p className={`text-3xl font-bold mt-1 ${gradient ? 'text-white' : 'text-white'}`}>
            {value}
          </p>
          {sub && <p className="text-white/50 text-xs mt-1">{sub}</p>}
          {trend !== undefined && (
            <p className={`text-xs mt-1 font-medium ${trend >= 0 ? 'text-green-400' : 'text-red-400'}`}>
              {trend >= 0 ? '▲' : '▼'} {Math.abs(trend)}% vs last week
            </p>
          )}
        </div>
        {icon && <span className="text-3xl">{icon}</span>}
      </div>
    </div>
  );
}

interface TableProps<T> {
  columns: { key: string; label: string; render?: (row: T) => React.ReactNode }[];
  data:    T[];
  loading?: boolean;
}

export function DataTable<T extends Record<string, any>>({ columns, data, loading }: TableProps<T>) {
  if (loading) {
    return (
      <div className="flex items-center justify-center h-40">
        <div className="w-8 h-8 border-2 border-white/20 border-t-red-500 rounded-full animate-spin" />
      </div>
    );
  }

  return (
    <div className="overflow-x-auto">
      <table className="w-full text-sm">
        <thead>
          <tr className="border-b border-white/10">
            {columns.map((col) => (
              <th
                key={col.key}
                className="py-3 px-4 text-left text-white/40 font-semibold uppercase text-xs tracking-wider"
              >
                {col.label}
              </th>
            ))}
          </tr>
        </thead>
        <tbody className="divide-y divide-white/5">
          {data.length === 0 ? (
            <tr>
              <td colSpan={columns.length} className="py-10 text-center text-white/30">
                No data available
              </td>
            </tr>
          ) : (
            data.map((row, i) => (
              <tr key={i} className="hover:bg-white/3 transition-colors">
                {columns.map((col) => (
                  <td key={col.key} className="py-3 px-4 text-white/80">
                    {col.render ? col.render(row) : row[col.key] ?? '—'}
                  </td>
                ))}
              </tr>
            ))
          )}
        </tbody>
      </table>
    </div>
  );
}

export function Badge({
  label,
  color = 'default',
}: {
  label: string;
  color?: 'green' | 'red' | 'orange' | 'blue' | 'default';
}) {
  const colors = {
    green:   'bg-green-500/20 text-green-400 border-green-500/30',
    red:     'bg-red-500/20 text-red-400 border-red-500/30',
    orange:  'bg-orange-500/20 text-orange-400 border-orange-500/30',
    blue:    'bg-blue-500/20 text-blue-400 border-blue-500/30',
    default: 'bg-white/10 text-white/60 border-white/10',
  };
  return (
    <span className={`inline-flex items-center px-2 py-0.5 rounded-md text-xs font-medium border ${colors[color]}`}>
      {label}
    </span>
  );
}
