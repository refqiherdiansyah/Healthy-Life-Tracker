import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/habit_provider.dart';
import '../../main.dart'; // ThemeModeNotifier

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HabitProvider>()
        ..fetchStats()
        ..fetchHabits()
        ..fetchNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth    = context.watch<AuthProvider>();
    final habits  = context.watch<HabitProvider>();
    final stats   = habits.userStats;
    final themeN  = context.watch<ThemeModeNotifier>();
    final isDark  = themeN.mode == ThemeMode.dark;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Top Bar ────────────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hello, ${auth.user?.fullName.split(' ').first ?? 'User'} 👋',
                                style: const TextStyle(color: Colors.white70, fontSize: 15),
                              ),
                              const Text(
                                'Healthy Life Tracker',
                                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        // Theme toggle
                        IconButton(
                          icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: Colors.white),
                          onPressed: () => themeN.toggle(),
                        ),
                        // Notification badge
                        Stack(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.notifications, color: Colors.white),
                              onPressed: () => Navigator.pushNamed(context, '/notifications'),
                            ),
                            if (habits.unreadCount > 0)
                              Positioned(
                                right: 8, top: 8,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
                                  child: Text(
                                    '${habits.unreadCount}',
                                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        // Avatar
                        GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/profile'),
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: AppColors.orangeRed,
                            child: Text(
                              (auth.user?.fullName.isNotEmpty == true)
                                  ? auth.user!.fullName[0].toUpperCase()
                                  : 'U',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Streak Card ────────────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: AppColors.cardGradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.brightRed.withOpacity(0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Start a new streak by\ncompleting habits',
                            style: TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${stats?.currentStreak ?? 0} Days',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Your Current streak 🔥',
                            style: TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              _MiniStat(label: 'Best', value: '${stats?.longestStreak ?? 0}d'),
                              const SizedBox(width: 24),
                              _MiniStat(label: 'Total', value: '${stats?.totalCompleted ?? 0}'),
                              const SizedBox(width: 24),
                              _MiniStat(label: 'Active', value: '${stats?.activeHabits ?? 0}'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── Nav Menu ───────────────────────────────────
                    const Text(
                      'Quick Access',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 14),
                    ..._navItems(context),
                  ],
                ),
              ),

              // ── FAB ────────────────────────────────────────────
              Positioned(
                bottom: 24,
                right: 20,
                child: FloatingActionButton(
                  onPressed: () => Navigator.pushNamed(context, '/activity'),
                  backgroundColor: AppColors.orange,
                  child: const Icon(Icons.add, color: Colors.white, size: 28),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _navItems(BuildContext context) {
    final items = [
      _NavItem(icon: Icons.calendar_today,  label: 'Today Activity',  route: '/activity',      color: Colors.redAccent),
      _NavItem(icon: Icons.bar_chart,        label: 'Your Stats',      route: '/stats',         color: Colors.orangeAccent),
      _NavItem(icon: Icons.landscape,        label: 'Challenges',      route: '/challenges',    color: Colors.deepOrangeAccent),
      _NavItem(icon: Icons.list_alt,         label: 'All Habits',      route: '/habits',        color: Colors.orange),
      _NavItem(icon: Icons.notifications,    label: 'Notifications',   route: '/notifications', color: Colors.amber),
      _NavItem(icon: Icons.person,           label: 'Profile',         route: '/profile',       color: Colors.pinkAccent),
    ];
    return items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _NavTile(item: item),
        )).toList();
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final String route;
  final Color color;
  const _NavItem({required this.icon, required this.label, required this.route, required this.color});
}

class _NavTile extends StatelessWidget {
  final _NavItem item;
  const _NavTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, item.route),
        borderRadius: BorderRadius.circular(50),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: item.color.withOpacity(0.85),
            borderRadius: BorderRadius.circular(50),
          ),
          child: Row(
            children: [
              Icon(item.icon, color: Colors.white, size: 26),
              const SizedBox(width: 16),
              Text(
                item.label,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const Spacer(),
              const Icon(Icons.chevron_right, color: Colors.white70),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
      ],
    );
  }
}
