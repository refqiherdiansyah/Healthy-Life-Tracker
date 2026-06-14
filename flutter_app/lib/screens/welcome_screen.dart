import 'package:flutter/material.dart';
import '../config/theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                const SizedBox(height: 40),

                // ── Title ─────────────────────────────
                const Text(
                  'WELCOME TO\nHEALTHY LIFE TRACKER',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFFFD54F),
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Your Journey to a better you starts here',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 40),

                // ── Illustration ──────────────────────
                const Expanded(
                  child: _WelcomeIllustration(),
                ),
                const SizedBox(height: 40),

                // ── Get Started Button ────────────────
                GradientButton(
                  text: 'Get Started',
                  icon: const Icon(Icons.arrow_forward, color: Colors.white),
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Minimal illustration built from Flutter widgets (no assets needed)
class _WelcomeIllustration extends StatelessWidget {
  const _WelcomeIllustration();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Orbiting health icons
        Positioned(
          left: 30,
          top: 30,
          child: _HealthIcon(icon: Icons.psychology, size: 56, color: Colors.pinkAccent.shade100),
        ),
        Positioned(
          right: 30,
          top: 20,
          child: _HealthIcon(icon: Icons.health_and_safety, color: Colors.amber),
        ),
        Positioned(
          left: 20,
          bottom: 60,
          child: _HealthIcon(icon: Icons.fitness_center, color: Colors.grey.shade300),
        ),
        Positioned(
          right: 20,
          bottom: 50,
          child: _HealthIcon(icon: Icons.assignment, color: Colors.lightBlue.shade200),
        ),

        // Heart
        Positioned(
          top: 0,
          child: Icon(Icons.favorite, color: AppColors.brightRed, size: 40),
        ),

        // Main character circle
        Container(
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [AppColors.orange.withOpacity(0.3), Colors.transparent],
            ),
          ),
          child: const Icon(Icons.person, size: 140, color: Colors.white54),
        ),

        // Sparkle decorations
        ..._sparkles(),
      ],
    );
  }

  List<Widget> _sparkles() {
    return [
      Positioned(
        left: 85, top: 10,
        child: Icon(Icons.auto_awesome, color: Colors.amber, size: 20),
      ),
      Positioned(
        right: 70, bottom: 80,
        child: Icon(Icons.auto_awesome, color: Colors.amber, size: 16),
      ),
      Positioned(
        left: 70, bottom: 70,
        child: Icon(Icons.auto_awesome, color: Colors.orange, size: 14),
      ),
    ];
  }
}

class _HealthIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color color;

  const _HealthIcon({required this.icon, this.size = 48, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: size, color: color),
    );
  }
}
