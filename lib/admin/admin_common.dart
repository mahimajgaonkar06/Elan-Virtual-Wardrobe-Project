import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

SupabaseClient get db => Supabase.instance.client;

class AC {
  static const sidebar = Color(0xFF2B0A10);
  static const bg = Color(0xFFC9B5A8);
  static const dark = Color(0xFF5A3F42);
  static const card = Color(0xFFE3D6CE);
  static const pill = Color(0xFFB59A93);
  static const serif = 'Georgia';
}

const _months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];

DateTime? parseTime(dynamic v) =>
    v == null ? null : DateTime.tryParse(v.toString())?.toLocal();

String fmtDate(DateTime? d) => d == null
    ? '-'
    : '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year}';

String ago(DateTime? t) {
  if (t == null) return 'never';
  final d = DateTime.now().difference(t);
  if (d.inSeconds < 60) return 'just now';
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  if (d.inHours < 24) return '${d.inHours} hr ago';
  return '${d.inDays} day${d.inDays == 1 ? '' : 's'} ago';
}

/// 90 sec ke andar last_seen aaya toh user "online" hai
bool isOnline(Map<String, dynamic> p) {
  if (p['status'] == 'deleted') return false;
  final t = parseTime(p['last_seen']);
  return t != null && DateTime.now().difference(t).inSeconds < 90;
}

String commaNum(int n) => n.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');

/// Har admin page ka title + subtitle wala wrapper
class AdminPage extends StatelessWidget {
  final String title, subtitle;
  final Widget child;
  const AdminPage({super.key, required this.title, required this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(28, 22, 28, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title.toUpperCase(),
              style: const TextStyle(fontFamily: AC.serif, fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
          Text(subtitle, style: const TextStyle(fontFamily: AC.serif, fontStyle: FontStyle.italic, fontSize: 13)),
          const SizedBox(height: 18),
          Expanded(child: child),
        ]),
      );
}

class StatusChip extends StatelessWidget {
  final String text;
  final Color color;
  const StatusChip(this.text, this.color, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: color.withOpacity(.25), borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color.withOpacity(1))),
      );
}

class FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const FilterPill(this.label, this.selected, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
            decoration: BoxDecoration(
                color: selected ? AC.sidebar : AC.dark, borderRadius: BorderRadius.circular(20)),
            child: Text(label, style: const TextStyle(color: Colors.white, fontFamily: AC.serif, fontSize: 13)),
          ),
        ),
      );
}