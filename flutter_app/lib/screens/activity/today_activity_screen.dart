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
  State<TodayActivityScreen> createState() => _S();
}

class _S extends State<TodayActivityScreen> {
  DateTime _selected = DateTime.now();
  late PageController _pageCtrl;
  int _page = 0;
  static final _months = List.generate(12, (i) => DateTime(2026, i + 1, 1));

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _page = _months.indexWhere((m) => m.year == now.year && m.month == now.month);
    if (_page < 0) _page = 0;
    _pageCtrl = PageController(initialPage: _page);
  }

  @override
  void dispose() { _pageCtrl.dispose(); super.dispose(); }

  String _fmt(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  @override
  Widget build(BuildContext context) {
    final prov   = context.watch<HabitProvider>();
    final dStr   = _fmt(_selected);
    final list   = prov.habitsForDate(_selected);
    final todayS = _fmt(DateTime.now());
    final isToday = dStr == todayS;
    final doneCount = list.where((h) => prov.isDone(h.id, dStr)).length;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Stack(children: [
            Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 16, 4),
                child: Row(children: [
                  IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
                  const Expanded(child: Text('Today Activity', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20))),
                  Text(DateFormat('MMM d, yyyy').format(_selected), style: const TextStyle(color: Colors.white60, fontSize: 12)),
                ]),
              ),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                IconButton(icon: const Icon(Icons.chevron_left, color: Colors.white), onPressed: () {
                  if (_page > 0) { setState(() => _page--); _pageCtrl.previousPage(duration: const Duration(milliseconds: 250), curve: Curves.easeInOut); }
                }),
                Text(DateFormat('MMMM yyyy').format(_months[_page]), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                IconButton(icon: const Icon(Icons.chevron_right, color: Colors.white), onPressed: () {
                  if (_page < _months.length - 1) { setState(() => _page++); _pageCtrl.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeInOut); }
                }),
              ]),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'].map((d) => SizedBox(width: 40,
                    child: Text(d, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 10)))).toList())),
              const SizedBox(height: 4),
              SizedBox(height: 195, child: PageView.builder(
                controller: _pageCtrl, itemCount: _months.length,
                onPageChanged: (p) => setState(() => _page = p),
                itemBuilder: (_, idx) => _MonthGrid(
                  month: _months[idx], selected: _selected, prov: prov,
                  onSelect: (d) => setState(() => _selected = d)),
              )),
              const SizedBox(height: 10),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), borderRadius: BorderRadius.circular(20)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 8), child: Row(children: [
                      Text(isToday ? "TODAY'S HABITS" : DateFormat('MMM d').format(_selected).toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.4)),
                      const Spacer(),
                      if (list.isNotEmpty)
                        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(color: AppColors.brightRed.withOpacity(0.3), borderRadius: BorderRadius.circular(20)),
                            child: Text('$doneCount/${list.length} done', style: const TextStyle(color: Colors.white70, fontSize: 11))),
                    ])),
                    if (list.isEmpty)
                      Expanded(child: _Empty(date: _selected, onAdd: () => _openAdd(context)))
                    else
                      Expanded(child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 80),
                        itemCount: list.length,
                        itemBuilder: (_, i) {
                          final h = list[i];
                          final done = prov.isDone(h.id, dStr);
                          return _HabitCard(
                            habit: h, isDone: done,
                            onToggle: () => done ? prov.undoDone(h.id, dStr) : prov.markDone(h.id, dStr),
                          );
                        },
                      )),
                  ]),
                ),
              ),
              const SizedBox(height: 80),
            ]),
            Positioned(bottom: 24, right: 20, child: FloatingActionButton(
                backgroundColor: AppColors.orange, onPressed: () => _openAdd(context),
                child: const Icon(Icons.add, color: Colors.white, size: 28))),
          ]),
        ),
      ),
    );
  }

  void _openAdd(BuildContext ctx) => showModalBottomSheet(
        context: ctx, isScrollControlled: true, backgroundColor: Colors.transparent,
        builder: (_) => AddHabitBottomSheet(initialDate: _selected),
      );
}

class _MonthGrid extends StatelessWidget {
  final DateTime month, selected;
  final HabitProvider prov;
  final void Function(DateTime) onSelect;
  const _MonthGrid({required this.month, required this.selected, required this.prov, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month, 1);
    final days  = DateUtils.getDaysInMonth(month.year, month.month);
    final offset = (first.weekday - 1) % 7;
    final now = DateTime.now();

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 1, mainAxisSpacing: 2, crossAxisSpacing: 2),
      itemCount: offset + days,
      itemBuilder: (_, idx) {
        if (idx < offset) return const SizedBox();
        final day = DateTime(month.year, month.month, idx - offset + 1);
        final ds  = DateFormat('yyyy-MM-dd').format(day);
        final isSel = DateUtils.isSameDay(day, selected);
        final isToday = DateUtils.isSameDay(day, now);
        final habitsForDay = prov.habitsForDate(day);
        final allDone = habitsForDay.isNotEmpty && habitsForDay.every((h) => prov.isDone(h.id, ds));
        final someDone = habitsForDay.isNotEmpty && habitsForDay.any((h) => prov.isDone(h.id, ds));

        return GestureDetector(
          onTap: () => onSelect(day),
          child: Container(
            decoration: BoxDecoration(
              color: isSel ? AppColors.brightRed : (isToday ? Colors.white24 : Colors.transparent),
              borderRadius: BorderRadius.circular(8),
              border: isToday && !isSel ? Border.all(color: AppColors.lightOrange, width: 1.4) : null,
            ),
            child: Stack(alignment: Alignment.center, children: [
              Text('${day.day}', style: TextStyle(color: isSel ? Colors.white : Colors.white70,
                  fontWeight: isSel || isToday ? FontWeight.bold : FontWeight.normal, fontSize: 12)),
              if (allDone) Positioned(bottom: 3, child: Container(width: 5, height: 5, decoration: const BoxDecoration(color: Colors.greenAccent, shape: BoxShape.circle)))
              else if (someDone) Positioned(bottom: 3, child: Container(width: 5, height: 5, decoration: BoxDecoration(color: AppColors.lightOrange, shape: BoxShape.circle)))
              else if (habitsForDay.isNotEmpty) Positioned(bottom: 3, child: Container(width: 4, height: 4, decoration: BoxDecoration(color: Colors.white30, shape: BoxShape.circle))),
            ]),
          ),
        );
      },
    );
  }
}

class _HabitCard extends StatelessWidget {
  final HabitModel habit;
  final bool isDone;
  final VoidCallback onToggle;
  const _HabitCard({required this.habit, required this.isDone, required this.onToggle});

  IconData _icon() {
    switch (habit.categoryIcon) {
      case 'water_drop': return Icons.water_drop;
      case 'fitness_center': return Icons.fitness_center;
      case 'psychology': return Icons.psychology;
      case 'menu_book': return Icons.menu_book;
      case 'home': return Icons.home;
      case 'health_and_safety': return Icons.health_and_safety;
      case 'star': return Icons.star;
      case 'trending_up': return Icons.trending_up;
      default: return Icons.check_circle_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(color: Colors.transparent,
        child: InkWell(onTap: onToggle, borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isDone ? Colors.green.withOpacity(0.22) : AppColors.mediumRed.withOpacity(0.65),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDone ? Colors.greenAccent.withOpacity(0.5) : Colors.transparent),
            ),
            child: Row(children: [
              Container(width: 40, height: 40, decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(10)),
                  child: Icon(_icon(), color: Colors.white, size: 20)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(habit.name, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14,
                    decoration: isDone ? TextDecoration.lineThrough : null)),
                Wrap(spacing: 6, children: [
                  if (habit.categoryName != null) Text(habit.categoryName!, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                  if (habit.reminderTime != null) Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.alarm, size: 11, color: AppColors.lightOrange), const SizedBox(width: 2),
                    Text(habit.reminderTime!, style: const TextStyle(color: AppColors.lightOrange, fontSize: 11)),
                  ]),
                  if (habit.durationMins != null) Text('${habit.durationMins}min', style: const TextStyle(color: Colors.white54, fontSize: 11)),
                ]),
              ])),
              AnimatedSwitcher(duration: const Duration(milliseconds: 250),
                child: isDone
                    ? const Icon(Icons.check_circle, color: Colors.greenAccent, size: 26, key: ValueKey('d'))
                    : const Icon(Icons.radio_button_unchecked, color: Colors.white54, size: 26, key: ValueKey('t'))),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final DateTime date;
  final VoidCallback onAdd;
  const _Empty({required this.date, required this.onAdd});
  @override
  Widget build(BuildContext context) {
    final isToday = DateUtils.isSameDay(date, DateTime.now());
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.event_note, color: Colors.white24, size: 56),
      const SizedBox(height: 12),
      Text(isToday ? 'No habits for today' : 'No habits on ${DateFormat('MMM d').format(date)}',
          style: const TextStyle(color: Colors.white54, fontSize: 15)),
      const SizedBox(height: 8),
      TextButton.icon(onPressed: onAdd, icon: const Icon(Icons.add, color: AppColors.lightOrange),
          label: const Text('Add habit', style: TextStyle(color: AppColors.lightOrange))),
    ]));
  }
}
