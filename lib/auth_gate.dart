import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'presence_service.dart';
import 'admin/admin_shell.dart';
import 'package:elan/pages/home_pg.dart';
import 'package:elan/pages/landing_pg.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final db = Supabase.instance.client;
    return StreamBuilder<AuthState>(
      stream: db.auth.onAuthStateChange,
      builder: (context, _) {
        final session = db.auth.currentSession;
        if (session == null) {
          PresenceService.stop();
          return const LandingPg();
        }
        return FutureBuilder<Map<String, dynamic>>(
          future: db.from('profiles').select('role,status').eq('id', session.user.id).single(),
          builder: (context, snap) {
            if (!snap.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
            final role = snap.data!['role'];
            if (role == 'admin') {
              PresenceService.stop();
              return const AdminShell();     // admin -> sirf admin side
            }
            PresenceService.start();
            return const HomePage();           // user -> sirf user side
          },
        );
      },
    );
  }
}