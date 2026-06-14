import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../models/app_models.dart';

class HabitProvider extends ChangeNotifier {
  List<HabitModel>       _habits        = [];
  List<CategoryModel>    _categories    = [];
  List<ChallengeModel>   _challenges    = [];
  List<NotificationModel> _notifications = [];
  List<WeeklyStat>       _weeklyStats   = [];
  UserStats?             _userStats;
  bool                   _loading       = false;
  String?                _error;

  List<HabitModel>        get habits        => _habits;
  List<CategoryModel>     get categories    => _categories;
  List<ChallengeModel>    get challenges    => _challenges;
  List<NotificationModel> get notifications => _notifications;
  List<WeeklyStat>        get weeklyStats   => _weeklyStats;
  UserStats?              get userStats     => _userStats;
  bool                    get loading       => _loading;
  String?                 get error         => _error;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // ── Habits ────────────────────────────────────────────────
  Future<void> fetchHabits() async {
    _loading = true; notifyListeners();
    try {
      final data = await ApiService.get('/habits') as List;
      _habits = data.map((e) => HabitModel.fromJson(e)).toList();
      _error  = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<bool> createHabit(Map<String, dynamic> body) async {
    try {
      final data = await ApiService.post('/habits', body);
      _habits.insert(0, HabitModel.fromJson(data));
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString(); notifyListeners(); return false;
    }
  }

  Future<bool> completeHabit(String habitId) async {
    try {
      await ApiService.post('/habits/$habitId/complete', {});
      final idx = _habits.indexWhere((h) => h.id == habitId);
      if (idx != -1) {
        _habits[idx].isCompletedToday = true;
        notifyListeners();
      }
      await fetchStats(); // refresh streak
      return true;
    } catch (e) {
      _error = e.toString(); notifyListeners(); return false;
    }
  }

  Future<bool> deleteHabit(String id) async {
    try {
      await ApiService.delete('/habits/$id');
      _habits.removeWhere((h) => h.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString(); notifyListeners(); return false;
    }
  }

  // ── Categories ────────────────────────────────────────────
  Future<void> fetchCategories() async {
    try {
      final data = await ApiService.get('/categories') as List;
      _categories = data.map((e) => CategoryModel.fromJson(e)).toList();
      notifyListeners();
    } catch (_) {}
  }

  // ── Stats ─────────────────────────────────────────────────
  Future<void> fetchStats() async {
    try {
      final s = await ApiService.get('/stats/summary');
      _userStats = UserStats.fromJson(s);
      final w = await ApiService.get('/stats/weekly') as List;
      _weeklyStats = w.map((e) => WeeklyStat.fromJson(e)).toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  // ── Challenges ────────────────────────────────────────────
  Future<void> fetchChallenges() async {
    _loading = true; notifyListeners();
    try {
      final data = await ApiService.get('/challenges') as List;
      _challenges = data.map((e) => ChallengeModel.fromJson(e)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<bool> joinChallenge(int challengeId) async {
    try {
      await ApiService.post('/challenges/$challengeId/join', {});
      await fetchChallenges();
      return true;
    } catch (e) {
      _error = e.toString(); notifyListeners(); return false;
    }
  }

  // ── Notifications ─────────────────────────────────────────
  Future<void> fetchNotifications() async {
    try {
      final data = await ApiService.get('/notifications') as List;
      _notifications = data.map((e) => NotificationModel.fromJson(e)).toList();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> markAllRead() async {
    try {
      await ApiService.patch('/notifications/read-all', {});
      _notifications = _notifications
          .map((n) => NotificationModel(
                id: n.id, title: n.title, message: n.message,
                habitName: n.habitName, isRead: true, createdAt: n.createdAt,
              ))
          .toList();
      notifyListeners();
    } catch (_) {}
  }

  void clearError() { _error = null; notifyListeners(); }
}
