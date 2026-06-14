import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/app_models.dart';
import '../../providers/habit_provider.dart';

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});
  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<HabitProvider>().fetchChallenges(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider    = context.watch<HabitProvider>();
    final challenges  = provider.challenges;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              // ── Header ───────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      'Challenges',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                    ),
                  ],
                ),
              ),
              // Hero text
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Push yourself with habit challenges and earn streaks! 🏆',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),
              const SizedBox(height: 16),

              // ── List ─────────────────────────────────────
              Expanded(
                child: provider.loading
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : challenges.isEmpty
                        ? const Center(
                            child: Text('No challenges available', style: TextStyle(color: Colors.white54)),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: challenges.length,
                            itemBuilder: (_, i) => _ChallengeCard(
                              challenge: challenges[i],
                              onJoin: () => provider.joinChallenge(challenges[i].id),
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  final ChallengeModel challenge;
  final VoidCallback onJoin;
  const _ChallengeCard({required this.challenge, required this.onJoin});

  IconData _icon() {
    switch (challenge.icon) {
      case 'water_drop':     return Icons.water_drop;
      case 'wb_sunny':       return Icons.wb_sunny;
      case 'fitness_center': return Icons.fitness_center;
      case 'self_improvement': return Icons.self_improvement;
      case 'menu_book':      return Icons.menu_book;
      default:               return Icons.flag;
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = challenge.progress / challenge.durationDays;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.black38,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: challenge.isCompleted
              ? Colors.greenAccent.withOpacity(0.6)
              : challenge.isJoined
                  ? AppColors.lightOrange.withOpacity(0.5)
                  : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Icon circle
                Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                    gradient: AppColors.cardGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(_icon(), color: Colors.white, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        challenge.title,
                        style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${challenge.durationDays} days  •  ${challenge.categoryName ?? 'General'}',
                        style: const TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                // Status badge
                _StatusBadge(isJoined: challenge.isJoined, isCompleted: challenge.isCompleted),
              ],
            ),

            if (challenge.description != null) ...[
              const SizedBox(height: 10),
              Text(
                challenge.description!,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],

            if (challenge.isJoined) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'Progress: ${challenge.progress}/${challenge.durationDays} days',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const Spacer(),
                  Text(
                    '${(progress * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(color: AppColors.lightOrange, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  backgroundColor: Colors.white12,
                  valueColor: const AlwaysStoppedAnimation(AppColors.lightOrange),
                  minHeight: 8,
                ),
              ),
            ],

            if (!challenge.isJoined) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onJoin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brightRed,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Join Challenge', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],

            if (challenge.isCompleted) ...[
              const SizedBox(height: 10),
              Row(
                children: const [
                  Icon(Icons.emoji_events, color: Colors.amber, size: 18),
                  SizedBox(width: 6),
                  Text('Challenge completed!', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isJoined;
  final bool isCompleted;
  const _StatusBadge({required this.isJoined, required this.isCompleted});

  @override
  Widget build(BuildContext context) {
    if (isCompleted) {
      return const Chip(
        label: Text('Done', style: TextStyle(color: Colors.white, fontSize: 11)),
        backgroundColor: Colors.green,
        padding: EdgeInsets.symmetric(horizontal: 4),
      );
    }
    if (isJoined) {
      return const Chip(
        label: Text('Active', style: TextStyle(color: Colors.white, fontSize: 11)),
        backgroundColor: AppColors.brightRed,
        padding: EdgeInsets.symmetric(horizontal: 4),
      );
    }
    return const SizedBox();
  }
}
