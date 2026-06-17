import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../main.dart';
import '../../providers/auth_provider.dart';
import '../../providers/habit_provider.dart';
import '../activity/add_habit_bottom_sheet.dart';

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
      final p = context.read<HabitProvider>();
      p.fetchHabits();
      p.fetchNotifs();
      p.fetchChallenges();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth   = context.watch<AuthProvider>();
    final habits = context.watch<HabitProvider>();
    final theme  = context.watch<ThemeNotifier>();
    final isDark = theme.mode == ThemeMode.dark;
    final stats  = habits.stats;
    final today  = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final todayHabits = habits.habitsForDate(DateTime.now());
    final doneToday = todayHabits.where((h) => habits.isDone(h.id, today)).length;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Stack(
            children: [
              RefreshIndicator(
                onRefresh: () async {
                  await habits.fetchHabits();
                  await habits.fetchChallenges();
                  await habits.fetchNotifs();
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Top bar ──────────────────────────
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Hello, ${auth.user?.fullName.split(' ').first ?? 'there'} 👋',
                                    style: const TextStyle(color: Colors.white70, fontSize: 14)),
                                const Text('Healthy Life Tracker',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: Colors.white),
                            onPressed: () => theme.toggle(),
                          ),
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.notifications, color: Colors.white),
                                onPressed: () => Navigator.pushNamed(context, '/notifications'),
                              ),
                              if (habits.unread > 0)
                                Positioned(
                                  right: 6, top: 6,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                        color: AppColors.orange, shape: BoxShape.circle),
                                    child: Text('${habits.unread}',
                                        style: const TextStyle(
                                            color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                            ],
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pushNamed(context, '/profile'),
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: AppColors.orangeRed,
                              child: Text(
                                auth.user?.fullName.isNotEmpty == true
                                    ? auth.user!.fullName[0].toUpperCase() : 'U',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // ── Streak Card ──────────────────────
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: AppColors.cardGradient,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(color: AppColors.brightRed.withOpacity(0.4),
                                blurRadius: 16, offset: const Offset(0, 8)),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (stats?.currentStreak ?? 0) == 0
                                  ? 'Start a new streak by\ncompleting habits'
                                  : 'You\'re on fire! Keep\nthe momentum going',
                              style: const TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                            const SizedBox(height: 8),
                            Text('${stats?.currentStreak ?? 0} Days',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 38, fontWeight: FontWeight.bold)),
                            const Text('Your Current streak 🔥',
                                style: TextStyle(color: Colors.white70, fontSize: 13)),
                            const SizedBox(height: 16),
                            Row(children: [
                              _Mini('Best', '${stats?.longestStreak ?? 0}d'),
                              const SizedBox(width: 22),
                              _Mini('Total', '${stats?.totalCompleted ?? 0}'),
                              const SizedBox(width: 22),
                              _Mini('Active', '${stats?.activeHabits ?? 0}'),
                              const SizedBox(width: 22),
                              _Mini('Today', '$doneToday/${todayHabits.length}'),
                            ]),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ── Today's quick checklist ───────────
                      if (todayHabits.isNotEmpty) ...[
                        Row(
                          children: [
                            const Text('Today\'s Checklist',
                                style: TextStyle(
                                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => Navigator.pushNamed(context, '/activity'),
                              child: const Text('See all →',
                                  style: TextStyle(color: AppColors.lightOrange, fontSize: 12)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ...todayHabits.take(4).map((h) => _QuickHabitRow(
                              habit: h,
                              done: habits.isDone(h.id, today),
                              onTap: () {
                                if (habits.isDone(h.id, today)) {
                                  habits.undoDone(h.id, today);
                                } else {
                                  habits.markDone(h.id, today);
                                }
                              },
                            )),
                        const SizedBox(height: 16),
                      ] else
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                              color: Colors.black26, borderRadius: BorderRadius.circular(16)),
                          child: Column(children: [
                            const Icon(Icons.celebration, color: Colors.white38, size: 36),
                            const SizedBox(height: 8),
                            const Text('No habits scheduled for today',
                                style: TextStyle(color: Colors.white54, fontSize: 13)),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () => _openAdd(context),
                              child: const Text('+ Add your first habit',
                                  style: TextStyle(color: AppColors.lightOrange)),
                            ),
                          ]),
                        ),

                      // ── Quick Access menu ──────────────────
                      const Text('Quick Access',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 12),
                      _NavTile(Icons.calendar_today, 'Today Activity', '/activity', Colors.redAccent),
                      _NavTile(Icons.bar_chart, 'Your Stats', '/stats', Colors.orangeAccent),
                      _NavTile(Icons.landscape, 'Challenges', '/challenges', Colors.deepOrangeAccent,
                          badge: habits.challenges.where((c) => c.isJoined && !c.isCompleted).length),
                      _NavTile(Icons.list_alt, 'All Habits', '/habits', Colors.orange),
                      _NavTile(Icons.notifications, 'Notifications', '/notifications', Colors.amber,
                          badge: habits.unread),
                      _NavTile(Icons.person, 'Profile', '/profile', Colors.pinkAccent),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 20, right: 20,
                child: FloatingActionButton(
                  backgroundColor: AppColors.orange,
                  onPressed: () => _openAdd(context),
                  child: const Icon(Icons.add, color: Colors.white, size: 28),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openAdd(BuildContext ctx) => showModalBottomSheet(
        context: ctx, isScrollControlled: true, backgroundColor: Colors.transparent,
        builder: (_) => const AddHabitBottomSheet(),
      );
}

class _Mini extends StatelessWidget {
  final String label, value;
  const _Mini(this.label, this.value);
  @override
  Widget build(_) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
      ]);
}

class _QuickHabitRow extends StatelessWidget {
  final dynamic habit;
  final bool done;
  final VoidCallback onTap;
  const _QuickHabitRow({required this.habit, required this.done, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: done ? Colors.green.withOpacity(0.18) : Colors.black26,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: done ? Colors.greenAccent.withOpacity(0.4) : Colors.white10),
        ),
        child: Row(children: [
          Icon(done ? Icons.check_circle : Icons.radio_button_unchecked,
              color: done ? Colors.greenAccent : Colors.white38, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(habit.name,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    decoration: done ? TextDecoration.lineThrough : null,
                    decorationColor: Colors.white54)),
          ),
          if (habit.reminderTime != null)
            Text(habit.reminderTime!, style: const TextStyle(color: Colors.white38, fontSize: 11)),
        ]),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String label, route;
  final Color color;
  final int? badge;
  const _NavTile(this.icon, this.label, this.route, this.color, {this.badge});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(50),
          onTap: () => Navigator.pushNamed(context, route),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            decoration: BoxDecoration(color: color.withOpacity(0.85), borderRadius: BorderRadius.circular(50)),
            child: Row(children: [
              Icon(icon, color: Colors.white, size: 24),
              const SizedBox(width: 16),
              Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
              const Spacer(),
              if (badge != null && badge! > 0)
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(20)),
                  child: Text('$badge', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              const Icon(Icons.chevron_right, color: Colors.white70),
            ]),
          ),
        ),
      ),
    );
  }
}
