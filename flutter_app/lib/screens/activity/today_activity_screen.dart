import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/app_models.dart';
import '../../providers/habit_provider.dart';
import 'add_habit_bottom_sheet.dart';

class TodayActivityScreen extends StatefulWidget {
  const TodayActivityScreen({super.key});
  @override
  State<TodayActivityScreen> createState() => _TodayActivityScreenState();
}

class _TodayActivityScreenState extends State<TodayActivityScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<HabitProvider>().fetchHabits());
  }

  List<DateTime> _weekDays() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return List.generate(7, (i) => monday.add(Duration(days: i)));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final habits = provider.habits.where((h) => h.isActive).toList();

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  // ── App Bar ──────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.menu, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Text(
                          'Today Activity',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                        ),
                      ],
                    ),
                  ),

                  // ── Horizontal Calendar ───────────────────────
                  _HorizontalCalendar(
                    days: _weekDays(),
                    selected: _selectedDate,
                    onSelect: (d) => setState(() => _selectedDate = d),
                  ),
                  const SizedBox(height: 16),

                  // ── Habit List ────────────────────────────────
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.55),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'DO ANYTIME',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                              letterSpacing: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (provider.loading)
                            const Center(child: CircularProgressIndicator(color: Colors.white))
                          else if (habits.isEmpty)
                            _EmptyState(onAdd: () => _openAddSheet(context))
                          else
                            Expanded(
                              child: ListView.separated(
                                itemCount: habits.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 10),
                                itemBuilder: (_, i) => _HabitTile(
                                  habit: habits[i],
                                  onComplete: () => provider.completeHabit(habits[i].id),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),

              // ── FAB ──────────────────────────────────────────
              Positioned(
                bottom: 24, right: 24,
                child: FloatingActionButton(
                  backgroundColor: AppColors.orange,
                  onPressed: () => _openAddSheet(context),
                  child: const Icon(Icons.add, color: Colors.white, size: 28),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddHabitBottomSheet(),
    );
  }
}

// ─── Horizontal 7-day calendar ───────────────────────────────
class _HorizontalCalendar extends StatelessWidget {
  final List<DateTime> days;
  final DateTime selected;
  final void Function(DateTime) onSelect;
  const _HorizontalCalendar({required this.days, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: days.length,
        itemBuilder: (_, i) {
          final d = days[i];
          final isSelected = DateFormat('yyyy-MM-dd').format(d) ==
              DateFormat('yyyy-MM-dd').format(selected);
          final dayLetter = DateFormat('E').format(d)[0].toUpperCase();

          return GestureDetector(
            onTap: () => onSelect(d),
            child: Container(
              width: 48,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: isSelected
                  ? BoxDecoration(
                      gradient: AppColors.cardGradient,
                      borderRadius: BorderRadius.circular(16),
                    )
                  : null,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dayLetter,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white60,
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${d.day}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Single habit tile ────────────────────────────────────────
class _HabitTile extends StatelessWidget {
  final HabitModel habit;
  final VoidCallback onComplete;
  const _HabitTile({required this.habit, required this.onComplete});

  IconData _iconFor(String? categoryIcon) {
    switch (categoryIcon) {
      case 'water_drop':     return Icons.water_drop;
      case 'fitness_center': return Icons.fitness_center;
      case 'psychology':     return Icons.psychology;
      case 'menu_book':      return Icons.menu_book;
      case 'home':           return Icons.home;
      default:               return Icons.check_circle_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: habit.isCompletedToday ? null : onComplete,
        borderRadius: BorderRadius.circular(50),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: habit.isCompletedToday
                ? Colors.green.withOpacity(0.7)
                : AppColors.mediumRed.withOpacity(0.85),
            borderRadius: BorderRadius.circular(50),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_iconFor(habit.categoryIcon), color: Colors.white, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      habit.description ?? habit.frequency,
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(
                habit.isCompletedToday ? Icons.check_circle : Icons.radio_button_unchecked,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          const Icon(Icons.add_task, color: Colors.white38, size: 64),
          const SizedBox(height: 16),
          const Text('No habits yet!', style: TextStyle(color: Colors.white54, fontSize: 16)),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onAdd,
            child: const Text('Add your first habit', style: TextStyle(color: AppColors.lightOrange)),
          ),
        ],
      ),
    );
  }
}
