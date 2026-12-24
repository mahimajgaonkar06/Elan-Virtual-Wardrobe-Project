import 'package:flutter/material.dart';
import 'admin_common.dart';
import 'admin_dashboard.dart';
import 'admin_users.dart';
import 'admin_feedbacks.dart';
import 'admin_support.dart';
import 'package:elan/pages/settings_pg.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int idx = 0;
  final items = const [
    [Icons.dashboard_outlined, 'Dashboard'],
    [Icons.people_alt_outlined, 'Manage Users'],
    [Icons.rate_review_outlined, 'Feedbacks'],
    [Icons.support_agent_outlined, 'Support'],
    [Icons.settings_outlined, 'Settings'],
  ];

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const AdminDashboard(),
      const AdminUsers(),
      const AdminFeedbacks(),
      const AdminSupport(),
      const SettingsPg(), // <- tumhara existing settings page (same for admin)
    ];
    return Scaffold(
      backgroundColor: AC.bg,
      body: Row(children: [
        Container(
          width: 200,
          color: AC.sidebar,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
          child: Column(children: [
            const Text('Élan',
                style: TextStyle(color: Colors.white, fontSize: 30, fontStyle: FontStyle.italic, fontFamily: AC.serif)),
            const Divider(color: Colors.white24, height: 28),
            for (int i = 0; i < items.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: InkWell(
                  onTap: () => setState(() => idx = i),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                    decoration: BoxDecoration(
                        color: idx == i ? AC.bg : AC.pill, borderRadius: BorderRadius.circular(6)),
                    child: Row(children: [
                      Icon(items[i][0] as IconData, size: 16, color: AC.sidebar),
                      const SizedBox(width: 8),
                      Text(items[i][1] as String,
                          style: const TextStyle(fontSize: 12, color: AC.sidebar, fontFamily: AC.serif)),
                    ]),
                  ),
                ),
              ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AC.pill, foregroundColor: AC.sidebar),
                onPressed: () => db.auth.signOut(), // AuthGate khud login pe bhej dega
                child: const Text('Log-Out'),
              ),
            ),
          ]),
        ),
        Expanded(child: pages[idx]),
      ]),
    );
  }
}