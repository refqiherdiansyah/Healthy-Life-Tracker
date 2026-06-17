import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/app_models.dart';
import '../../providers/habit_provider.dart';
import '../activity/add_habit_bottom_sheet.dart';

class AllHabitsScreen extends StatefulWidget {
  const AllHabitsScreen({super.key});
  @override
  State<AllHabitsScreen> createState() => _S();
}

class _S extends State<AllHabitsScreen> with SingleTickerProviderStateMixin {
  int? _catId;
  String _type = 'all';
  String _search = '';
  final _searchCtrl = TextEditingController();
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() { _searchCtrl.dispose(); _tab.dispose(); super.dispose(); }

  List<HabitModel> _filtered(List<HabitModel> all) {
    return all.where((h) {
      final catOk = _catId == null || h.categoryId == _catId.toString();
      final typeOk = _type == 'all' || h.habitType == _type;
      final srchOk = _search.isEmpty || h.name.toLowerCase().contains(_search.toLowerCase()) || (h.categoryName ?? '').toLowerCase().contains(_search.toLowerCase());
      return catOk && typeOk && srchOk;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<HabitProvider>();
    final filtered = _filtered(prov.habits);
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(padding: const EdgeInsets.fromLTRB(8, 12, 16, 0), child: Row(children: [
              IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
              const Expanded(child: Text('All Habits', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20))),
              Text('${prov.habits.length} total', style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ])),
            TabBar(controller: _tab, indicatorColor: AppColors.brightRed, labelColor: Colors.white, unselectedLabelColor: Colors.white54,
              tabs: [
                Tab(text: 'My Habits (${prov.habits.length})'),
                Tab(text: 'Recommended (${prov.recommendations.length})'),
              ]),
            Expanded(child: TabBarView(controller: _tab, children: [
              _myHabitsTab(prov, filtered, today),
              _recommendedTab(prov),
            ])),
          ]),
        ),
      ),
      floatingActionButton: FloatingActionButton(backgroundColor: AppColors.orange, child: const Icon(Icons.add, color: Colors.white),
          onPressed: () => showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
              builder: (_) => const AddHabitBottomSheet())),
    );
  }

  Widget _myHabitsTab(HabitProvider prov, List<HabitModel> filtered, String today) {
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 8), child: TextField(
        controller: _searchCtrl, style: const TextStyle(color: Colors.white), onChanged: (v) => setState(() => _search = v),
        decoration: InputDecoration(hintText: 'Search habits...', hintStyle: const TextStyle(color: Colors.white38),
            prefixIcon: const Icon(Icons.search, color: Colors.white38, size: 20), filled: true, fillColor: Colors.black26,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(vertical: 10),
            suffixIcon: _search.isNotEmpty ? IconButton(icon: const Icon(Icons.close, color: Colors.white38, size: 16), onPressed: () { _searchCtrl.clear(); setState(() => _search = ''); }) : null))),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(children: ['all', 'regular', 'one_time'].map((t) {
        final labels = {'all': 'All', 'regular': 'Regular', 'one_time': 'One-Time'};
        final sel = _type == t;
        return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(labels[t]!), selected: sel, onSelected: (_) => setState(() => _type = t),
            backgroundColor: Colors.black26, selectedColor: AppColors.brightRed, labelStyle: TextStyle(color: sel ? Colors.white : Colors.white60, fontSize: 12)));
      }).toList())),
      const SizedBox(height: 6),
      SizedBox(height: 36, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
        Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: const Text('All'), selected: _catId == null, onSelected: (_) => setState(() => _catId = null),
            backgroundColor: Colors.black26, selectedColor: AppColors.orange, labelStyle: TextStyle(color: _catId == null ? Colors.white : Colors.white60, fontSize: 11))),
        ...prov.categories.map((c) { final sel = _catId == c.id;
          return Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(c.name.split(' ').first), selected: sel, onSelected: (_) => setState(() => _catId = sel ? null : c.id),
              backgroundColor: Colors.black26, selectedColor: AppColors.orange, labelStyle: TextStyle(color: sel ? Colors.white : Colors.white60, fontSize: 11))); }),
      ])),
      const SizedBox(height: 10),
      Expanded(child: filtered.isEmpty ? _buildEmpty() : ListView.builder(padding: const EdgeInsets.fromLTRB(14, 0, 14, 90), itemCount: filtered.length,
          itemBuilder: (_, i) => _Tile(
            habit: filtered[i],
            isDone: prov.isDone(filtered[i].id, today),
            onToggleDone: () { final h = filtered[i]; prov.isDone(h.id, today) ? prov.undoDone(h.id, today) : prov.markDone(h.id, today); },
            onToggleActive: () => prov.toggleActive(filtered[i].id),
            onDelete: () => _confirmDelete(context, filtered[i]),
          ))),
    ]);
  }

  Widget _recommendedTab(HabitProvider prov) {
    final recs = prov.recommendations;
    if (recs.isEmpty) {
      return const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('You\'ve added all recommended habits! 🎉', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54))));
    }
    final grouped = <String, List<RecommendedHabit>>{};
    for (final r in recs) { grouped.putIfAbsent(r.categoryName, () => []).add(r); }

    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 90), children: [
      Container(padding: const EdgeInsets.all(14), margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(color: AppColors.brightRed.withOpacity(0.15), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.brightRed.withOpacity(0.3))),
          child: const Row(children: [Icon(Icons.lightbulb, color: AppColors.lightOrange, size: 18), SizedBox(width: 10),
            Expanded(child: Text('Tap + to instantly add these popular habits to your list', style: TextStyle(color: Colors.white70, fontSize: 12)))])),
      ...grouped.entries.map((entry) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(bottom: 8, top: 6), child: Text(entry.key, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14))),
        ...entry.value.map((r) => _RecTile(rec: r, onAdd: () => _quickAdd(context, r))),
        const SizedBox(height: 10),
      ])),
    ]);
  }

  void _quickAdd(BuildContext ctx, RecommendedHabit r) async {
    await ctx.read<HabitProvider>().addHabit({
      'name': r.name, 'description': r.description, 'category_id': r.categoryId,
      'habit_type': 'regular', 'frequency': r.frequency,
      'start_date': DateFormat('yyyy-MM-dd').format(DateTime.now()),
      'end_date': '2026-12-31', 'duration_mins': r.durationMins,
    });
    if (!ctx.mounted) return;
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('✅ "${r.name}" added!'), backgroundColor: Colors.green.shade700, duration: const Duration(seconds: 2)));
  }

  Widget _buildEmpty() => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.inbox, color: Colors.white24, size: 72), const SizedBox(height: 16),
        Text(_search.isNotEmpty ? 'No habits match "$_search"' : 'No habits yet', style: const TextStyle(color: Colors.white54, fontSize: 16)),
        const SizedBox(height: 8), const Text('Tap + to add, or check Recommended tab', style: TextStyle(color: Colors.white38, fontSize: 13)),
      ]));

  Future<void> _confirmDelete(BuildContext ctx, HabitModel h) async {
    final ok = await showDialog<bool>(context: ctx, builder: (_) => AlertDialog(backgroundColor: const Color(0xFF2A0000),
      title: const Text('Delete Habit?', style: TextStyle(color: Colors.white)),
      content: Text('Delete "${h.name}"? This cannot be undone.', style: const TextStyle(color: Colors.white70)),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete', style: TextStyle(color: Colors.redAccent)))]));
    if (ok == true && ctx.mounted) ctx.read<HabitProvider>().deleteHabit(h.id);
  }
}

class _Tile extends StatelessWidget {
  final HabitModel habit;
  final bool isDone;
  final VoidCallback onToggleDone, onToggleActive, onDelete;
  const _Tile({required this.habit, required this.isDone, required this.onToggleDone, required this.onToggleActive, required this.onDelete});

  Color _catColor(String? id) {
    switch (id) {
      case '1': return const Color(0xFFE53935); case '2': return const Color(0xFFFF7043);
      case '3': return const Color(0xFFE91E63); case '4': return const Color(0xFF9C27B0);
      case '5': return const Color(0xFFF44336); case '6': return const Color(0xFF3F51B5);
      default: return Colors.white38;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(key: Key(habit.id), direction: DismissDirection.endToStart,
      confirmDismiss: (_) async { onDelete(); return false; },
      background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(color: Colors.red.shade900, borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.delete, color: Colors.white)),
      child: Opacity(opacity: habit.isActive ? 1.0 : 0.5, child: Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: isDone ? Colors.green.withOpacity(0.15) : Colors.black38, borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDone ? Colors.green.withOpacity(0.4) : Colors.white10)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(width: 4, height: 50, decoration: BoxDecoration(color: _catColor(habit.categoryId), borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(habit.name, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, decoration: isDone ? TextDecoration.lineThrough : null)),
                const SizedBox(height: 4),
                Wrap(spacing: 6, runSpacing: 4, children: [
                  _Tag(habit.categoryName ?? 'General'),
                  _Tag(habit.habitType == 'regular' ? '🔄 Regular' : '☑️ One-Time'),
                  _Tag(habit.displayFrequency),
                  if (habit.reminderTime != null) _Tag('⏰ ${habit.reminderTime}'),
                  if (habit.durationMins != null) _Tag('⏱ ${habit.durationMins}min'),
                  if (!habit.isActive) _Tag('⏸ Paused'),
                ]),
              ])),
              Column(children: [
                IconButton(icon: Icon(isDone ? Icons.check_circle : Icons.radio_button_unchecked, color: isDone ? Colors.greenAccent : Colors.white54, size: 24),
                    onPressed: habit.isActive ? onToggleDone : null, padding: EdgeInsets.zero, constraints: const BoxConstraints()),
              ]),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: OutlinedButton.icon(
                onPressed: onToggleActive,
                icon: Icon(habit.isActive ? Icons.pause : Icons.play_arrow, size: 14),
                label: Text(habit.isActive ? 'Pause' : 'Activate', style: const TextStyle(fontSize: 11)),
                style: OutlinedButton.styleFrom(foregroundColor: habit.isActive ? Colors.white60 : Colors.greenAccent,
                    side: BorderSide(color: habit.isActive ? Colors.white24 : Colors.greenAccent.withOpacity(0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 6), shape: const StadiumBorder()),
              )),
            ]),
          ]))),
    );
  }
}

class _RecTile extends StatelessWidget {
  final RecommendedHabit rec;
  final VoidCallback onAdd;
  const _RecTile({required this.rec, required this.onAdd});
  IconData _icon() { switch (rec.categoryIcon) {
    case 'water_drop': return Icons.water_drop; case 'fitness_center': return Icons.fitness_center;
    case 'psychology': return Icons.psychology; case 'menu_book': return Icons.menu_book;
    case 'home': return Icons.home; case 'health_and_safety': return Icons.health_and_safety;
    case 'star': return Icons.star; case 'trending_up': return Icons.trending_up;
    default: return Icons.check_circle_outline; } }
  @override
  Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Container(width: 38, height: 38, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10)), child: Icon(_icon(), color: AppColors.lightOrange, size: 18)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(rec.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          Text('${rec.description} • ${rec.durationMins}min', style: const TextStyle(color: Colors.white54, fontSize: 11)),
        ])),
        IconButton(icon: const Icon(Icons.add_circle, color: AppColors.brightRed, size: 26), onPressed: onAdd),
      ]));
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag(this.label);
  @override
  Widget build(_) => Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2), decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)));
}
