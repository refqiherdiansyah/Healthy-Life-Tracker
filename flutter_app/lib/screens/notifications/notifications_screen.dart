import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/app_models.dart';
import '../../providers/habit_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _S();
}

class _S extends State<NotificationsScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<HabitProvider>();
    final all  = prov.notifs;
    final shown = _filter == 'unread' ? all.where((n) => !n.isRead).toList() : all;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(padding: const EdgeInsets.fromLTRB(8, 12, 16, 0), child: Row(children: [
              IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
              const Expanded(child: Text('Notifications', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20))),
              if (prov.unread > 0)
                TextButton.icon(onPressed: () => prov.markAllRead(), icon: const Icon(Icons.done_all, color: AppColors.lightOrange, size: 16),
                    label: const Text('All read', style: TextStyle(color: AppColors.lightOrange, fontSize: 12))),
            ])),
            Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), child: Row(children: [
              if (prov.unread > 0) ...[
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(gradient: AppColors.cardGradient, borderRadius: BorderRadius.circular(20)),
                    child: Text('${prov.unread} unread', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
                const SizedBox(width: 8),
              ],
              const Spacer(),
              _Chip(label: 'All (${all.length})', sel: _filter == 'all', onTap: () => setState(() => _filter = 'all')),
              const SizedBox(width: 6),
              _Chip(label: 'Unread', sel: _filter == 'unread', onTap: () => setState(() => _filter = 'unread')),
            ])),
            Expanded(
              child: shown.isEmpty
                  ? _empty()
                  : ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 12), itemCount: shown.length,
                      itemBuilder: (_, i) => Dismissible(key: Key(shown[i].id), direction: DismissDirection.endToStart,
                          background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(color: Colors.red.shade900, borderRadius: BorderRadius.circular(16)),
                              child: const Icon(Icons.delete, color: Colors.white)),
                          onDismissed: (_) => prov.deleteNotif(shown[i].id),
                          child: _Tile(n: shown[i], onTap: () => prov.markRead(shown[i].id)))),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _empty() => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.notifications_off_outlined, color: Colors.white24, size: 72), const SizedBox(height: 16),
        Text(_filter == 'unread' ? 'No unread notifications' : 'No notifications yet', style: const TextStyle(color: Colors.white54, fontSize: 16)),
        const SizedBox(height: 8), const Text('Add or complete habits to see activity here', style: TextStyle(color: Colors.white38, fontSize: 13)),
      ]));
}

class _Chip extends StatelessWidget {
  final String label; final bool sel; final VoidCallback onTap;
  const _Chip({required this.label, required this.sel, required this.onTap});
  @override
  Widget build(_) => GestureDetector(onTap: onTap, child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: sel ? AppColors.brightRed : Colors.black26, borderRadius: BorderRadius.circular(20), border: Border.all(color: sel ? AppColors.brightRed : Colors.white24)),
      child: Text(label, style: TextStyle(color: sel ? Colors.white : Colors.white60, fontSize: 12, fontWeight: sel ? FontWeight.bold : FontWeight.normal))));
}

class _Tile extends StatelessWidget {
  final NotifModel n;
  final VoidCallback onTap;
  const _Tile({required this.n, required this.onTap});

  String _emoji() {
    switch (n.type) {
      case 'completion': return '🎉'; case 'reminder': return '⏰'; case 'challenge': return '🏆';
      case 'challenge_done': return '🎊'; case 'habit_added': return '✅'; case 'habit_toggle': return '🔄';
      case 'habit_deleted': return '🗑'; default: return '🔔';
    }
  }

  String _ago(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: AnimatedContainer(duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: n.isRead ? Colors.black26 : AppColors.primaryRed.withOpacity(0.3), borderRadius: BorderRadius.circular(16),
          border: Border.all(color: n.isRead ? Colors.white10 : AppColors.brightRed.withOpacity(0.4))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(color: n.isRead ? Colors.white12 : AppColors.brightRed.withOpacity(0.3), shape: BoxShape.circle),
            child: Center(child: Text(_emoji(), style: const TextStyle(fontSize: 20)))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(n.title, style: TextStyle(color: Colors.white, fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold, fontSize: 13))),
            if (!n.isRead) Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.lightOrange, shape: BoxShape.circle)),
          ]),
          if (n.message != null) ...[const SizedBox(height: 3), Text(n.message!, style: const TextStyle(color: Colors.white60, fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis)],
          if (n.habitName != null) ...[const SizedBox(height: 3), Row(children: [
            const Icon(Icons.bookmark, size: 11, color: AppColors.lightOrange), const SizedBox(width: 3),
            Text(n.habitName!, style: const TextStyle(color: AppColors.lightOrange, fontSize: 11)),
          ])],
          const SizedBox(height: 4), Text(_ago(n.createdAt), style: const TextStyle(color: Colors.white38, fontSize: 11)),
        ])),
      ])));
  }
}
