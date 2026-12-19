
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';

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
          const FuturePage(title: 'Saved Looks'),
    ),

    // Settings
    GoRoute(
      path: '/settings',
      builder: (context, state) =>
          const FuturePage(title: 'Settings'),
    ),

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
  ],
);
