import 'dart:async';
import 'package:flutter/material.dart';
import 'admin_common.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  Timer? _tick;
  late final Stream<List<Map<String, dynamic>>> _stream;

  @override
  void initState() {
    super.initState();
    // DB change pe stream khud update; ye timer "active now" ko time ke saath refresh karta hai
    _tick = Timer.periodic(const Duration(seconds: 15), (_) => setState(() {}));
    _stream = db.from('profiles').stream(primaryKey: ['id']).eq('role', 'user');
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'Dashboard Overview',
      subtitle: 'welcome back admin!',
      child: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) return Text('Error: ${snap.error}');
          if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: AC.sidebar));
          final rows = snap.data!;
          final now = DateTime.now();
          final live = rows.where((r) => r['status'] != 'deleted').toList();
          final total = live.length;
          final active = live.where(isOnline).length;
          final newWeek = live.where((r) {
            final c = parseTime(r['created_at']);
            return c != null && now.difference(c).inDays < 7;
          }).length;
          final deleted = rows.length - total;

          // last 7 days signups
          final days = List.generate(7, (i) => DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - i)));
          final counts = days.map((d) => live.where((r) {
                final c = parseTime(r['created_at']);
                return c != null && c.year == d.year && c.month == d.month && c.day == d.day;
              }).length).toList();
          const wd = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
          final labels = days.map((d) => wd[d.weekday - 1]).toList();

          final recent = [...live]..sort((a, b) =>
              (parseTime(b['created_at']) ?? now).compareTo(parseTime(a['created_at']) ?? now));

          return Column(children: [
            Row(children: [
              _stat(Icons.groups, commaNum(total), 'total users'),
              _stat(Icons.verified, commaNum(active), 'Active users (live)'),
              _stat(Icons.event_available, commaNum(newWeek), 'New this week'),
              _stat(Icons.delete_outline, commaNum(deleted), 'deleted users'),
            ]),
            const SizedBox(height: 22),
            Expanded(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(flex: 3, child: _panel('User Growth (last 7 days)', _Bars(counts, labels))),
                const SizedBox(width: 18),
                Expanded(
                  flex: 2,
                  child: _panel(
                    'Recent Registration',
                    ListView(children: [
                      for (final r in recent.take(5))
                        ListTile(
                          dense: true,
                          leading: const CircleAvatar(radius: 14, backgroundColor: AC.pill, child: Icon(Icons.person, size: 16, color: Colors.black)),
                          title: Text(r['full_name'] ?? r['email'] ?? 'User', style: const TextStyle(fontSize: 12)),
                          subtitle: Text(ago(parseTime(r['created_at'])), style: const TextStyle(fontSize: 10)),
                          trailing: isOnline(r)
                              ? const StatusChip('Active', Colors.green)
                              : const StatusChip('Inactive', Colors.blueGrey),
                        ),
                    ]),
                  ),
                ),
              ]),
            ),
          ]);
        },
      ),
    );
  }

  Widget _stat(IconData icon, String value, String label) => Expanded(
        child: Container(
          margin: const EdgeInsets.only(right: 16),
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(color: AC.dark, borderRadius: BorderRadius.circular(12)),
          child: Column(children: [
            Icon(icon, color: Colors.white, size: 26),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 24, fontFamily: AC.serif)),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ]),
        ),
      );

  Widget _panel(String title, Widget child) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AC.card, borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, fontFamily: AC.serif)),
          const SizedBox(height: 10),
          Expanded(child: child),
        ]),
      );
}

class _Bars extends StatelessWidget {
  final List<int> values;
  final List<String> labels;
  const _Bars(this.values, this.labels);

  @override
  Widget build(BuildContext context) {
    final maxV = values.fold<int>(1, (m, v) => v > m ? v : m);
    return LayoutBuilder(builder: (context, c) {
      final barArea = c.maxHeight - 40;
      return Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        for (int i = 0; i < values.length; i++)
          Column(mainAxisAlignment: MainAxisAlignment.end, children: [
            Text('${values[i]}', style: const TextStyle(fontSize: 10)),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              width: 26,
              height: (barArea * values[i] / maxV).clamp(3.0, barArea),
              decoration: BoxDecoration(color: AC.dark, borderRadius: BorderRadius.circular(3)),
            ),
            const SizedBox(height: 6),
            Text(labels[i], style: const TextStyle(fontSize: 10, fontFamily: AC.serif)),
          ]),
      ]);
    });
  }
}