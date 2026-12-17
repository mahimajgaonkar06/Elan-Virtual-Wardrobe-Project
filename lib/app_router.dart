
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';

import 'pages/landing_pg.dart';
import 'pages/login_pg.dart';
import 'pages/signup_pg.dart';
import 'pages/profile_pg.dart';
import 'pages/home_pg.dart';
import 'pages/palette_pg.dart';

// Pages for adding clothes and viewing the wardrobe.
import 'package:elan/pages/add_item_page.dart';
import 'package:elan/pages/wardrobe_page.dart';

// tryon
import 'package:elan/pages/tryon_pg.dart';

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
      builder: (context, state)
       {
        final data = state.extra as Map<String, dynamic>;

        return PalettePage(
          gender: data['gender'] as String,
          bodyShape: data['bodyShape'] as String,
          palette: List<Color>.from(data['palette'] as List),
          );
        },
      ),

    // Temporary pages
    GoRoute(
      path: '/about',
      builder: (context, state) => const FuturePage(title: 'About Us'),
    ),
    
    GoRoute(
      path: '/try-on',
      builder: (context, state) => const TryOnEntryPage(),
    ),
    GoRoute(
      path: '/planner',
      builder: (context, state) => const FuturePage(title: 'Planner'),
    ),
    GoRoute(
      path: '/saved-looks',
      builder: (context, state) => const FuturePage(title: 'Saved Looks'),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const FuturePage(title: 'Settings'),
    ),

    // Wardrobe entry checks whether saved items exist.
    GoRoute(
      path: '/wardrobe',
      builder: (context, state) => const WardrobeEntryPage(),
    ),

    // Displays all saved clothing items.
    GoRoute(
      path: '/wardrobe-view',
      builder: (context, state) => const WardrobePage(),
    ),

    // Opens the Add Item form.
    GoRoute(
      path: '/add-item',
      builder: (context, state) => const AddItemPage(),
    ),
  ],
);
