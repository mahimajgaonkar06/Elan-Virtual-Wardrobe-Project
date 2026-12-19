import 'package:flutter/material.dart';
import 'admin_common.dart';

class AdminFeedbacks extends StatefulWidget {
  const AdminFeedbacks({super.key});
  @override
  State<AdminFeedbacks> createState() => _AdminFeedbacksState();
}

class _AdminFeedbacksState extends State<AdminFeedbacks> {
  String filter = 'all';
  late final Stream<List<Map<String, dynamic>>> _stream =
      db.from('feedbacks').stream(primaryKey: ['id']).order('created_at', ascending: false);

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'Feedbacks and Reviews',
      subtitle: 'view user feedbacks and reviews',
      child: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) return Text('Error: ${snap.error}');
          if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: AC.sidebar));
          final all = snap.data!;
          final reviews = all.where((r) => r['type'] == 'review').length;
          final complaints = all.length - reviews;
          final shown = filter == 'all' ? all : all.where((r) => r['type'] == filter).toList();
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              FilterPill('All (${all.length})', filter == 'all', () => setState(() => filter = 'all')),
              FilterPill('reviews ($reviews)', filter == 'review', () => setState(() => filter = 'review')),
              FilterPill('Complaints ($complaints)', filter == 'complaint', () => setState(() => filter = 'complaint')),
            ]),
            const SizedBox(height: 14),
            Expanded(
              child: Container(
                decoration: BoxDecoration(color: AC.card, borderRadius: BorderRadius.circular(12)),
                child: shown.isEmpty
                    ? const Center(child: Text('Abhi kuch nahi aaya 🙂'))
                    : ListView.separated(
                        padding: const EdgeInsets.all(10),
                        itemCount: shown.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (_, i) {
                          final f = shown[i];
                          final rating = (f['rating'] ?? 0) as int;
                          return ListTile(
                            leading: const CircleAvatar(backgroundColor: AC.pill, child: Icon(Icons.person, color: Colors.black)),
                            title: Text(f['user_name'] ?? 'User', style: const TextStyle(fontSize: 13)),
                            subtitle: Row(children: [
                              for (int s = 1; s <= 5; s++)
                                Icon(s <= rating ? Icons.star : Icons.star_border, size: 13),
                            ]),
                            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                              Text(fmtDate(parseTime(f['created_at'])), style: const TextStyle(fontSize: 12)),
                              const SizedBox(width: 14),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: AC.dark, foregroundColor: Colors.white),
                                onPressed: () => showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    backgroundColor: AC.card,
                                    title: Text(f['user_name'] ?? 'User'),
                                    content: Text(f['message'] ?? ''),
                                    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
                                  ),
                                ),
                                child: const Text('review'),
                              ),
                            ]),
                          
                          );
                        },
                      ),
              ),
            ),
          ]);
        },
      ),
    );
  }
}