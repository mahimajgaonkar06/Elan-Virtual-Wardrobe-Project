import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/presence_service.dart';

// Main pages
import 'pages/landing_pg.dart';
import 'pages/login_pg.dart';
import 'pages/signup_pg.dart';
import 'pages/profile_pg.dart';
import 'pages/home_pg.dart';
import 'pages/palette_pg.dart';

// Wardrobe pages
import 'package:elan/pages/add_item_page.dart';
import 'package:elan/pages/wardrobe_page.dart';

// Try-On page
import 'package:elan/pages/tryon_pg.dart';

// Planner pages
import 'package:elan/pages/planner_pg.dart';

// Loading page
import 'package:elan/pages/loading_flow_pg.dart';

//schedule page
import 'package:elan/pages/planner_schedule_pg.dart';

// saved outfits page
import 'package:elan/pages/saved_looks_pg.dart';

// settings page
import 'package:elan/pages/settings_pg.dart';
import 'package:elan/pages/settings_sub_pgs.dart';

// Admin pages
import 'package:elan/admin/admin_shell.dart';
import 'package:elan/admin/admin_login_pg.dart';

// ---------------------------------------------------------------
// AUTH + ROLE NOTIFIER (router ko batata hai ki user/admin kaun hai)
// ---------------------------------------------------------------
class AuthNotifier extends ChangeNotifier {
  final _db = Supabase.instance.client;
  String? role; // null = abhi load ho raha hai ya logged out

  AuthNotifier() {
    _load();
    _db.auth.onAuthStateChange.listen((_) {
      role = null; // user badla toh role dobara load hoga
      _load();
    });
  }

  Future<void> _load() async {
    final u = _db.auth.currentUser;
    if (u == null) {
      role = null;
      PresenceService.stop();
    } else {
      try {
        final p =
            await _db.from('profiles').select('role').eq('id', u.id).single();
        role = p['role'] as String;
      } catch (_) {
        role = 'user';
      }
      role == 'admin' ? PresenceService.stop() : PresenceService.start();
    }
    notifyListeners();
  }
}

final authNotifier = AuthNotifier();

// Temporary page until actual pages are created
class FuturePage extends StatelessWidget {
  final String title;

  const FuturePage({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolors.beige,
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text('$title page coming soon!'),
      ),
    );
  }
}

// All app routes
final router = GoRouter(
  refreshListenable: authNotifier,

  // 🚦 Admin <-> User separation yahin hota hai
  redirect: (context, state) {
    final path = state.matchedLocation;
    final loggedIn = Supabase.instance.client.auth.currentUser != null;
    final role = authNotifier.role;

    final isAdminArea = path.startsWith('/admin') && path != '/admin-login';

    // Logged out: admin area band, baaki public
    if (!loggedIn) {
      return isAdminArea ? '/admin-login' : null;
    }

    // Logged in but role abhi load ho raha hai
    if (role == null) {
      return path == '/loading' ? null : '/loading';
    }

    // ADMIN: sirf /admin aur /settings/* allowed, baaki sab -> /admin
    if (role == 'admin') {
      if (isAdminArea || path.startsWith('/settings')) return null;
      return '/admin';
    }

    // NORMAL USER: admin area / admin-login / loading -> /home
    if (isAdminArea || path == '/admin-login' || path == '/loading') {
      return '/home';
    }

    return null;
  },

  routes: [

    // Landing page
    GoRoute(
      path: '/',
      builder: (context, state) => const LandingPg(),
    ),

    // Login
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),

    // Signup
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupPage(),
    ),

    // Profile
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfilePage(),
    ),

    // Home
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomePage(),
    ),

    // Palette
    GoRoute(
      path: '/palette',
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>;

        return PalettePage(
          gender: data['gender'] as String,
          bodyShape: data['bodyShape'] as String,
          palette: List<Color>.from(data['palette'] as List),
        );
      },
    ),

    // Try-On
    GoRoute(
      path: '/try-on',
      builder: (context, state) => const TryOnEntryPage(),
    ),

    // Planner schedule page
    GoRoute(
      path: '/planner',
      builder: (context, state) => const PlannerSchedulePg(),
    ),

    // Loading flow
    GoRoute(
      path: '/loading-flow',
      builder: (context, state) {
        final schedule =
            state.extra as Map<DateTime, String>? ?? {};

        return LoadingFlowPg(schedule: schedule);
      },
    ),

    // Generated outfits page
    GoRoute(
      path: '/planner-outfits',
      builder: (context, state) {
        final schedule =
            state.extra as Map<DateTime, String>? ?? {};

        return PlannerPg(schedule: schedule);
      },
    ),

    // Saved Looks
    GoRoute(
      path: '/saved-looks',
      builder: (context, state) =>
          const SavedLooksPg(),
    ),

    // Settings
    GoRoute(
      path: '/settings',
      builder: (context, state) =>
          const SettingsPg(),
    ),

    // changing password
    GoRoute(path: '/settings/change-password',
    builder: (context, state) => const ChangePasswordPg()),

    // forgot password
    GoRoute(path: '/settings/forgot-password',
     builder: (context, state) => const ForgotPasswordPg()),

    //forgot pass -login
    GoRoute(path: '/forgot-password',
     builder: (context, state) => const ForgotPasswordPg(standalone: true)),

    // 2FA
    GoRoute(path: '/settings/two-factor',
     builder: (context, state) => const TwoFactorPg()),

    // managing data
    GoRoute(path: '/settings/manage-data',
     builder: (context, state) => const ManageDataPg()),

    // FAQs
    GoRoute(path: '/settings/faqs',
    builder: (context, state) => const FaqsPg()),

    // contact us
    GoRoute(path: '/settings/contact',
    builder: (context, state) => const ContactSupportPg()),

    // report problem
    GoRoute(path: '/settings/report',
    builder: (context, state) => const ReportProblemPg()),

    // Wardrobe entry
    GoRoute(
      path: '/wardrobe',
      builder: (context, state) =>
          const WardrobeEntryPage(),
    ),

    // Wardrobe view
    GoRoute(
      path: '/wardrobe-view',
      builder: (context, state) =>
          const WardrobePage(),
    ),

    // Add Item
    GoRoute(
      path: '/add-item',
      builder: (context, state) =>
          const AddItemPage(),
    ),

    // ---------------- NEW: ADMIN + LOADING ----------------

    // Role load hote waqt spinner
    GoRoute(
      path: '/loading',
      builder: (context, state) => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
    ),

    // Admin login
    GoRoute(
      path: '/admin-login',
      builder: (context, state) => const AdminLoginPg(),
    ),
    GoRoute(
      path: '/about',
      builder: (context, state) => const FuturePage(title: 'About Us'),
    ),
    // Admin panel (sidebar + dashboard/users/feedbacks/support/settings)
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminShell(),
    ),
  ],
);