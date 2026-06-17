import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/habit_provider.dart';

class AddHabitBottomSheet extends StatefulWidget {
  final DateTime? initialDate;
  final String? prefillName;
  final int? prefillCategoryId;
  final int? prefillDuration;
  const AddHabitBottomSheet({
    super.key, this.initialDate, this.prefillName, this.prefillCategoryId, this.prefillDuration,
  });
  @override
  State<AddHabitBottomSheet> createState() => _S();
}

class _S extends State<AddHabitBottomSheet> with SingleTickerProviderStateMixin {
  late TabController _tab;
  late TextEditingController _name, _desc;
  int? _catId;
  String _freq = 'daily';
  TimeOfDay? _reminder;
  DateTime? _start, _end, _taskDate;
  TimeOfDay? _taskTime;
  int _duration = 30;
  bool _loading = false;

  static const _cats = [
    {'id': 1, 'name': 'Trending', 'icon': Icons.trending_up, 'color': Color(0xFFE53935)},
    {'id': 2, 'name': 'Home', 'icon': Icons.home, 'color': Color(0xFFFF7043)},
    {'id': 3, 'name': 'Preventive', 'icon': Icons.health_and_safety, 'color': Color(0xFFE91E63)},
    {'id': 4, 'name': 'Must-Have', 'icon': Icons.star, 'color': Color(0xFF9C27B0)},
    {'id': 5, 'name': 'Fitness', 'icon': Icons.fitness_center, 'color': Color(0xFFF44336)},
    {'id': 6, 'name': 'Mental', 'icon': Icons.psychology, 'color': Color(0xFF3F51B5)},
  ];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _name = TextEditingController(text: widget.prefillName ?? '');
    _desc = TextEditingController();
    _catId = widget.prefillCategoryId;
    _duration = widget.prefillDuration ?? 30;
    _taskDate = widget.initialDate ?? DateTime.now();
    _start    = widget.initialDate ?? DateTime.now();
    _end      = DateTime(2026, 12, 31);
  }

  @override
  void dispose() { _tab.dispose(); _name.dispose(); _desc.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter a name'), backgroundColor: Colors.red));
      return;
    }
    setState(() => _loading = true);
    final regular = _tab.index == 0;
    await context.read<HabitProvider>().addHabit({
      'name': _name.text.trim(),
      'description': _desc.text.trim().isEmpty ? null : _desc.text.trim(),
      'category_id': _catId,
      'habit_type': regular ? 'regular' : 'one_time',
      'frequency': regular ? _freq : 'once',
      'start_date': regular && _start != null ? DateFormat('yyyy-MM-dd').format(_start!) : null,
      'end_date': regular && _end != null ? DateFormat('yyyy-MM-dd').format(_end!) : null,
      'scheduled_date': !regular && _taskDate != null ? DateFormat('yyyy-MM-dd').format(_taskDate!) : null,
      'reminder_time': regular
          ? (_reminder != null ? '${_reminder!.hour.toString().padLeft(2, '0')}:${_reminder!.minute.toString().padLeft(2, '0')}' : null)
          : (_taskTime != null ? '${_taskTime!.hour.toString().padLeft(2, '0')}:${_taskTime!.minute.toString().padLeft(2, '0')}' : null),
      'duration_mins': _duration,
    });
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.92, maxChildSize: 0.97, minChildSize: 0.5,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(children: [
          Container(margin: const EdgeInsets.only(top: 12, bottom: 8), width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.white38, borderRadius: BorderRadius.circular(2))),
          const Text('Add Habit / Task',
              style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12)),
            child: TabBar(
              controller: _tab,
              indicator: BoxDecoration(gradient: AppColors.cardGradient, borderRadius: BorderRadius.circular(10)),
              labelColor: Colors.white, unselectedLabelColor: Colors.white54,
              labelStyle: const TextStyle(fontSize: 12),
              tabs: const [Tab(text: '🔄 Regular Habit'), Tab(text: '☑️ One-Time Task')],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: TabBarView(controller: _tab, children: [
              _regularForm(ctrl),
              _oneTimeForm(ctrl),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _regularForm(ScrollController ctrl) => ListView(controller: ctrl, padding: const EdgeInsets.symmetric(horizontal: 20), children: [
        _lbl('Habit Name *'), _fld(_name, 'e.g. Drink Water', Icons.edit),
        const SizedBox(height: 12), _lbl('Description'), _fld(_desc, 'e.g. 8 glasses/day', Icons.notes),
        const SizedBox(height: 12), _lbl('Category'), _catGrid(),
        const SizedBox(height: 12), _lbl('Frequency'), _freqRow(),
        const SizedBox(height: 12), _lbl('Active Period (2026)'), _dateRange(),
        const SizedBox(height: 12), _lbl('Daily Reminder'), _timeField(_reminder, 'Set reminder', () async {
          final t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
          if (t != null) setState(() => _reminder = t);
        }, () => setState(() => _reminder = null)),
        const SizedBox(height: 12), _lbl('Duration per session'), _durationSlider(),
        const SizedBox(height: 24), _submitBtn(), const SizedBox(height: 24),
      ]);

  Widget _oneTimeForm(ScrollController ctrl) => ListView(controller: ctrl, padding: const EdgeInsets.symmetric(horizontal: 20), children: [
        _lbl('Task Name *'), _fld(_name, 'e.g. Doctor appointment', Icons.edit),
        const SizedBox(height: 12), _lbl('Description'), _fld(_desc, 'e.g. Annual check-up', Icons.notes),
        const SizedBox(height: 12), _lbl('Category'), _catGrid(),
        const SizedBox(height: 12), _lbl('Date'), _dateField(_taskDate, () async {
          final d = await showDatePicker(context: context, initialDate: _taskDate ?? DateTime.now(),
              firstDate: DateTime(2026, 1, 1), lastDate: DateTime(2026, 12, 31));
          if (d != null) setState(() => _taskDate = d);
        }),
        const SizedBox(height: 12), _lbl('Time'), _timeField(_taskTime, 'Set time', () async {
          final t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
          if (t != null) setState(() => _taskTime = t);
        }, () => setState(() => _taskTime = null)),
        const SizedBox(height: 12), _lbl('Duration'), _durationSlider(),
        const SizedBox(height: 24), _submitBtn(), const SizedBox(height: 24),
      ]);

  Widget _lbl(String t) => Padding(padding: const EdgeInsets.only(bottom: 6),
      child: Text(t, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)));

  Widget _fld(TextEditingController c, String hint, IconData icon) => TextField(
        controller: c, style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint, hintStyle: const TextStyle(color: Colors.white38),
          prefixIcon: Icon(icon, color: Colors.white38, size: 18),
          filled: true, fillColor: Colors.black26,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        ),
      );

  Widget _catGrid() => GridView.count(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3, childAspectRatio: 2.5, mainAxisSpacing: 8, crossAxisSpacing: 8,
        children: _cats.map((c) {
          final sel = _catId == c['id'];
          return GestureDetector(
            onTap: () => setState(() => _catId = sel ? null : c['id'] as int),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: sel ? (c['color'] as Color).withOpacity(0.4) : Colors.black26,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: sel ? (c['color'] as Color) : Colors.transparent, width: 1.5),
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(c['icon'] as IconData, size: 14, color: sel ? (c['color'] as Color) : Colors.white54),
                const SizedBox(width: 4),
                Text(c['name'] as String, style: TextStyle(color: sel ? Colors.white : Colors.white60, fontSize: 10)),
              ]),
            ),
          );
        }).toList(),
      );

  Widget _freqRow() => Wrap(spacing: 8, children: ['daily', 'weekly', 'monthly'].map((f) {
        final sel = _freq == f;
        return ChoiceChip(
          label: Text(f[0].toUpperCase() + f.substring(1)),
          selected: sel, onSelected: (_) => setState(() => _freq = f),
          backgroundColor: Colors.black26, selectedColor: AppColors.brightRed,
          labelStyle: TextStyle(color: sel ? Colors.white : Colors.white60),
        );
      }).toList());

  Widget _dateRange() => Row(children: [
        Expanded(child: _dateField(_start, () async {
          final d = await showDatePicker(context: context, initialDate: _start ?? DateTime.now(),
              firstDate: DateTime(2026, 1, 1), lastDate: DateTime(2026, 12, 31));
          if (d != null) setState(() => _start = d);
        }, label: 'Start')),
        const SizedBox(width: 10),
        const Icon(Icons.arrow_forward, color: Colors.white38, size: 16),
        const SizedBox(width: 10),
        Expanded(child: _dateField(_end, () async {
          final d = await showDatePicker(context: context, initialDate: _end ?? DateTime(2026, 12, 31),
              firstDate: _start ?? DateTime(2026, 1, 1), lastDate: DateTime(2026, 12, 31));
          if (d != null) setState(() => _end = d);
        }, label: 'End')),
      ]);

  Widget _dateField(DateTime? v, VoidCallback onTap, {String? label}) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            const Icon(Icons.calendar_today, color: Colors.white54, size: 15),
            const SizedBox(width: 8),
            Expanded(child: Text(v != null ? DateFormat('MMM d, yyyy').format(v) : (label ?? 'Pick date'),
                style: TextStyle(color: v != null ? Colors.white : Colors.white38, fontSize: 12))),
          ]),
        ),
      );

  Widget _timeField(TimeOfDay? v, String hint, VoidCallback onTap, VoidCallback onClear) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            const Icon(Icons.access_time, color: Colors.white54, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(v != null ? v.format(context) : hint,
                style: TextStyle(color: v != null ? Colors.white : Colors.white38))),
            if (v != null) GestureDetector(onTap: onClear, child: const Icon(Icons.close, color: Colors.white38, size: 16)),
          ]),
        ),
      );

  Widget _durationSlider() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Slider(value: _duration.toDouble(), min: 5, max: 180, divisions: 35,
            activeColor: AppColors.brightRed, inactiveColor: Colors.white12,
            label: '$_duration min', onChanged: (v) => setState(() => _duration = v.round())),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('5 min', style: TextStyle(color: Colors.white38, fontSize: 11)),
          Text('$_duration minutes', style: const TextStyle(color: AppColors.lightOrange, fontWeight: FontWeight.bold, fontSize: 13)),
          const Text('3 hrs', style: TextStyle(color: Colors.white38, fontSize: 11)),
        ])),
      ]);

  Widget _submitBtn() => GradientButton(
        text: _loading ? 'Saving...' : (_tab.index == 0 ? 'Add Regular Habit' : 'Add One-Time Task'),
        icon: _loading
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : const Icon(Icons.check, color: Colors.white),
        onPressed: _loading ? () {} : _submit,
      );
}
