import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/app_models.dart';
import '../../providers/habit_provider.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});
  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<HabitProvider>().fetchStats(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final stats    = provider.userStats;
    final weekly   = provider.weeklyStats;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── App Bar ─────────────────────────────────
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      'Your Stats',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                if (provider.loading)
                  const Center(child: CircularProgressIndicator(color: Colors.white))
                else ...[
                  // ── Streak Cards ─────────────────────────
                  Row(
                    children: [
                      Expanded(child: _StatCard(label: 'Current Streak', value: '${stats?.currentStreak ?? 0}🔥', sub: 'days')),
                      const SizedBox(width: 12),
                      Expanded(child: _StatCard(label: 'Best Streak', value: '${stats?.longestStreak ?? 0}⭐', sub: 'days')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _StatCard(label: 'Total Done', value: '${stats?.totalCompleted ?? 0}', sub: 'completions')),
                      const SizedBox(width: 12),
                      Expanded(child: _StatCard(label: 'Active Habits', value: '${stats?.activeHabits ?? 0}', sub: 'habits')),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Weekly Bar Chart ─────────────────────
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black38,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Weekly Activity',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        const Text('Last 7 days', style: TextStyle(color: Colors.white54, fontSize: 12)),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 160,
                          child: weekly.isEmpty
                              ? const Center(child: Text('No data yet', style: TextStyle(color: Colors.white54)))
                              : _WeeklyBarChart(stats: weekly),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Completion Rate ──────────────────────
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black38,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Completion Rate (7 days)',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        ...weekly.map((w) => _DayRow(stat: w)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Bar chart using fl_chart ─────────────────────────────────
class _WeeklyBarChart extends StatelessWidget {
  final List<WeeklyStat> stats;
  const _WeeklyBarChart({required this.stats});

  @override
  Widget build(BuildContext context) {
    return BarChart(
      BarChartData(
        maxY: _maxY,
        gridData: FlGridData(
          show: true,
          getDrawingHorizontalLine: (_) => FlLine(color: Colors.white12, strokeWidth: 1),
          drawVerticalLine: false,
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= stats.length) return const SizedBox();
                final d = DateTime.parse(stats[i].date);
                return Text(
                  DateFormat('E').format(d)[0],
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(stats.length, (i) {
          final s = stats[i];
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: s.completed.toDouble(),
                gradient: const LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [AppColors.mediumRed, AppColors.lightOrange],
                ),
                width: 22,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: _maxY,
                  color: Colors.white12,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  double get _maxY {
    if (stats.isEmpty) return 10;
    final max = stats.map((s) => s.total).reduce((a, b) => a > b ? a : b);
    return (max + 2).toDouble();
  }
}

// ─── Per-day completion row ───────────────────────────────────
class _DayRow extends StatelessWidget {
  final WeeklyStat stat;
  const _DayRow({required this.stat});

  @override
  Widget build(BuildContext context) {
    final d    = DateTime.parse(stat.date);
    final rate = stat.rate;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                DateFormat('EEE, MMM d').format(d),
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const Spacer(),
              Text(
                '${stat.completed}/${stat.total}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: rate,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation(
                rate >= 0.8
                    ? Colors.greenAccent
                    : rate >= 0.5
                        ? AppColors.lightOrange
                        : AppColors.brightRed,
              ),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Summary stat card ────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  const _StatCard({required this.label, required this.value, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 28)),
          Text(sub, style: const TextStyle(color: Colors.white60, fontSize: 11)),
        ],
      ),
    );
  }
}
