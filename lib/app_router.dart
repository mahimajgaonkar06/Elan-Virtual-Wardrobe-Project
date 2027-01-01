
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
// import 'package:elan/pages/tryon_pg.dart';

// Planner pages
import 'package:elan/pages/planner_pg.dart';
import 'package:elan/pages/planner_schedule_pg.dart';

// Loading page
import 'package:elan/pages/loading_flow_pg.dart';

// Saved outfits
import 'package:elan/pages/saved_looks_pg.dart';

// Settings pages
import 'package:elan/pages/settings_pg.dart';
import 'package:elan/pages/settings_sub_pgs.dart';

// Admin pages
import 'package:elan/admin/admin_shell.dart';
import 'package:elan/admin/admin_login_pg.dart';

class AuthNotifier extends ChangeNotifier {
  final _db = Supabase.instance.client;

  String? role;

  AuthNotifier() {
    _load();

    _db.auth.onAuthStateChange.listen((_) {
      role = null;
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
        final p = await _db
            .from('profiles')
            .select('role')
            .eq('user_id', u.id)
            .single();

        role = p['role'] as String;
      } catch (_) {
        role = 'user';
      }

      if (role == 'admin') {
        PresenceService.stop();
      } else {
        PresenceService.start();
      }
    }

    notifyListeners();
  }
}

final authNotifier = AuthNotifier();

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

final router = GoRouter(
  refreshListenable: authNotifier,

  redirect: (context, state) {
    final path = state.matchedLocation;

    final loggedIn =
        Supabase.instance.client.auth.currentUser != null;

    final role = authNotifier.role;

    final isAdminArea =
        path.startsWith('/admin') && path != '/admin-login';

    if (!loggedIn) {
      return isAdminArea ? '/admin-login' : null;
    }

    if (role == null) {
      return path == '/loading' ? null : '/loading';
    }

    if (role == 'admin') {
      if (isAdminArea || path.startsWith('/settings')) {
        return null;
      }

      return '/admin';
    }

    if (isAdminArea ||
        path == '/admin-login' ||
        path == '/loading') {
      return '/home';
    }

    return null;
  },

  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const LandingPg(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupPage(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfilePage(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/palette',
      builder: (context, state) {
        final extra = state.extra;

        if (extra is! Map<String, dynamic> ||
            extra['gender'] is! String ||
            extra['bodyShape'] is! String ||
            extra['palette'] is! List) {
          return const Scaffold(
            body: Center(
              child: Text(
                'Palette data not found. Please analyse your profile again.',
              ),
            ),
          );
        }

        final colors = (extra['palette'] as List)
            .whereType<Color>()
            .toList();

        return PalettePage(
          gender: extra['gender'] as String,
          bodyShape: extra['bodyShape'] as String,
          palette: colors,
        );
      },
    ),
    // GoRoute(
    //   path: '/try-on',
    //   builder: (context, state) => const TryOnEntryPage(),
    // ),

    // Schedule editor. No extra means a new blank schedule.
    GoRoute(
      path: '/planner-schedule',
      builder: (context, state) {
        final extra = state.extra;
        final schedule = extra is Map<DateTime, String>
            ? extra
            : <DateTime, String>{};

        return PlannerSchedulePg(
          initialSchedule: schedule,
        );
      },
    ),

    // Keep the old path working for existing navigation.
    GoRoute(
      path: '/planner',
      builder: (context, state) {
        final extra = state.extra;
        final schedule = extra is Map<DateTime, String>
            ? extra
            : <DateTime, String>{};

        return PlannerSchedulePg(
          initialSchedule: schedule,
        );
      },
    ),

    GoRoute(
      path: '/loading-flow',
      builder: (context, state) {
        final extra = state.extra;
        final schedule = extra is Map<DateTime, String>
            ? extra
            : <DateTime, String>{};

        return LoadingFlowPg(schedule: schedule);
      },
    ),

    GoRoute(
      path: '/planner-outfits',
      builder: (context, state) {
        final extra = state.extra;
        final schedule = extra is Map<DateTime, String>
            ? extra
            : <DateTime, String>{};

        return PlannerPg(schedule: schedule);
      },
    ),

    GoRoute(
      path: '/saved-looks',
      builder: (context, state) => const SavedLooksPg(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPg(),
    ),
    GoRoute(
      path: '/settings/change-password',
      builder: (context, state) => const ChangePasswordPg(),
    ),
    GoRoute(
      path: '/settings/forgot-password',
      builder: (context, state) => const ForgotPasswordPg(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) =>
          const ForgotPasswordPg(standalone: true),
    ),
    GoRoute(
      path: '/settings/two-factor',
      builder: (context, state) => const TwoFactorPg(),
    ),
    GoRoute(
      path: '/settings/manage-data',
      builder: (context, state) => const ManageDataPg(),
    ),
    GoRoute(
      path: '/settings/faqs',
      builder: (context, state) => const FaqsPg(),
    ),
    GoRoute(
      path: '/settings/contact',
      builder: (context, state) => const ContactSupportPg(),
    ),
    GoRoute(
      path: '/settings/report',
      builder: (context, state) => const ReportProblemPg(),
    ),
    GoRoute(
      path: '/wardrobe',
      builder: (context, state) => const AddItemPage(),
    ),
    GoRoute(
      path: '/wardrobe-view',
      builder: (context, state) => const WardrobePage(),
    ),
    GoRoute(
      path: '/add-item',
      builder: (context, state) => const AddItemPage(),
    ),
    GoRoute(
      path: '/loading',
      builder: (context, state) => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
    ),
    GoRoute(
      path: '/admin-login',
      builder: (context, state) => const AdminLoginPg(),
    ),
    GoRoute(
      path: '/about',
      builder: (context, state) =>
          const FuturePage(title: 'About Us'),
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminShell(),
    ),
  ],
);
