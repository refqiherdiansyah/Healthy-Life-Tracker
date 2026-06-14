'use client';

import Link from 'next/link';
import { usePathname, useRouter } from 'next/navigation';
import {
  LayoutDashboard, Users, ListChecks, BarChart2,
  Trophy, Bell, Download, LogOut, Activity,
} from 'lucide-react';
import { logoutAdmin } from '../lib/api';

const NAV = [
  { href: '/dashboard',            label: 'Overview',    icon: LayoutDashboard },
  { href: '/dashboard/users',      label: 'Users',       icon: Users           },
  { href: '/dashboard/habits',     label: 'Habits',      icon: ListChecks      },
  { href: '/dashboard/stats',      label: 'Stats',       icon: BarChart2       },
  { href: '/dashboard/challenges', label: 'Challenges',  icon: Trophy          },
];

export default function Sidebar() {
  const pathname = usePathname();
  const router   = useRouter();

  const handleLogout = () => {
    logoutAdmin();
    router.push('/');
  };

  return (
    <aside className="fixed left-0 top-0 h-screen w-60 bg-[#1a0000] border-r border-white/5
                      flex flex-col z-40">
      {/* Logo */}
      <div className="p-6 border-b border-white/5">
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-red-500 to-orange-500
                          flex items-center justify-center text-xl flex-shrink-0">
            💪
          </div>
          <div>
            <p className="text-white font-bold text-sm leading-tight">Healthy Life</p>
            <p className="text-white/40 text-xs">Admin Panel</p>
          </div>
        </div>
      </div>

      {/* Nav */}
      <nav className="flex-1 p-4 space-y-1">
        {NAV.map(({ href, label, icon: Icon }) => {
          const active = pathname === href || (href !== '/dashboard' && pathname.startsWith(href));
          return (
            <Link
              key={href}
              href={href}
              className={`flex items-center gap-3 px-4 py-3 rounded-xl text-sm font-medium transition-all
                ${active
                  ? 'bg-gradient-to-r from-red-600/80 to-orange-500/60 text-white shadow-lg shadow-red-900/30'
                  : 'text-white/50 hover:text-white hover:bg-white/5'
                }`}
            >
              <Icon size={18} />
              {label}
            </Link>
          );
        })}
      </nav>

      {/* Bottom actions */}
      <div className="p-4 border-t border-white/5 space-y-1">
        <button
          onClick={handleLogout}
          className="w-full flex items-center gap-3 px-4 py-3 rounded-xl text-sm font-medium
                     text-red-400 hover:bg-red-900/20 transition-all"
        >
          <LogOut size={18} />
          Logout
        </button>
      </div>
    </aside>
  );
}
