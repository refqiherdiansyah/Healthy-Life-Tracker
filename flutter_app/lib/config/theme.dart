import 'package:flutter/material.dart';

class AppColors {
  static const Color darkRed     = Color(0xFF5C0000);
  static const Color primaryRed  = Color(0xFF8B0000);
  static const Color mediumRed   = Color(0xFFC62828);
  static const Color brightRed   = Color(0xFFE53935);
  static const Color orangeRed   = Color(0xFFEF5350);
  static const Color orange      = Color(0xFFFF7043);
  static const Color lightOrange = Color(0xFFFF8A65);

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [Color(0xFF8B0000), Color(0xFF3B0000)],
  );
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [Color(0xFFEF5350), Color(0xFFFF8A65)],
  );
  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.centerLeft, end: Alignment.centerRight,
    colors: [Color(0xFFE53935), Color(0xFFFF7043)],
  );
}

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.mediumRed),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primaryRed, foregroundColor: Colors.white, elevation: 0),
    cardTheme: const CardThemeData(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16)))),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.orange, foregroundColor: Colors.white),
  );

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.mediumRed, brightness: Brightness.dark),
    scaffoldBackgroundColor: const Color(0xFF121212),
    cardTheme: const CardThemeData(
        color: Color(0xFF2A2A2A), elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16)))),
  );
}

// ── Reusable gradient scaffold background ─────────────────────
class GradientBackground extends StatelessWidget {
  final Widget child;
  const GradientBackground({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: child,
      );
}

// ── Gradient button ───────────────────────────────────────────
class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final double? width;
  final Widget? icon;
  const GradientButton(
      {super.key, required this.text, required this.onPressed, this.width, this.icon});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width ?? double.infinity,
        height: 54,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppColors.buttonGradient,
            borderRadius: BorderRadius.circular(27),
            boxShadow: [
              BoxShadow(
                  color: AppColors.brightRed.withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 6))
            ],
          ),
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: const StadiumBorder()),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(text,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              if (icon != null) ...[const SizedBox(width: 8), icon!],
            ]),
          ),
        ),
      );
}
