class UserModel {
  final String id, fullName, email;
  final String? phone, avatarUrl;
  final bool isAdmin;
  final DateTime createdAt;
  const UserModel(
      {required this.id, required this.fullName, required this.email,
       this.phone, this.avatarUrl, required this.isAdmin, required this.createdAt});
  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: j['id'] ?? '', fullName: j['full_name'] ?? '', email: j['email'] ?? '',
        phone: j['phone'], avatarUrl: j['avatar_url'], isAdmin: j['is_admin'] ?? false,
        createdAt: j['created_at'] != null ? DateTime.parse(j['created_at']) : DateTime.now());
}

class HabitModel {
  final String id, userId, name, habitType, frequency;
  final String? categoryId, description, reminderTime, unit,
      categoryName, categoryIcon, categoryColor, startDate, endDate, scheduledDate;
  final int targetValue;
  final int? durationMins;
  bool isActive;
  bool isCompletedToday;

  HabitModel({
    required this.id, required this.userId, required this.name,
    required this.habitType, required this.frequency,
    this.categoryId, this.description, this.reminderTime, this.unit,
    required this.targetValue, this.durationMins, required this.isActive,
    this.categoryName, this.categoryIcon, this.categoryColor,
    this.startDate, this.endDate, this.scheduledDate,
    this.isCompletedToday = false,
  });

  factory HabitModel.fromJson(Map<String, dynamic> j) => HabitModel(
        id: j['id'] ?? '', userId: j['user_id'] ?? '', name: j['name'] ?? '',
        habitType: j['habit_type'] ?? 'regular', frequency: j['frequency'] ?? 'daily',
        categoryId: j['category_id']?.toString(), description: j['description'],
        reminderTime: j['reminder_time'], unit: j['unit'],
        targetValue: j['target_value'] ?? 1, durationMins: j['duration_mins'],
        isActive: j['is_active'] ?? true,
        categoryName: j['category_name'], categoryIcon: j['category_icon'],
        categoryColor: j['category_color'], startDate: j['start_date'],
        endDate: j['end_date'], scheduledDate: j['scheduled_date']);

  Map<String, dynamic> toJson() => {
        'id': id, 'user_id': userId, 'name': name, 'habit_type': habitType,
        'frequency': frequency, 'category_id': categoryId, 'description': description,
        'reminder_time': reminderTime, 'unit': unit, 'target_value': targetValue,
        'duration_mins': durationMins, 'is_active': isActive,
        'category_name': categoryName, 'category_icon': categoryIcon,
        'category_color': categoryColor, 'start_date': startDate,
        'end_date': endDate, 'scheduled_date': scheduledDate};

  String get displayFrequency =>
      habitType == 'one_time' ? (scheduledDate ?? 'Once') : frequency;
}

class CategoryModel {
  final int id;
  final String name;
  final String? icon, color;
  const CategoryModel({required this.id, required this.name, this.icon, this.color});
  factory CategoryModel.fromJson(Map<String, dynamic> j) =>
      CategoryModel(id: j['id'], name: j['name'], icon: j['icon'], color: j['color']);
}

class ChallengeModel {
  final int id, durationDays;
  final String title;
  final String? description, icon, categoryName;
  bool isJoined, isCompleted;
  int progress;

  ChallengeModel({
    required this.id, required this.title, required this.durationDays,
    this.description, this.icon, this.categoryName,
    required this.isJoined, required this.progress, required this.isCompleted});

  factory ChallengeModel.fromJson(Map<String, dynamic> j) => ChallengeModel(
        id: j['id'], title: j['title'], durationDays: j['duration_days'] ?? 7,
        description: j['description'], icon: j['icon'], categoryName: j['category_name'],
        isJoined: j['user_challenge_id'] != null || j['is_joined'] == true,
        progress: j['progress'] ?? 0, isCompleted: j['is_completed'] ?? false);

  Map<String, dynamic> toJson() => {
        'id': id, 'title': title, 'duration_days': durationDays,
        'description': description, 'icon': icon, 'category_name': categoryName,
        'is_joined': isJoined, 'progress': progress, 'is_completed': isCompleted};

  double get rate => durationDays == 0 ? 0 : progress / durationDays;
}

class NotifModel {
  final String id, title;
  final String? message, habitName, type;
  bool isRead;
  final DateTime createdAt;

  NotifModel({
    required this.id, required this.title, this.message, this.habitName,
    this.type, required this.isRead, required this.createdAt});

  factory NotifModel.fromJson(Map<String, dynamic> j) => NotifModel(
        id: j['id'], title: j['title'], message: j['message'],
        habitName: j['habit_name'], type: j['type'],
        isRead: j['is_read'] ?? false,
        createdAt: DateTime.parse(j['created_at']));

  Map<String, dynamic> toJson() => {
        'id': id, 'title': title, 'message': message,
        'habit_name': habitName, 'type': type, 'is_read': isRead,
        'created_at': createdAt.toIso8601String()};
}

class UserStats {
  final int currentStreak, longestStreak, totalCompleted, activeHabits;
  const UserStats({
    required this.currentStreak, required this.longestStreak,
    required this.totalCompleted, required this.activeHabits});
  factory UserStats.fromJson(Map<String, dynamic> j) => UserStats(
        currentStreak: j['current_streak'] ?? 0,
        longestStreak: j['longest_streak'] ?? 0,
        totalCompleted: j['total_completed'] ?? 0,
        activeHabits: j['active_habits'] ?? 0);
}

class DayStat {
  final String date;
  final int completed, total;
  const DayStat({required this.date, required this.completed, required this.total});
  double get rate => total == 0 ? 0 : completed / total;
  factory DayStat.fromJson(Map<String, dynamic> j) => DayStat(
        date: j['date'],
        completed: int.tryParse(j['completed'].toString()) ?? 0,
        total: int.tryParse(j['total'].toString()) ?? 0);
}

// ── Recommended habits catalog ─────────────────────────────────
class RecommendedHabit {
  final String name, description, categoryName, categoryIcon, frequency;
  final int categoryId, durationMins;
  const RecommendedHabit({
    required this.name, required this.description,
    required this.categoryId, required this.categoryName,
    required this.categoryIcon, required this.frequency,
    required this.durationMins});
}

const kRecommendations = [
  // Trending
  RecommendedHabit(name:'Drink 8 Glasses of Water', description:'Stay hydrated all day',
    categoryId:1, categoryName:'Trending Habits', categoryIcon:'water_drop', frequency:'daily', durationMins:5),
  RecommendedHabit(name:'Read 30 Minutes', description:'Expand knowledge daily',
    categoryId:1, categoryName:'Trending Habits', categoryIcon:'menu_book', frequency:'daily', durationMins:30),
  RecommendedHabit(name:'Walk 10,000 Steps', description:'Stay active throughout the day',
    categoryId:1, categoryName:'Trending Habits', categoryIcon:'fitness_center', frequency:'daily', durationMins:60),
  // Staying at Home
  RecommendedHabit(name:'Cook a Healthy Meal', description:'Prepare nutritious food at home',
    categoryId:2, categoryName:'Staying at Home', categoryIcon:'home', frequency:'daily', durationMins:45),
  RecommendedHabit(name:'Clean Your Room', description:'Keep your space tidy',
    categoryId:2, categoryName:'Staying at Home', categoryIcon:'home', frequency:'daily', durationMins:20),
  RecommendedHabit(name:'Online Learning', description:'Study something new online',
    categoryId:2, categoryName:'Staying at Home', categoryIcon:'menu_book', frequency:'daily', durationMins:60),
  // Preventive Care
  RecommendedHabit(name:'Sleep 8 Hours', description:'Get enough rest every night',
    categoryId:3, categoryName:'Preventive Care', categoryIcon:'health_and_safety', frequency:'daily', durationMins:480),
  RecommendedHabit(name:'Take Vitamins', description:'Daily vitamin supplement',
    categoryId:3, categoryName:'Preventive Care', categoryIcon:'health_and_safety', frequency:'daily', durationMins:2),
  RecommendedHabit(name:'No Screen Before Bed', description:'Avoid screens 1hr before sleep',
    categoryId:3, categoryName:'Preventive Care', categoryIcon:'health_and_safety', frequency:'daily', durationMins:60),
  // Must-Have
  RecommendedHabit(name:'Morning Exercise', description:'Start day with movement',
    categoryId:4, categoryName:'Must-Have Habits', categoryIcon:'star', frequency:'daily', durationMins:30),
  RecommendedHabit(name:'Gratitude Journal', description:'Write 3 things you are grateful for',
    categoryId:4, categoryName:'Must-Have Habits', categoryIcon:'star', frequency:'daily', durationMins:10),
  RecommendedHabit(name:'Plan Tomorrow', description:'Prepare your plan before sleeping',
    categoryId:4, categoryName:'Must-Have Habits', categoryIcon:'star', frequency:'daily', durationMins:10),
  // Fitness
  RecommendedHabit(name:'Push-Ups 20 Reps', description:'Build upper body strength',
    categoryId:5, categoryName:'Fitness', categoryIcon:'fitness_center', frequency:'daily', durationMins:10),
  RecommendedHabit(name:'Morning Run', description:'Run at least 3km every morning',
    categoryId:5, categoryName:'Fitness', categoryIcon:'fitness_center', frequency:'daily', durationMins:30),
  RecommendedHabit(name:'Yoga Session', description:'Stretch and strengthen your body',
    categoryId:5, categoryName:'Fitness', categoryIcon:'fitness_center', frequency:'daily', durationMins:30),
  // Mental Health
  RecommendedHabit(name:'Meditation', description:'10 minutes of mindfulness',
    categoryId:6, categoryName:'Mental Health', categoryIcon:'psychology', frequency:'daily', durationMins:10),
  RecommendedHabit(name:'Digital Detox Hour', description:'1 hour no social media',
    categoryId:6, categoryName:'Mental Health', categoryIcon:'psychology', frequency:'daily', durationMins:60),
  RecommendedHabit(name:'Deep Breathing', description:'5 min breathing exercise',
    categoryId:6, categoryName:'Mental Health', categoryIcon:'psychology', frequency:'daily', durationMins:5),
];
