import 'package:flutter/material.dart';
import 'admin_common.dart';
import 'package:go_router/go_router.dart';

class AdminLoginPg extends StatefulWidget {
  const AdminLoginPg({super.key});
  @override
  State<AdminLoginPg> createState() => _AdminLoginPgState();
}

class _AdminLoginPgState extends State<AdminLoginPg> {
  final email = TextEditingController();
  final pass = TextEditingController();
  bool loading = false;
  String? error;

  Future<void> _login() async {
    setState(() { loading = true; error = null; });
    try {
      final res = await db.auth.signInWithPassword(email: email.text.trim(), password: pass.text);
      final p = await db.from('profiles').select('role').eq('id', res.user!.id).single();
      if (p['role'] != 'admin') {
        await db.auth.signOut(); // user ne admin login try kiya -> bahar
        setState(() => error = 'Ye admin account nahi hai.');
        return;
      }
      if (mounted) context.go('/admin'); // AuthGate AdminShell dikha dega
    } catch (_) {
      setState(() => error = 'Invalid admin credentials.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AC.sidebar,
        body: Center(
          child: Container(
            width: 380,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(color: AC.bg, borderRadius: BorderRadius.circular(16)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('Élan', style: TextStyle(fontSize: 38, fontStyle: FontStyle.italic, fontFamily: AC.serif)),
              const Text('ADMIN LOGIN', style: TextStyle(letterSpacing: 2, fontFamily: AC.serif)),
              const SizedBox(height: 22),
              TextField(controller: email, decoration: const InputDecoration(labelText: 'Admin email', filled: true, fillColor: AC.card, border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: pass, obscureText: true, onSubmitted: (_) => _login(), decoration: const InputDecoration(labelText: 'Password', filled: true, fillColor: AC.card, border: OutlineInputBorder())),
              if (error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(error!, style: const TextStyle(color: Colors.red))),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AC.sidebar, foregroundColor: Colors.white),
                  onPressed: loading ? null : _login,
                  child: loading ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Login'),
                ),
              ),
            ]),
          ),
        ),
      );
}