import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/app_models.dart';
import '../../providers/habit_provider.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<HabitProvider>();
    final stats = prov.stats;
    final week  = prov.weekStats;
    final habits = prov.habits;

    final totalDone = week.fold(0, (s, w) => s + w.completed);
    final totalPoss = week.fold(0, (s, w) => s + w.total);
    final rate = totalPoss == 0 ? 0.0 : totalDone / totalPoss;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
                const Text('Your Stats', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: _Kpi(value: '${stats?.currentStreak ?? 0}', suffix: '🔥', label: 'Current Streak', sub: 'days', grad: true)),
                const SizedBox(width: 10),
                Expanded(child: _Kpi(value: '${stats?.longestStreak ?? 0}', suffix: '⭐', label: 'Best Streak', sub: 'days')),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _Kpi(value: '${stats?.totalCompleted ?? 0}', suffix: '✅', label: 'Total Done', sub: 'completions')),
                Expanded(child: _Kpi(value: '${(rate * 100).toStringAsFixed(0)}', suffix: '%', label: 'This Week', sub: 'completion rate', grad: rate >= 0.7)),
              ]),
              const SizedBox(height: 20),
              Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(20)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Weekly Activity', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('Last 7 days', style: TextStyle(color: Colors.white54, fontSize: 12)),
                    ])),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.brightRed.withOpacity(0.3), borderRadius: BorderRadius.circular(20)),
                        child: Text('$totalDone/$totalPoss done', style: const TextStyle(color: AppColors.lightOrange, fontWeight: FontWeight.bold, fontSize: 12))),
                  ]),
                  const SizedBox(height: 20),
                  SizedBox(height: 160, child: week.isEmpty
                      ? const Center(child: Text('Add habits to see activity here', style: TextStyle(color: Colors.white38)))
                      : _Chart(stats: week)),
                ]),
              ),
              const SizedBox(height: 16),
              Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(20)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Daily Breakdown', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 14),
                  ...week.reversed.map((w) => _DayRow(stat: w)),
                ]),
              ),
              const SizedBox(height: 16),
              if (habits.isNotEmpty)
                Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(20)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Habits by Category', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 14),
                    ..._byCategory(habits).entries.map((e) => Padding(padding: const EdgeInsets.only(bottom: 10),
                        child: Row(children: [
                          const Icon(Icons.label, color: AppColors.lightOrange, size: 14), const SizedBox(width: 8),
                          Expanded(child: Text(e.key, style: const TextStyle(color: Colors.white70, fontSize: 13))),
                          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                              decoration: BoxDecoration(color: AppColors.brightRed.withOpacity(0.3), borderRadius: BorderRadius.circular(20)),
                              child: Text('${e.value}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))),
                        ]))),
                  ]),
                ),
              const SizedBox(height: 16),
              Container(width: double.infinity, padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(gradient: AppColors.cardGradient, borderRadius: BorderRadius.circular(20)),
                child: Column(children: [
                  Text(_msg(stats?.currentStreak ?? 0), textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text('${stats?.currentStreak ?? 0} day streak  •  ${stats?.totalCompleted ?? 0} total completions',
                      style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ]),
              ),
              const SizedBox(height: 24),
            ]),
          ),
        ),
      ),
    );
  }

  Map<String, int> _byCategory(List<HabitModel> hs) {
    final m = <String, int>{};
    for (final h in hs) { final c = h.categoryName ?? 'General'; m[c] = (m[c] ?? 0) + 1; }
    return Map.fromEntries(m.entries.toList()..sort((a, b) => b.value.compareTo(a.value)));
  }

  String _msg(int s) {
    if (s == 0) return '🌱 Start your first streak today! Every habit begins with a single step.';
    if (s < 3)  return '🔥 You\'re on a $s-day streak! Keep the momentum going!';
    if (s < 7)  return '💪 $s days strong! You\'re building real habits now.';
    if (s < 14) return '⭐ Incredible! $s days of consistency — unstoppable!';
    if (s < 30) return '🏆 $s days! You are a habit master. Keep crushing it!';
    return '🌟 LEGENDARY! $s-day streak! Absolute inspiration!';
  }
}

class _Kpi extends StatelessWidget {
  final String value, suffix, label, sub;
  final bool grad;
  const _Kpi({required this.value, required this.suffix, required this.label, required this.sub, this.grad = false});
  @override
  Widget build(_) => Container(margin: const EdgeInsets.only(right: 0, left: 0), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(gradient: grad ? AppColors.cardGradient : null, color: grad ? null : Colors.black38, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
        const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 28)),
          const SizedBox(width: 4),
          Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(suffix, style: const TextStyle(fontSize: 17))),
        ]),
        Text(sub, style: const TextStyle(color: Colors.white, fontSize: 10)),
      ]));
}

class _Chart extends StatelessWidget {
  final List<DayStat> stats;
  const _Chart({required this.stats});
  double get _maxY { if (stats.isEmpty) return 5; final m = stats.map((s) => s.total).fold(0, (a, b) => a > b ? a : b); return (m + 1).clamp(5, 999).toDouble(); }
  @override
  Widget build(_) => BarChart(BarChartData(
        maxY: _maxY,
        gridData: FlGridData(show: true, getDrawingHorizontalLine: (_) => FlLine(color: Colors.white10, strokeWidth: 1), drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28, getTitlesWidget: (v, _) {
            final i = v.toInt(); if (i < 0 || i >= stats.length) return const SizedBox();
            final d = DateTime.parse(stats[i].date);
            return Text(DateFormat('E').format(d)[0], style: const TextStyle(color: Colors.white60, fontSize: 12));
          })),
        ),
        barGroups: List.generate(stats.length, (i) => BarChartGroupData(x: i, barRods: [
          BarChartRodData(toY: stats[i].completed.toDouble(),
              gradient: const LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [AppColors.mediumRed, AppColors.lightOrange]),
              width: 22, borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              backDrawRodData: BackgroundBarChartRodData(show: true, toY: _maxY, color: Colors.white10)),
        ])),
      ));
}

class _DayRow extends StatelessWidget {
  final DayStat stat;
  const _DayRow({required this.stat});
  @override
  Widget build(_) {
    final d = DateTime.parse(stat.date);
    final isToday = DateFormat('yyyy-MM-dd').format(DateTime.now()) == stat.date;
    return Padding(padding: const EdgeInsets.only(bottom: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(DateFormat('EEE, MMM d').format(d), style: TextStyle(color: isToday ? AppColors.lightOrange : Colors.white70, fontSize: 12, fontWeight: isToday ? FontWeight.bold : FontWeight.normal)),
        if (isToday) const Text(' ← today', style: TextStyle(color: AppColors.lightOrange, fontSize: 10)),
        const Spacer(),
        Text('${stat.completed}/${stat.total}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
      ]),
      const SizedBox(height: 5),
      ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: stat.rate, backgroundColor: Colors.white10,
          valueColor: AlwaysStoppedAnimation(stat.rate >= 0.8 ? Colors.greenAccent : stat.rate >= 0.5 ? AppColors.lightOrange : AppColors.brightRed), minHeight: 8)),
    ]));
  }
}
