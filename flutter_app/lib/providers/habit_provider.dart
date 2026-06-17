import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/app_models.dart';

class HabitProvider extends ChangeNotifier {
  List<HabitModel>   _habits       = [];
  List<ChallengeModel> _challenges = [];
  List<NotifModel>   _notifs       = [];
  List<DayStat>      _weekStats    = [];
  UserStats?         _stats;
  bool               _loading      = false;

  // completion key: "habitId_YYYY-MM-DD"
  Map<String, bool>  _done         = {};

  List<HabitModel>   get habits      => _habits;
  List<ChallengeModel> get challenges => _challenges;
  List<NotifModel>   get notifs      => _notifs;
  List<DayStat>      get weekStats   => _weekStats;
  UserStats?         get stats       => _stats;
  bool               get loading     => _loading;
  int  get unread => _notifs.where((n) => !n.isRead).length;

  // ── Bootstrap (call once at startup) ──────────────────────
  Future<void> init() async {
    await _loadDone();
    await _loadHabits();
    await _loadChallenges();
    await _loadNotifs();
    _recalc();
    notifyListeners();
  }

  // ── Categories (built-in, no backend needed) ──────────────
  final categories = const [
    CategoryModel(id:1, name:'Trending Habits',  icon:'trending_up',       color:'#E53935'),
    CategoryModel(id:2, name:'Staying at Home',  icon:'home',              color:'#FF7043'),
    CategoryModel(id:3, name:'Preventive Care',  icon:'health_and_safety', color:'#E91E63'),
    CategoryModel(id:4, name:'Must-Have Habits', icon:'star',              color:'#9C27B0'),
    CategoryModel(id:5, name:'Fitness',          icon:'fitness_center',    color:'#F44336'),
    CategoryModel(id:6, name:'Mental Health',    icon:'psychology',        color:'#3F51B5'),
  ];

  // ── Habits ────────────────────────────────────────────────
  Future<void> fetchHabits() async {
    _loading = true; notifyListeners();
    final data = await ApiService.get('/habits');
    if (data != null && data is List) {
      _habits = data.map((e) => HabitModel.fromJson(e)).toList();
      _applyDoneToday();
      await _saveHabits();
    }
    _loading = false; _recalc(); notifyListeners();
  }

  Future<bool> addHabit(Map<String, dynamic> body) async {
    final catId = body['category_id'] as int?;
    final cat   = categories.firstWhere((c) => c.id == catId,
        orElse: () => const CategoryModel(id:0, name:'General'));

    final h = HabitModel(
      id:           '${DateTime.now().millisecondsSinceEpoch}',
      userId:       'local',
      name:         body['name'] ?? '',
      description:  body['description'],
      habitType:    body['habit_type'] ?? 'regular',
      frequency:    body['frequency'] ?? 'daily',
      reminderTime: body['reminder_time'],
      targetValue:  1,
      durationMins: body['duration_mins'],
      isActive:     true,
      categoryId:   catId?.toString(),
      categoryName: cat.name,
      categoryIcon: cat.icon,
      startDate:    body['start_date'],
      endDate:      body['end_date'],
      scheduledDate:body['scheduled_date'],
    );
    _habits.insert(0, h);
    await _saveHabits();
    _addNotif(
      title: '✅ New habit added: "${h.name}"',
      message: '${h.habitType == 'regular' ? '🔄 Regular' : '☑️ One-Time'} • ${cat.name}',
      habitName: h.name, type: 'habit_added');
    if (body['reminder_time'] != null) {
      _addNotif(
        title: '⏰ Reminder set: "${h.name}"',
        message: 'You will be reminded daily at ${body['reminder_time']}',
        habitName: h.name, type: 'reminder');
    }
    _recalc(); notifyListeners();
    ApiService.post('/habits', body); // sync in background
    return true;
  }

  Future<void> toggleActive(String habitId) async {
    final i = _habits.indexWhere((h) => h.id == habitId);
    if (i < 0) return;
    _habits[i].isActive = !_habits[i].isActive;
    final name = _habits[i].name;
    final active = _habits[i].isActive;
    await _saveHabits();
    _addNotif(
      title: active ? '▶️ Habit activated: "$name"' : '⏸ Habit paused: "$name"',
      message: active ? 'This habit is now active and will appear in your daily list'
                      : 'Paused. You can reactivate it anytime.',
      habitName: name, type: 'habit_toggle');
    _recalc(); notifyListeners();
  }

  Future<void> deleteHabit(String habitId) async {
    final h = _habits.firstWhere((h) => h.id == habitId, orElse: () => _habits.first);
    _habits.removeWhere((h) => h.id == habitId);
    _done.removeWhere((k, _) => k.startsWith('${habitId}_'));
    await _saveHabits(); await _saveDone();
    _addNotif(title: '🗑 Habit deleted: "${h.name}"', type: 'habit_deleted');
    _recalc(); notifyListeners();
    ApiService.delete('/habits/$habitId');
  }

  // ── Complete / undo a habit ───────────────────────────────
  Future<void> markDone(String habitId, String date) async {
    final key = '${habitId}_$date';
    _done[key] = true;
    _applyDoneToday();
    await _saveDone();
    final h = _habits.firstWhere((h) => h.id == habitId, orElse: () => _habits.first);
    _recalc();
    _addNotif(
      title: '🎉 "${h.name}" completed!',
      message: 'Great job! Keep the streak going 🔥 Streak: ${_stats?.currentStreak ?? 0} days',
      habitName: h.name, type: 'completion');
    notifyListeners();
    ApiService.post('/habits/$habitId/complete', {});
  }

  Future<void> undoDone(String habitId, String date) async {
    _done.remove('${habitId}_$date');
    _applyDoneToday();
    await _saveDone();
    _recalc(); notifyListeners();
  }

  bool isDone(String habitId, String date) => _done['${habitId}_$date'] == true;

  // ── Habits for a specific date ────────────────────────────
  List<HabitModel> habitsForDate(DateTime date) {
    final ds = _fmt(date);
    return _habits.where((h) {
      if (!h.isActive) return false;
      if (h.habitType == 'one_time') return h.scheduledDate == ds;
      if (h.startDate != null && ds.compareTo(h.startDate!) < 0) return false;
      if (h.endDate   != null && ds.compareTo(h.endDate!)   > 0) return false;
      return true;
    }).toList();
  }

  // ── Recommendations (habits not yet added) ────────────────
  List<RecommendedHabit> get recommendations {
    final existing = _habits.map((h) => h.name.toLowerCase()).toSet();
    return kRecommendations.where((r) => !existing.contains(r.name.toLowerCase())).toList();
  }

  // ── Challenges ────────────────────────────────────────────
  Future<void> fetchChallenges() async {
    final data = await ApiService.get('/challenges');
    if (data != null && data is List) {
      final remote = data.map((e) => ChallengeModel.fromJson(e)).toList();
      // Merge saved join state
      for (int i = 0; i < remote.length; i++) {
        final saved = _challenges.firstWhere((c) => c.id == remote[i].id,
            orElse: () => remote[i]);
        remote[i].isJoined    = saved.isJoined;
        remote[i].progress    = saved.progress;
        remote[i].isCompleted = saved.isCompleted;
      }
      _challenges = remote;
    }
    if (_challenges.isEmpty) _challenges = _defaultChallenges();
    await _loadChallenges(); // overlay saved state
    notifyListeners();
  }

  Future<void> joinChallenge(int id) async {
    final i = _challenges.indexWhere((c) => c.id == id);
    if (i < 0) return;
    _challenges[i].isJoined = true;
    _challenges[i].progress = 0;
    await _saveChallenges();
    _addNotif(
      title: '🏆 Challenge joined: "${_challenges[i].title}"',
      message: '${_challenges[i].durationDays}-day challenge started! Complete habits daily to progress.',
      type: 'challenge');
    notifyListeners();
    ApiService.post('/challenges/$id/join', {});
  }

  Future<void> updateProgress(int id, int progress) async {
    final i = _challenges.indexWhere((c) => c.id == id);
    if (i < 0) return;
    _challenges[i].progress = progress;
    if (progress >= _challenges[i].durationDays) {
      _challenges[i].isCompleted = true;
      _addNotif(
        title: '🎊 Challenge COMPLETED: "${_challenges[i].title}"',
        message: 'Incredible! You finished the ${_challenges[i].durationDays}-day challenge!',
        type: 'challenge_done');
    }
    await _saveChallenges(); notifyListeners();
    ApiService.patch('/challenges/$id/progress', {'progress': progress});
  }

  // ── Notifications ─────────────────────────────────────────
  Future<void> fetchNotifs() async {
    final data = await ApiService.get('/notifications');
    if (data != null && data is List) {
      for (final e in data) {
        final n = NotifModel.fromJson(e);
        if (!_notifs.any((x) => x.id == n.id)) _notifs.insert(0, n);
      }
      await _saveNotifs();
    }
    notifyListeners();
  }

  void _addNotif({
    required String title, String? message, String? habitName, String? type,
  }) {
    final n = NotifModel(
      id:        '${DateTime.now().microsecondsSinceEpoch}',
      title:     title, message: message, habitName: habitName,
      type:      type, isRead: false, createdAt: DateTime.now());
    _notifs.insert(0, n);
    if (_notifs.length > 100) _notifs = _notifs.take(100).toList();
    _saveNotifs();
  }

  Future<void> markAllRead() async {
    for (final n in _notifs) { n.isRead = true; }
    await _saveNotifs(); notifyListeners();
  }

  Future<void> markRead(String id) async {
    final i = _notifs.indexWhere((n) => n.id == id);
    if (i >= 0) _notifs[i].isRead = true;
    await _saveNotifs(); notifyListeners();
  }

  Future<void> deleteNotif(String id) async {
    _notifs.removeWhere((n) => n.id == id);
    await _saveNotifs(); notifyListeners();
  }

  // ── Stats ─────────────────────────────────────────────────
  void _recalc() {
    // streak
    int streak = 0;
    DateTime check = DateTime.now();
    for (int i = 0; i < 366; i++) {
      final ds = _fmt(check.subtract(Duration(days: i)));
      final hdForDay = _habits.where((h) => h.isActive).length;
      if (hdForDay == 0) break;
      final doneOnDay = _done.entries.where((e) => e.key.endsWith('_$ds') && e.value).length;
      if (doneOnDay > 0) { streak++; } else if (i > 0) { break; }
    }

    final totalDone = _done.values.where((v) => v).length;
    _stats = UserStats(
      currentStreak:  streak,
      longestStreak:  streak, // simplified
      totalCompleted: totalDone,
      activeHabits:   _habits.where((h) => h.isActive).length,
    );

    // weekly stats
    final now = DateTime.now();
    _weekStats = List.generate(7, (i) {
      final d   = now.subtract(Duration(days: 6 - i));
      final ds  = _fmt(d);
      final tot = _habits.where((h) => h.isActive).length;
      final done = _done.entries.where((e) => e.key.endsWith('_$ds') && e.value).length;
      return DayStat(date: ds, completed: done, total: tot);
    });
  }

  // ── CSV builder ───────────────────────────────────────────
  String buildCSV() {
    final sb = StringBuffer();
    sb.writeln('=== HEALTHY LIFE TRACKER — DATA EXPORT ===');
    sb.writeln('Generated: ${DateTime.now()}');
    sb.writeln('');
    sb.writeln('=== SUMMARY ===');
    sb.writeln('Current Streak,${_stats?.currentStreak ?? 0} days');
    sb.writeln('Total Completions,${_stats?.totalCompleted ?? 0}');
    sb.writeln('Active Habits,${_stats?.activeHabits ?? 0}');
    sb.writeln('Total Habits,${_habits.length}');
    sb.writeln('Challenges Joined,${_challenges.where((c) => c.isJoined).length}');
    sb.writeln('Challenges Completed,${_challenges.where((c) => c.isCompleted).length}');
    sb.writeln('');

    sb.writeln('=== WEEKLY PROGRESS ===');
    sb.writeln('Date,Completed,Total,Rate %');
    for (final w in _weekStats) {
      sb.writeln('${w.date},${w.completed},${w.total},${(w.rate * 100).toStringAsFixed(0)}');
    }
    sb.writeln('');

    sb.writeln('=== ALL HABITS ===');
    sb.writeln('Name,Category,Type,Frequency,Active,Reminder,Duration(min),Start Date,End Date');
    for (final h in _habits) {
      sb.writeln('"${h.name}","${h.categoryName ?? ''}","${h.habitType}","${h.frequency}",'
          '${h.isActive},"${h.reminderTime ?? ''}",${h.durationMins ?? ''},'
          '"${h.startDate ?? ''}","${h.endDate ?? ''}"');
    }
    sb.writeln('');

    sb.writeln('=== COMPLETION HISTORY ===');
    sb.writeln('Habit Name,Date,Status');
    final sorted = _done.entries.toList()..sort((a, b) => b.key.compareTo(a.key));
    for (final e in sorted) {
      final parts = e.key.split('_');
      if (parts.length < 2) continue;
      final habitId = parts.sublist(0, parts.length - 1).join('_');
      final date    = parts.last;
      final name    = _habits.firstWhere((h) => h.id == habitId,
          orElse: () => HabitModel(id:'', userId:'', name:'Unknown',
              habitType:'regular', frequency:'daily', targetValue:1, isActive:true)).name;
      sb.writeln('"$name","$date","${e.value ? 'Done' : 'Missed'}"');
    }
    sb.writeln('');

    sb.writeln('=== CHALLENGES ===');
    sb.writeln('Challenge,Duration,Joined,Progress,Completed');
    for (final c in _challenges) {
      sb.writeln('"${c.title}",${c.durationDays} days,${c.isJoined},'
          '${c.progress}/${c.durationDays},${c.isCompleted}');
    }
    return sb.toString();
  }

  // ── Persistence helpers ───────────────────────────────────
  String _fmt(DateTime d) => d.toIso8601String().split('T')[0];

  void _applyDoneToday() {
    final today = _fmt(DateTime.now());
    for (final h in _habits) {
      h.isCompletedToday = _done['${h.id}_$today'] == true;
    }
  }

  Future<void> _saveHabits() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('habits_v2', jsonEncode(_habits.map((h) => h.toJson()).toList()));
  }

  Future<void> _loadHabits() async {
    final p   = await SharedPreferences.getInstance();
    final raw = p.getString('habits_v2');
    if (raw != null) {
      _habits = (jsonDecode(raw) as List).map((e) => HabitModel.fromJson(e)).toList();
      _applyDoneToday();
    }
  }

  Future<void> _saveDone() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('done_v2', jsonEncode(_done));
  }

  Future<void> _loadDone() async {
    final p   = await SharedPreferences.getInstance();
    final raw = p.getString('done_v2');
    if (raw != null) {
      _done = (jsonDecode(raw) as Map<String, dynamic>).map((k, v) => MapEntry(k, v as bool));
    }
  }

  Future<void> _saveChallenges() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('challenges_v2',
        jsonEncode(_challenges.map((c) => c.toJson()).toList()));
  }

  Future<void> _loadChallenges() async {
    final p   = await SharedPreferences.getInstance();
    final raw = p.getString('challenges_v2');
    if (raw != null) {
      final saved = (jsonDecode(raw) as List).map((e) => ChallengeModel.fromJson(e)).toList();
      if (_challenges.isEmpty) {
        _challenges = saved;
      } else {
        for (int i = 0; i < _challenges.length; i++) {
          final s = saved.firstWhere((c) => c.id == _challenges[i].id,
              orElse: () => _challenges[i]);
          _challenges[i].isJoined    = s.isJoined;
          _challenges[i].progress    = s.progress;
          _challenges[i].isCompleted = s.isCompleted;
        }
      }
    }
    if (_challenges.isEmpty) _challenges = _defaultChallenges();
  }

  Future<void> _saveNotifs() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('notifs_v2', jsonEncode(_notifs.map((n) => n.toJson()).toList()));
  }

  Future<void> _loadNotifs() async {
    final p   = await SharedPreferences.getInstance();
    final raw = p.getString('notifs_v2');
    if (raw != null) {
      _notifs = (jsonDecode(raw) as List).map((e) => NotifModel.fromJson(e)).toList();
    }
  }

  List<ChallengeModel> _defaultChallenges() => [
    ChallengeModel(id:1, title:'7-Day Water Challenge',
      description:'Drink 8 glasses of water every day for 7 days.',
      durationDays:7, icon:'water_drop', categoryName:'Trending',
      isJoined:false, progress:0, isCompleted:false),
    ChallengeModel(id:2, title:'14-Day Morning Routine',
      description:'Wake up before 6 AM and complete your morning ritual.',
      durationDays:14, icon:'wb_sunny', categoryName:'Must-Have',
      isJoined:false, progress:0, isCompleted:false),
    ChallengeModel(id:3, title:'30-Day Fitness Challenge',
      description:'Exercise at least 30 minutes every single day.',
      durationDays:30, icon:'fitness_center', categoryName:'Fitness',
      isJoined:false, progress:0, isCompleted:false),
    ChallengeModel(id:4, title:'21-Day Mindfulness',
      description:'Meditate or practice mindfulness every day for 21 days.',
      durationDays:21, icon:'self_improvement', categoryName:'Mental Health',
      isJoined:false, progress:0, isCompleted:false),
    ChallengeModel(id:5, title:'7-Day Study Sprint',
      description:'Study 2 hours daily for 7 consecutive days.',
      durationDays:7, icon:'menu_book', categoryName:'Trending',
      isJoined:false, progress:0, isCompleted:false),
  ];
}
