import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/app_models.dart';
import '../../providers/habit_provider.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<HabitProvider>();
    final list = prov.challenges;
    final joined = list.where((c) => c.isJoined && !c.isCompleted).length;
    final done   = list.where((c) => c.isCompleted).length;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(padding: const EdgeInsets.fromLTRB(8, 12, 16, 8), child: Row(children: [
              IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
              const Expanded(child: Text('Challenges', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20))),
              const Text('🏆', style: TextStyle(fontSize: 22)),
            ])),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(children: [
              _Bubble('Active', '$joined', AppColors.brightRed),
              const SizedBox(width: 8),
              _Bubble('Completed', '$done', Colors.greenAccent.shade400),
              const SizedBox(width: 8),
              _Bubble('Available', '${list.length}', Colors.white38),
            ])),
            const SizedBox(height: 12),
            Expanded(
              child: list.isEmpty
                  ? const Center(child: Text('No challenges available', style: TextStyle(color: Colors.white54)))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      itemCount: list.length,
                      itemBuilder: (_, i) => _Card(
                        c: list[i],
                        onJoin: () => prov.joinChallenge(list[i].id),
                        onProgress: () => _progressDialog(context, list[i], prov),
                      ),
                    ),
            ),
          ]),
        ),
      ),
    );
  }

  void _progressDialog(BuildContext ctx, ChallengeModel c, HabitProvider p) {
    int v = c.progress;
    showDialog(context: ctx, builder: (_) => StatefulBuilder(builder: (_, setS) => AlertDialog(
      backgroundColor: const Color(0xFF1a0000), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(c.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Update your progress (${c.durationDays} days total)', style: const TextStyle(color: Colors.white60, fontSize: 13)),
        const SizedBox(height: 16),
        Slider(value: v.toDouble(), min: 0, max: c.durationDays.toDouble(), divisions: c.durationDays,
            activeColor: AppColors.brightRed, inactiveColor: Colors.white12, label: '$v days',
            onChanged: (x) => setS(() => v = x.round())),
        Text('$v / ${c.durationDays} days', style: const TextStyle(color: AppColors.lightOrange, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: () { if (v < c.durationDays) setS(() => v++); },
          icon: const Icon(Icons.add, size: 16), label: const Text('+ 1 Day Done Today'),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.mediumRed, foregroundColor: Colors.white, shape: const StadiumBorder()),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: Colors.white54))),
        ElevatedButton(onPressed: () { Navigator.pop(ctx); p.updateProgress(c.id, v); },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.brightRed, foregroundColor: Colors.white, shape: const StadiumBorder()),
            child: const Text('Save Progress')),
      ],
    )));
  }
}

class _Bubble extends StatelessWidget {
  final String label, value; final Color color;
  const _Bubble(this.label, this.value, this.color);
  @override
  Widget build(_) => Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12)),
      child: Column(children: [
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 20)),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
      ])));
}

class _Card extends StatelessWidget {
  final ChallengeModel c;
  final VoidCallback onJoin, onProgress;
  const _Card({required this.c, required this.onJoin, required this.onProgress});

  IconData _icon() {
    switch (c.icon) {
      case 'water_drop': return Icons.water_drop;
      case 'wb_sunny': return Icons.wb_sunny;
      case 'fitness_center': return Icons.fitness_center;
      case 'self_improvement': return Icons.self_improvement;
      case 'menu_book': return Icons.menu_book;
      default: return Icons.flag;
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = c.durationDays > 0 ? c.progress / c.durationDays : 0.0;
    return Container(margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.isCompleted ? Colors.greenAccent.withOpacity(0.6) : c.isJoined ? AppColors.brightRed.withOpacity(0.5) : Colors.white10, width: 1.5)),
      child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 52, height: 52, decoration: BoxDecoration(gradient: AppColors.cardGradient, borderRadius: BorderRadius.circular(14)),
              child: Icon(_icon(), color: Colors.white, size: 26)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            Text('${c.durationDays} days  •  ${c.categoryName ?? 'General'}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ])),
          if (c.isCompleted) const _Badge('✅ Done', Colors.green) else if (c.isJoined) const _Badge('🔥 Active', AppColors.brightRed),
        ]),
        if (c.description != null) ...[const SizedBox(height: 10), Text(c.description!, style: const TextStyle(color: Colors.white70, fontSize: 13))],
        if (c.isJoined) ...[
          const SizedBox(height: 14),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Progress: ${c.progress}/${c.durationDays} days', style: const TextStyle(color: Colors.white60, fontSize: 12)),
              Text('${(progress.clamp(0, 1) * 100).toStringAsFixed(0)}%', style: const TextStyle(color: AppColors.lightOrange, fontWeight: FontWeight.bold, fontSize: 12)),
            ]),
            const SizedBox(height: 6),
            ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: progress.clamp(0.0, 1.0).toDouble(),
                backgroundColor: Colors.white12, valueColor: AlwaysStoppedAnimation(c.isCompleted ? Colors.greenAccent : AppColors.lightOrange), minHeight: 10)),
          ]),
          const SizedBox(height: 12),
          if (!c.isCompleted)
            SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: onProgress, icon: const Icon(Icons.add, size: 16), label: const Text('Update Progress'),
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.lightOrange, side: const BorderSide(color: AppColors.lightOrange), shape: const StadiumBorder())))
          else
            const Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.emoji_events, color: Colors.amber), SizedBox(width: 8),
              Text('Challenge Completed! 🎊', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
            ])),
        ],
        if (!c.isJoined) ...[
          const SizedBox(height: 14),
          SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: onJoin, icon: const Icon(Icons.rocket_launch, size: 16),
              label: const Text('Join Challenge', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.brightRed, foregroundColor: Colors.white, shape: const StadiumBorder(), padding: const EdgeInsets.symmetric(vertical: 13)))),
        ],
      ])),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label; final Color color;
  const _Badge(this.label, this.color);
  @override
  Widget build(_) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.5))),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)));
}
