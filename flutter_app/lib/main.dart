import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HabitProvider()),
        ChangeNotifierProvider(create: (_) => ThemeNotifier()),
      ],
      child: Consumer2<AuthProvider, ThemeNotifier>(
        builder: (_, auth, theme, __) => MaterialApp(
          title: 'Healthy Life Tracker',
          debugShowCheckedModeBanner: false,
          themeMode: theme.mode,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          initialRoute: '/',
          routes: {
            '/':              (_) => const Splash(),
            '/welcome':       (_) => const WelcomeScreen(),
            '/login':         (_) => const LoginScreen(),
            '/signup':        (_) => const SignupScreen(),
            '/home':          (_) => const HomeScreen(),
            '/activity':      (_) => const TodayActivityScreen(),
            '/stats':         (_) => const StatsScreen(),
            '/challenges':    (_) => const ChallengesScreen(),
            '/habits':        (_) => const AllHabitsScreen(),
            '/notifications': (_) => const NotificationsScreen(),
            '/profile':       (_) => const ProfileScreen(),
          },
        ),
      ),
    );
  }
}

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final habits = context.read<HabitProvider>();
    final auth   = context.read<AuthProvider>();
    await habits.init();
    await habits.fetchChallenges();
    await auth.tryAutoLogin();
    if (auth.loggedIn) {
      habits.fetchHabits();
      habits.fetchNotifs();
    }
    if (mounted) {
      Navigator.pushReplacementNamed(context, auth.loggedIn ? '/home' : '/welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: GradientBackground(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('💪', style: TextStyle(fontSize: 64)),
              SizedBox(height: 16),
              Text('Healthy Life Tracker',
                  style: TextStyle(
                      color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Your journey to a better you',
                  style: TextStyle(color: Colors.white60, fontSize: 14)),
              SizedBox(height: 40),
              CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

class ThemeNotifier extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.dark;
  ThemeMode get mode => _mode;

  ThemeNotifier() { _load(); }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    _mode = (p.getBool('dark_mode') ?? true) ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  Future<void> toggle() async {
    _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    (await SharedPreferences.getInstance())
        .setBool('dark_mode', _mode == ThemeMode.dark);
    notifyListeners();
  }
}
