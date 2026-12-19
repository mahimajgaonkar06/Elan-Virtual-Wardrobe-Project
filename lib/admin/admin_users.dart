import 'dart:async';
import 'package:flutter/material.dart';
import 'admin_common.dart';

class AdminUsers extends StatefulWidget {
  const AdminUsers({super.key});
  @override
  State<AdminUsers> createState() => _AdminUsersState();
}

class _AdminUsersState extends State<AdminUsers> {
  Timer? _tick;
  late final Stream<List<Map<String, dynamic>>> _stream;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 15), (_) => setState(() {}));
    _stream = db.from('profiles').stream(primaryKey: ['id']).eq('role', 'user');
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Widget _status(Map<String, dynamic> r) {
    if (r['status'] == 'deleted') return const StatusChip('Deleted', Colors.red);
    if (isOnline(r)) return const StatusChip('Active now', Colors.green);
    return StatusChip('Inactive · ${ago(parseTime(r['last_seen']))}', Colors.blue);
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'User Management',
      subtitle: 'View and manage users',
      child: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) return Text('Error: ${snap.error}');
          if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: AC.sidebar));
          final rows = [...snap.data!]..sort((a, b) =>
              (parseTime(b['created_at']) ?? DateTime(2000)).compareTo(parseTime(a['created_at']) ?? DateTime(2000)));
          const h = TextStyle(fontSize: 11, fontWeight: FontWeight.bold);
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AC.card, borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              const Row(children: [
                SizedBox(width: 34, child: Text('#', style: h)),
                Expanded(flex: 2, child: Text('Name', style: h)),
                Expanded(flex: 3, child: Text('Email', style: h)),
                Expanded(flex: 2, child: Text('Reg. date', style: h)),
                Expanded(flex: 3, child: Text('Status', style: h)),
              ]),
              const Divider(),
              Expanded(
                child: ListView.separated(
                  itemCount: rows.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final r = rows[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      child: Row(children: [
                        SizedBox(width: 34, child: Text('${i + 1}')),
                        Expanded(flex: 2, child: Text(r['full_name'] ?? '-', style: const TextStyle(fontSize: 13))),
                        Expanded(flex: 3, child: Text(r['email'] ?? '-', style: const TextStyle(fontSize: 13))),
                        Expanded(flex: 2, child: Text(fmtDate(parseTime(r['created_at'])), style: const TextStyle(fontSize: 13))),
                        Expanded(flex: 3, child: Align(alignment: Alignment.centerLeft, child: _status(r))),
                      ]),
                    );
                  },
                ),
              ),
            ]),
          );
        },
      ),
    );
  }
}