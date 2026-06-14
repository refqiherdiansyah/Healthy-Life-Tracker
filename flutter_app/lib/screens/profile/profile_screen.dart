import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../main.dart';
import '../../providers/auth_provider.dart';
import '../../providers/habit_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth    = context.watch<AuthProvider>();
    final habits  = context.watch<HabitProvider>();
    final themeN  = context.watch<ThemeModeNotifier>();
    final user    = auth.user;
    final stats   = habits.userStats;
    final isDark  = themeN.mode == ThemeMode.dark;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // ── Header ───────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 12, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        'Profile',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                      ),
                    ],
                  ),
                ),

                // ── Avatar + name ────────────────────────────
                const SizedBox(height: 20),
                Container(
                  width: 90, height: 90,
                  decoration: BoxDecoration(
                    gradient: AppColors.cardGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: AppColors.brightRed.withOpacity(0.5), blurRadius: 20),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      user?.fullName.isNotEmpty == true ? user!.fullName[0].toUpperCase() : 'U',
                      style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user?.fullName ?? 'User',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22),
                ),
                Text(
                  user?.email ?? '',
                  style: const TextStyle(color: Colors.white60, fontSize: 14),
                ),
                if (user?.phone != null) ...[
                  const SizedBox(height: 4),
                  Text(user!.phone!, style: const TextStyle(color: Colors.white54, fontSize: 13)),
                ],
                const SizedBox(height: 24),

                // ── Stats row ────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _ProfileStat(label: 'Streak',    value: '${stats?.currentStreak ?? 0}🔥'),
                      _Divider(),
                      _ProfileStat(label: 'Done',      value: '${stats?.totalCompleted ?? 0}'),
                      _Divider(),
                      _ProfileStat(label: 'Best',      value: '${stats?.longestStreak ?? 0}d'),
                      _Divider(),
                      _ProfileStat(label: 'Habits',    value: '${stats?.activeHabits ?? 0}'),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // ── Settings section ─────────────────────────
                _SectionHeader('Settings'),
                _SettingTile(
                  icon: isDark ? Icons.light_mode : Icons.dark_mode,
                  label: isDark ? 'Light Mode' : 'Dark Mode',
                  trailing: Switch(
                    value: isDark,
                    onChanged: (_) => themeN.toggle(),
                    activeColor: AppColors.lightOrange,
                  ),
                ),

                _SectionHeader('Data'),
                _SettingTile(
                  icon: Icons.download,
                  label: 'Export My Data (CSV)',
                  onTap: () => _exportCSV(context),
                ),
                _SettingTile(
                  icon: Icons.bar_chart,
                  label: 'View Stats',
                  onTap: () => Navigator.pushNamed(context, '/stats'),
                ),

                _SectionHeader('Account'),
                _SettingTile(
                  icon: Icons.notifications_outlined,
                  label: 'Notifications',
                  onTap: () => Navigator.pushNamed(context, '/notifications'),
                ),
                _SettingTile(
                  icon: Icons.logout,
                  label: 'Logout',
                  danger: true,
                  onTap: () => _logout(context),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _exportCSV(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('📊 CSV export started — check your downloads'),
        backgroundColor: Colors.green,
      ),
    );
    // Actual HTTP download would use url_launcher or dio
  }

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2A0000),
        title: const Text('Logout?', style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure you want to logout?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<AuthProvider>().logout();
              if (context.mounted) Navigator.pushReplacementNamed(context, '/welcome');
            },
            child: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String label;
  final String value;
  const _ProfileStat({required this.label, required this.value});
  @override
  Widget build(_) => Column(
        children: [
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ],
      );
}

class _Divider extends StatelessWidget {
  @override
  Widget build(_) => Container(width: 1, height: 36, color: Colors.white24);
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);
  @override
  Widget build(_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(color: Colors.white38, fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.w600),
          ),
        ),
      );
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;
  const _SettingTile({required this.icon, required this.label, this.trailing, this.onTap, this.danger = false});

  @override
  Widget build(_) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(14),
        ),
        child: ListTile(
          leading: Icon(icon, color: danger ? Colors.redAccent : Colors.white70),
          title: Text(
            label,
            style: TextStyle(color: danger ? Colors.redAccent : Colors.white, fontSize: 15),
          ),
          trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right, color: Colors.white38) : null),
          onTap: onTap,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      );
}
