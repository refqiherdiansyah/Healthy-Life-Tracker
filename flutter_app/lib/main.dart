import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/habit_provider.dart';
import 'screens/welcome_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/activity/today_activity_screen.dart';
import 'screens/stats/stats_screen.dart';
import 'screens/challenges/challenges_screen.dart';
import 'screens/habits/all_habits_screen.dart';
import 'screens/notifications/notifications_screen.dart';
import 'screens/profile/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HealthyLifeTrackerApp());
}

class HealthyLifeTrackerApp extends StatelessWidget {
  const HealthyLifeTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HabitProvider()),
        // Theme mode stored in SharedPreferences
        ChangeNotifierProvider(create: (_) => ThemeModeNotifier()),
      ],
      child: Consumer2<AuthProvider, ThemeModeNotifier>(
        builder: (ctx, auth, themeNotifier, _) => MaterialApp(
          title: 'Healthy Life Tracker',
          debugShowCheckedModeBanner: false,
          themeMode: themeNotifier.mode,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          routes: {
            '/':             (_) => const AuthGate(),
            '/welcome':      (_) => const WelcomeScreen(),
            '/login':        (_) => const LoginScreen(),
            '/signup':       (_) => const SignupScreen(),
            '/home':         (_) => const HomeScreen(),
            '/activity':     (_) => const TodayActivityScreen(),
            '/stats':        (_) => const StatsScreen(),
            '/challenges':   (_) => const ChallengesScreen(),
            '/habits':       (_) => const AllHabitsScreen(),
            '/notifications':(_) => const NotificationsScreen(),
            '/profile':      (_) => const ProfileScreen(),
          },
          initialRoute: '/',
        ),
      ),
    );
  }
}

/// Decides whether to show WelcomeScreen or HomeScreen based on auth state.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    _autoLogin();
  }

  Future<void> _autoLogin() async {
    final auth = context.read<AuthProvider>();
    await auth.tryAutoLogin();
    if (mounted) setState(() => _checked = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_checked) {
      return const Scaffold(
        body: GradientBackground(
          child: Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ),
      );
    }
    final auth = context.watch<AuthProvider>();
    return auth.isLoggedIn ? const HomeScreen() : const WelcomeScreen();
  }
}

/// Notifier for light/dark theme toggle, persisted in SharedPreferences.
class ThemeModeNotifier extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.dark;
  ThemeMode get mode => _mode;

  ThemeModeNotifier() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('dark_mode') ?? true;
    _mode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  Future<void> toggle() async {
    _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', _mode == ThemeMode.dark);
    notifyListeners();
  }
}
