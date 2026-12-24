import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';

class PresenceService {
  static Timer? _t;
  static final _db = Supabase.instance.client;

  static void start() {
    if (_t != null) return;
    _beat();
    _t = Timer.periodic(const Duration(seconds: 30), (_) => _beat());
  }

  static void stop() {
    _t?.cancel();
    _t = null;
  }

  static Future<void> _beat() async {
    final u = _db.auth.currentUser;
    if (u == null) return;
    try {
      await _db.from('profiles').update({'last_seen': DateTime.now().toUtc().toIso8601String()}).eq('id', u.id);
    } catch (_) {}
  }
}