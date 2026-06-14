import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/app_models.dart';
import '../../providers/habit_provider.dart';
import '../activity/add_habit_bottom_sheet.dart';

class AllHabitsScreen extends StatefulWidget {
  const AllHabitsScreen({super.key});
  @override
  State<AllHabitsScreen> createState() => _AllHabitsScreenState();
}

class _AllHabitsScreenState extends State<AllHabitsScreen> {
  int? _selectedCategoryId; // null = All
  String _selectedType = 'all'; // all | regular | one_time

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HabitProvider>()
        ..fetchHabits()
        ..fetchCategories();
    });
  }

  List<HabitModel> _filtered(List<HabitModel> all) {
    return all.where((h) {
      final catOk  = _selectedCategoryId == null ||
          h.categoryId == _selectedCategoryId.toString();
      final typeOk = _selectedType == 'all' || h.habitType == _selectedType;
      return catOk && typeOk;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider    = context.watch<HabitProvider>();
    final categories  = provider.categories;
    final filtered    = _filtered(provider.habits);

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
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
                      'All Habits',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                    ),
                    const Spacer(),
                    Text(
                      '${filtered.length} habits',
                      style: const TextStyle(color: Colors.white54, fontSize: 13),
                    ),
                  ],
                ),
              ),

              // ── Type filter tabs ─────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: ['all', 'regular', 'one_time'].map((t) {
                    final labels = {'all': 'All', 'regular': 'Regular', 'one_time': 'One-Time'};
                    final sel = _selectedType == t;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(labels[t]!),
                        selected: sel,
                        onSelected: (_) => setState(() => _selectedType = t),
                        backgroundColor: Colors.black26,
                        selectedColor: AppColors.brightRed,
                        labelStyle: TextStyle(
                          color: sel ? Colors.white : Colors.white70,
                          fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // ── Category chips ───────────────────────────
              if (categories.isNotEmpty)
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      // "All" chip
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: const Text('All'),
                          selected: _selectedCategoryId == null,
                          onSelected: (_) => setState(() => _selectedCategoryId = null),
                          backgroundColor: Colors.black26,
                          selectedColor: AppColors.orange,
                          labelStyle: TextStyle(
                            color: _selectedCategoryId == null ? Colors.white : Colors.white70,
                          ),
                        ),
                      ),
                      ...categories.map((cat) {
                        final sel = _selectedCategoryId == cat.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(cat.name),
                            selected: sel,
                            onSelected: (_) => setState(() => _selectedCategoryId = cat.id),
                            backgroundColor: Colors.black26,
                            selectedColor: AppColors.orange,
                            labelStyle: TextStyle(color: sel ? Colors.white : Colors.white70),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              const SizedBox(height: 12),

              // ── Habit list ───────────────────────────────
              Expanded(
                child: provider.loading
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : filtered.isEmpty
                        ? _buildEmpty()
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: filtered.length,
                            itemBuilder: (_, i) => _HabitListTile(
                              habit: filtered[i],
                              onDelete: () => _confirmDelete(context, filtered[i]),
                              onComplete: () => provider.completeHabit(filtered[i].id),
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.orange,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => const AddHabitBottomSheet(),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inbox, color: Colors.white24, size: 72),
          const SizedBox(height: 16),
          const Text('No habits found', style: TextStyle(color: Colors.white54, fontSize: 16)),
          const SizedBox(height: 8),
          const Text('Tap + to add a new habit', style: TextStyle(color: Colors.white38, fontSize: 13)),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext ctx, HabitModel habit) async {
    final confirm = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2A0000),
        title: const Text('Delete Habit?', style: TextStyle(color: Colors.white)),
        content: Text(
          'Are you sure you want to delete "${habit.name}"?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirm == true && ctx.mounted) ctx.read<HabitProvider>().deleteHabit(habit.id);
  }
}

class _HabitListTile extends StatelessWidget {
  final HabitModel habit;
  final VoidCallback onDelete;
  final VoidCallback onComplete;
  const _HabitListTile({required this.habit, required this.onDelete, required this.onComplete});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(habit.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        onDelete();
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade800,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black38,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            // Category color dot
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.check_circle_outline, color: Colors.white70, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(habit.name,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      _Chip(habit.categoryName ?? 'General'),
                      const SizedBox(width: 6),
                      _Chip(habit.frequency),
                      const SizedBox(width: 6),
                      _Chip(habit.habitType == 'regular' ? 'Regular' : 'One-Time'),
                    ],
                  ),
                ],
              ),
            ),
            // Complete today button
            if (!habit.isCompletedToday)
              IconButton(
                icon: const Icon(Icons.check_circle_outline, color: AppColors.lightOrange),
                onPressed: onComplete,
              )
            else
              const Icon(Icons.check_circle, color: Colors.green, size: 28),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip(this.label);
  @override
  Widget build(_) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.white12,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
      );
}
