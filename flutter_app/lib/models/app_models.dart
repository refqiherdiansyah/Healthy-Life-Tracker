// ──────────────────────────────────────────────────────────────
//  Models
// ──────────────────────────────────────────────────────────────

class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final bool isAdmin;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.avatarUrl,
    required this.isAdmin,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
      id:        j['id']        ?? '',
      fullName:  j['full_name'] ?? '',
      email:     j['email']     ?? '',
      phone:     j['phone'],
      avatarUrl: j['avatar_url'],
      isAdmin:   j['is_admin']  ?? false,
      createdAt: j['created_at'] != null
          ? DateTime.parse(j['created_at'])
          : DateTime.now(),
    );
}

class HabitModel {
  final String id;
  final String userId;
  final String? categoryId;
  final String name;
  final String? description;
  final String habitType; // 'regular' | 'one_time'
  final String frequency;
  final String? reminderTime;
  final int targetValue;
  final String? unit;
  final bool isActive;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  bool isCompletedToday;

  HabitModel({
    required this.id,
    required this.userId,
    this.categoryId,
    required this.name,
    this.description,
    required this.habitType,
    required this.frequency,
    this.reminderTime,
    required this.targetValue,
    this.unit,
    required this.isActive,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    this.isCompletedToday = false,
  });

  factory HabitModel.fromJson(Map<String, dynamic> j) => HabitModel(
        id:            j['id'],
        userId:        j['user_id'],
        categoryId:    j['category_id']?.toString(),
        name:          j['name'],
        description:   j['description'],
        habitType:     j['habit_type'] ?? 'regular',
        frequency:     j['frequency'] ?? 'daily',
        reminderTime:  j['reminder_time'],
        targetValue:   j['target_value'] ?? 1,
        unit:          j['unit'],
        isActive:      j['is_active'] ?? true,
        categoryName:  j['category_name'],
        categoryIcon:  j['category_icon'],
        categoryColor: j['category_color'],
      );
}

class CategoryModel {
  final int id;
  final String name;
  final String? icon;
  final String? color;
  const CategoryModel({required this.id, required this.name, this.icon, this.color});

  factory CategoryModel.fromJson(Map<String, dynamic> j) => CategoryModel(
        id:    j['id'],
        name:  j['name'],
        icon:  j['icon'],
        color: j['color'],
      );
}

class ChallengeModel {
  final int id;
  final String title;
  final String? description;
  final int durationDays;
  final String? icon;
  final String? categoryName;
  final bool isJoined;
  final int progress;
  final bool isCompleted;

  const ChallengeModel({
    required this.id,
    required this.title,
    this.description,
    required this.durationDays,
    this.icon,
    this.categoryName,
    required this.isJoined,
    required this.progress,
    required this.isCompleted,
  });

  factory ChallengeModel.fromJson(Map<String, dynamic> j) => ChallengeModel(
        id:           j['id'],
        title:        j['title'],
        description:  j['description'],
        durationDays: j['duration_days'],
        icon:         j['icon'],
        categoryName: j['category_name'],
        isJoined:     j['user_challenge_id'] != null,
        progress:     j['progress'] ?? 0,
        isCompleted:  j['is_completed'] ?? false,
      );
}

class NotificationModel {
  final String id;
  final String title;
  final String? message;
  final String? habitName;
  final bool isRead;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    this.message,
    this.habitName,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> j) => NotificationModel(
        id:         j['id'],
        title:      j['title'],
        message:    j['message'],
        habitName:  j['habit_name'],
        isRead:     j['is_read'] ?? false,
        createdAt:  DateTime.parse(j['created_at']),
      );
}

class UserStats {
  final int currentStreak;
  final int longestStreak;
  final int totalCompleted;
  final int activeHabits;

  const UserStats({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalCompleted,
    required this.activeHabits,
  });

  factory UserStats.fromJson(Map<String, dynamic> j) => UserStats(
        currentStreak:  j['current_streak'] ?? 0,
        longestStreak:  j['longest_streak'] ?? 0,
        totalCompleted: j['total_completed'] ?? 0,
        activeHabits:   j['active_habits'] ?? 0,
      );
}

class WeeklyStat {
  final String date;
  final int completed;
  final int total;

  const WeeklyStat({required this.date, required this.completed, required this.total});

  factory WeeklyStat.fromJson(Map<String, dynamic> j) => WeeklyStat(
        date:      j['date'],
        completed: int.tryParse(j['completed'].toString()) ?? 0,
        total:     int.tryParse(j['total'].toString()) ?? 0,
      );

  double get rate => total == 0 ? 0 : completed / total;
}
