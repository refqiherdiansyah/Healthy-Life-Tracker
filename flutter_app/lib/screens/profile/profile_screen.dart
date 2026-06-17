import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../main.dart';
import '../../providers/auth_provider.dart';
import '../../providers/habit_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _S();
}

class _S extends State<ProfileScreen> {
  bool _exporting = false;
  String? _lastPath;

  Future<void> _exportCSV() async {
    setState(() => _exporting = true);
    try {
      final prov = context.read<HabitProvider>();
      final csv  = prov.buildCSV();
      final dir  = await getApplicationDocumentsDirectory();
      final ts   = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
      final file = File('${dir.path}/healthy_life_export_$ts.csv');
      await file.writeAsString(csv);
      _lastPath = file.path;

      if (!mounted) return;
      showDialog(context: context, builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1a0000),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [Icon(Icons.check_circle, color: Colors.greenAccent), SizedBox(width: 10), Text('Export Successful', style: TextStyle(color: Colors.white, fontSize: 16))]),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Your CSV file has been saved to:', style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 8),
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(10)),
              child: Text(file.path, style: const TextStyle(color: AppColors.lightOrange, fontSize: 11, fontFamily: 'monospace'))),
          const SizedBox(height: 12),
          const Text('Includes: summary, weekly progress, all habits, full completion history, and challenges.', style: TextStyle(color: Colors.white54, fontSize: 11)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close', style: TextStyle(color: Colors.white54))),
          ElevatedButton(onPressed: () { Navigator.pop(context); _showCsvPreview(csv); },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.brightRed, foregroundColor: Colors.white, shape: const StadiumBorder()),
              child: const Text('View Content')),
        ],
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export failed: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  void _showCsvPreview(String csv) {
    showDialog(context: context, builder: (_) => Dialog(
      backgroundColor: const Color(0xFF1a0000),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 500),
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            const Expanded(child: Text('CSV Preview', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))),
            IconButton(icon: const Icon(Icons.close, color: Colors.white54), onPressed: () => Navigator.pop(context)),
          ]),
          const Divider(color: Colors.white12),
          Expanded(child: SingleChildScrollView(child: Text(csv, style: const TextStyle(color: Colors.white70, fontSize: 10, fontFamily: 'monospace')))),
        ]),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final auth   = context.watch<AuthProvider>();
    final prov   = context.watch<HabitProvider>();
    final themeN = context.watch<ThemeNotifier>();
    final user   = auth.user;
    final stats  = prov.stats;
    final isDark = themeN.mode == ThemeMode.dark;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(children: [
              Padding(padding: const EdgeInsets.fromLTRB(8, 12, 16, 0), child: Row(children: [
                IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
                const Text('Profile', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
              ])),
              const SizedBox(height: 16),
              Container(width: 92, height: 92, decoration: BoxDecoration(gradient: AppColors.cardGradient, shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: AppColors.brightRed.withOpacity(0.5), blurRadius: 20)]),
                  child: Center(child: Text(user?.fullName.isNotEmpty == true ? user!.fullName[0].toUpperCase() : 'U',
                      style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.bold)))),
              const SizedBox(height: 10),
              Text(user?.fullName ?? 'User', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 21)),
              Text(user?.email ?? '', style: const TextStyle(color: Colors.white60, fontSize: 13)),
              const SizedBox(height: 18),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: Container(padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(20)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                    _PStat('${stats?.currentStreak ?? 0}🔥', 'Streak'), _Div(),
                    _PStat('${stats?.totalCompleted ?? 0}', 'Done'), _Div(),
                    _PStat('${stats?.longestStreak ?? 0}d', 'Best'), _Div(),
                    _PStat('${prov.habits.where((h) => h.isActive).length}', 'Habits'),
                  ]))),
              const SizedBox(height: 8),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: Container(
                  width: double.infinity, padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(gradient: AppColors.cardGradient, borderRadius: BorderRadius.circular(16)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('📊 Activity Summary', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 12),
                    _Row('Active habits', '${prov.habits.where((h) => h.isActive).length}'),
                    _Row('Paused habits', '${prov.habits.where((h) => !h.isActive).length}'),
                    _Row('Regular habits', '${prov.habits.where((h) => h.habitType == 'regular').length}'),
                    _Row('One-time tasks', '${prov.habits.where((h) => h.habitType == 'one_time').length}'),
                    _Row('Active challenges', '${prov.challenges.where((c) => c.isJoined && !c.isCompleted).length}'),
                    _Row('Completed challenges', '${prov.challenges.where((c) => c.isCompleted).length}'),
                    _Row('Total notifications', '${prov.notifs.length}'),
                  ]))),
              _Section('⚙️ Settings'),
              _Tile(icon: isDark ? Icons.light_mode : Icons.dark_mode, label: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                  trailing: Switch(value: isDark, onChanged: (_) => themeN.toggle(), activeColor: AppColors.lightOrange)),
              _Section('📁 Data'),
              _Tile(icon: Icons.download, label: _exporting ? 'Exporting...' : 'Export My Data (CSV)', color: Colors.greenAccent,
                  onTap: _exporting ? null : _exportCSV,
                  trailing: _exporting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.greenAccent))
                      : const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 14)),
              _Tile(icon: Icons.bar_chart, label: 'View Stats', onTap: () => Navigator.pushNamed(context, '/stats')),
              _Tile(icon: Icons.emoji_events, label: 'My Challenges', onTap: () => Navigator.pushNamed(context, '/challenges')),
              _Section('🔔 Notifications'),
              _Tile(icon: Icons.notifications, label: 'All Notifications',
                  trailing: prov.unread > 0 ? Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: AppColors.brightRed, borderRadius: BorderRadius.circular(20)),
                      child: Text('${prov.unread}', style: const TextStyle(color: Colors.white, fontSize: 11)))
                      : const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 14),
                  onTap: () => Navigator.pushNamed(context, '/notifications')),
              _Section('🚪 Account'),
              _Tile(icon: Icons.logout, label: 'Logout', danger: true, onTap: () => _logout(context)),
              const SizedBox(height: 32),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Container(padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12)),
                  child: const Text('📋 CSV export includes: Summary, Weekly Progress, All Habits, Completion History, Challenges',
                      style: TextStyle(color: Colors.white38, fontSize: 11), textAlign: TextAlign.center))),
              const SizedBox(height: 24),
            ]),
          ),
        ),
      ),
    );
  }

  void _logout(BuildContext context) {
    showDialog(context: context, builder: (_) => AlertDialog(backgroundColor: const Color(0xFF2A0000),
      title: const Text('Logout?', style: TextStyle(color: Colors.white)),
      content: const Text('Are you sure?', style: TextStyle(color: Colors.white70)),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(onPressed: () async { Navigator.pop(context); await context.read<AuthProvider>().logout();
            if (context.mounted) Navigator.pushReplacementNamed(context, '/welcome'); }, child: const Text('Logout', style: TextStyle(color: Colors.redAccent)))]));
  }
}

class _PStat extends StatelessWidget {
  final String value, label;
  const _PStat(this.value, this.label);
  @override
  Widget build(_) => Column(children: [
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
      ]);
}
class _Div extends StatelessWidget { @override Widget build(_) => Container(width: 1, height: 36, color: Colors.white24); }
class _Row extends StatelessWidget {
  final String label, value;
  const _Row(this.label, this.value);
  @override
  Widget build(_) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)), const Spacer(),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
      ]));
}
class _Section extends StatelessWidget {
  final String title;
  const _Section(this.title);
  @override
  Widget build(_) => Padding(padding: const EdgeInsets.fromLTRB(24, 18, 24, 6),
      child: Align(alignment: Alignment.centerLeft, child: Text(title, style: const TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.w600))));
}
class _Tile extends StatelessWidget {
  final IconData icon; final String label; final Widget? trailing; final VoidCallback? onTap; final bool danger; final Color? color;
  const _Tile({required this.icon, required this.label, this.trailing, this.onTap, this.danger = false, this.color});
  @override
  Widget build(_) => Container(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(14)),
      child: ListTile(leading: Icon(icon, color: color ?? (danger ? Colors.redAccent : Colors.white70)),
          title: Text(label, style: TextStyle(color: danger ? Colors.redAccent : Colors.white, fontSize: 14)),
          trailing: trailing ?? (onTap != null ? const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 14) : null),
          onTap: onTap, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))));
}
