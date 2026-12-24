import 'package:flutter/material.dart';
import 'admin_common.dart';

class AdminSupport extends StatefulWidget {
  const AdminSupport({super.key});
  @override
  State<AdminSupport> createState() => _AdminSupportState();
}

class _AdminSupportState extends State<AdminSupport> {
  String filter = 'all';
  late final Stream<List<Map<String, dynamic>>> _stream =
      db.from('tickets').stream(primaryKey: ['id']).order('created_at', ascending: false);

  static const flow = ['open', 'in progress', 'resolved'];

  Color _pc(String? p) => p == 'high' ? Colors.red : p == 'medium' ? Colors.orange : Colors.green;
  Color _sc(String? s) => s == 'open' ? Colors.blueGrey : s == 'in progress' ? Colors.indigo : Colors.green;

  Future<void> _next(Map<String, dynamic> t) async {
    final i = flow.indexOf(t['status'] ?? 'open');
    await db.from('tickets').update({'status': flow[(i + 1) % flow.length]}).eq('id', t['id']);
    // stream khud UI update kar dega
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'Support and Complaints',
      subtitle: 'Track and resolve user issues  (status pe tap karke change karo)',
      child: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) return Text('Error: ${snap.error}');
          if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: AC.sidebar));
          final all = snap.data!;
          final shown = filter == 'all' ? all : all.where((t) => t['status'] == filter).toList();
          const h = TextStyle(fontSize: 11, fontWeight: FontWeight.bold);
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              FilterPill('All', filter == 'all', () => setState(() => filter = 'all')),
              FilterPill('Open', filter == 'open', () => setState(() => filter = 'open')),
              FilterPill('In progress', filter == 'in progress', () => setState(() => filter = 'in progress')),
              FilterPill('Resolved', filter == 'resolved', () => setState(() => filter = 'resolved')),
            ]),
            const SizedBox(height: 14),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AC.card, borderRadius: BorderRadius.circular(12)),
                child: Column(children: [
                  const Row(children: [
                    SizedBox(width: 34, child: Text('#', style: h)),
                    Expanded(flex: 3, child: Text('Subject', style: h)),
                    Expanded(flex: 2, child: Text('priority', style: h)),
                    Expanded(flex: 2, child: Text('Date', style: h)),
                    Expanded(flex: 2, child: Text('status', style: h)),
                  ]),
                  const Divider(),
                  Expanded(
                    child: ListView.separated(
                      itemCount: shown.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final t = shown[i];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Row(children: [
                            SizedBox(width: 34, child: Text('${i + 1}')),
                            Expanded(flex: 3, child: Text(t['subject'] ?? '-', style: const TextStyle(fontSize: 13))),
                            Expanded(flex: 2, child: Align(alignment: Alignment.centerLeft, child: StatusChip((t['priority'] ?? '').toString().replaceFirstMapped(RegExp(r'^.'), (m) => m[0]!.toUpperCase()), _pc(t['priority'])))),
                            Expanded(flex: 2, child: Text(fmtDate(parseTime(t['created_at'])), style: const TextStyle(fontSize: 13))),
                            Expanded(flex: 2, child: Align(alignment: Alignment.centerLeft, child: InkWell(onTap: () => _next(t), child: StatusChip(t['status'] ?? 'open', _sc(t['status']))))),
                          ]),
                        );
                      },
                    ),
                  ),
                ]),
              ),
            ),
          ]);
        },
      ),
    );
  }
}