import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/app_models.dart';
import '../../providers/habit_provider.dart';

class AddHabitBottomSheet extends StatefulWidget {
  const AddHabitBottomSheet({super.key});
  @override
  State<AddHabitBottomSheet> createState() => _AddHabitBottomSheetState();
}

class _AddHabitBottomSheetState extends State<AddHabitBottomSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  CategoryModel? _selectedCategory;
  String _frequency  = 'daily';
  TimeOfDay? _reminderTime;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        context.read<HabitProvider>().fetchCategories());
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a habit name')),
      );
      return;
    }
    setState(() => _loading = true);
    final habitType = _tabController.index == 0 ? 'regular' : 'one_time';
    final ok = await context.read<HabitProvider>().createHabit({
      'name':          _nameCtrl.text.trim(),
      'description':   _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      'category_id':   _selectedCategory?.id,
      'habit_type':    habitType,
      'frequency':     habitType == 'regular' ? _frequency : 'once',
      'reminder_time': _reminderTime != null
          ? '${_reminderTime!.hour.toString().padLeft(2, '0')}:${_reminderTime!.minute.toString().padLeft(2, '0')}'
          : null,
    });
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<HabitProvider>().categories;

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      maxChildSize: 0.95,
      minChildSize: 0.6,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.white38, borderRadius: BorderRadius.circular(2)),
            ),

            const Text(
              'Add New Habit',
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // ── Tabs: Regular / One-Time ──────────────────
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  gradient: AppColors.cardGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white54,
                tabs: const [
                  Tab(text: 'Regular Habit'),
                  Tab(text: 'One-Time Task'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Form ──────────────────────────────────────
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  _formLabel('Habit Name'),
                  _textField(_nameCtrl, 'e.g. Drink Water'),
                  const SizedBox(height: 16),

                  _formLabel('Description (optional)'),
                  _textField(_descCtrl, 'e.g. 4 times a day'),
                  const SizedBox(height: 20),

                  // ── Category chips ─────────────────────
                  _formLabel('Category'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: categories.map((cat) {
                      final sel = _selectedCategory?.id == cat.id;
                      return ChoiceChip(
                        label: Text(cat.name),
                        selected: sel,
                        onSelected: (_) => setState(() => _selectedCategory = cat),
                        backgroundColor: Colors.black26,
                        selectedColor: AppColors.brightRed,
                        labelStyle: TextStyle(
                          color: sel ? Colors.white : Colors.white70,
                          fontSize: 12,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // ── Frequency (only for regular) ────────
                  TabBarView(
                    controller: _tabController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      // Regular tab
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _formLabel('Frequency'),
                          const SizedBox(height: 8),
                          Row(
                            children: ['daily', 'weekly', 'monthly'].map((f) {
                              final sel = _frequency == f;
                              return Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: ChoiceChip(
                                  label: Text(f[0].toUpperCase() + f.substring(1)),
                                  selected: sel,
                                  onSelected: (_) => setState(() => _frequency = f),
                                  backgroundColor: Colors.black26,
                                  selectedColor: AppColors.brightRed,
                                  labelStyle: TextStyle(
                                    color: sel ? Colors.white : Colors.white70,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                      // One-time tab
                      const Text(
                        'This task will be completed once.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ── Reminder time ──────────────────────
                  _formLabel('Reminder Time (optional)'),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime: _reminderTime ?? TimeOfDay.now(),
                      );
                      if (t != null) setState(() => _reminderTime = t);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time, color: Colors.white70, size: 20),
                          const SizedBox(width: 10),
                          Text(
                            _reminderTime != null
                                ? _reminderTime!.format(context)
                                : 'Set reminder time',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const Spacer(),
                          if (_reminderTime != null)
                            GestureDetector(
                              onTap: () => setState(() => _reminderTime = null),
                              child: const Icon(Icons.close, color: Colors.white54, size: 18),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── Submit ────────────────────────────
                  GradientButton(
                    text: _loading ? 'Saving...' : 'Add Habit',
                    icon: _loading
                        ? const SizedBox(
                            width: 18, height: 18,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.check, color: Colors.white),
                    onPressed: _loading ? () {} : _submit,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _formLabel(String text) => Text(
        text,
        style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
      );

  Widget _textField(TextEditingController c, String hint) => TextField(
        controller: c,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white38),
          filled: true,
          fillColor: Colors.black26,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      );
}
