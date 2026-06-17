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
                const Text('WELCOME TO\nHEALTHY LIFE TRACKER',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFFFD54F), fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 1.2, height: 1.4)),
                const SizedBox(height: 12),
                const Text('Your Journey to a better you starts here',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 16)),
                const Spacer(),
                _Illustration(),
                const Spacer(),
                GradientButton(
                  text: 'Get Started',
                  icon: const Icon(Icons.arrow_forward, color: Colors.white),
                  onPressed: () => Navigator.pushNamed(context, '/login')),
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text("Already have an account? ", style: TextStyle(color: Colors.white60)),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/login'),
                    child: const Text('Sign In', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                ]),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(height: 280, child: Stack(alignment: Alignment.center, children: [
      Positioned(left:20, top:30, child: _Bubble(Icons.water_drop, Colors.blue.shade300)),
      Positioned(right:20, top:20, child: _Bubble(Icons.health_and_safety, Colors.pink.shade300)),
      Positioned(left:10, bottom:50, child: _Bubble(Icons.fitness_center, Colors.grey.shade300)),
      Positioned(right:10, bottom:60, child: _Bubble(Icons.psychology, Colors.purple.shade300)),
      Positioned(top:0, child: const Icon(Icons.favorite, color: AppColors.brightRed, size: 36)),
      Container(width:180, height:180,
        decoration: BoxDecoration(shape:BoxShape.circle,
          gradient: RadialGradient(colors: [AppColors.orange.withOpacity(0.25), Colors.transparent])),
        child: const Icon(Icons.person, size:140, color:Colors.white54)),
    ]));
  }
}

class _Bubble extends StatelessWidget {
  final IconData icon; final Color color;
  const _Bubble(this.icon, this.color);
  @override
  Widget build(_) => Container(padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12)),
    child: Icon(icon, size:44, color:color));
}
