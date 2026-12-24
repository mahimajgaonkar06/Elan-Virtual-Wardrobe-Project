import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/pages/sidebar_pg.dart';
import 'package:elan/app_router.dart' show authNotifier;

// Sidebar index: Home 0, Wardrobe 1, Try-On 2, Planner 3,
// Saved Looks 4, Profile 5, Settings 6

// Common page layout: sidebar + header (Gelasio 23) + white divider
class ElanPageShell extends StatelessWidget {
  final String title;
  final String? subtitle;
  final int sidebarIndex;
  final Widget child;
  final bool showBack; // sub pages ke liye back arrow
  final Widget? trailing;
  final bool scrollable; // false = child ko pura area do (grid ke liye)
  final double maxWidth;

  const ElanPageShell({
    super.key,
    required this.title,
    required this.sidebarIndex,
    required this.child,
    this.subtitle,
    this.showBack = false,
    this.trailing,
    this.scrollable = true,
    this.maxWidth = 680,
  });

  @override
  Widget build(BuildContext context) {
    // Admin ke liye user wala (light) sidebar nahi dikhana.
    // Admin ka apna dark sidebar AdminShell mein already hai.
    final isAdmin = authNotifier.role == 'admin';

    return Scaffold(
      backgroundColor: Appcolors.beige,
      body: Row(
        children: [
          if (!isAdmin) ElanSidebar(selectedIndex: sidebarIndex),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 15, 20, 10),
                  child: Row(
                    children: [
                      if (showBack)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () => goBackToSettings(context),
                            child: const Icon(Icons.arrow_back,
                                color: Appcolors.maroon),
                          ),
                        ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style: const TextStyle(
                                  fontFamily: 'Gelasio', fontSize: 23)),
                          if (subtitle != null)
                            Text(subtitle!,
                                style: const TextStyle(
                                    fontFamily: 'Gelasio',
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic)),
                        ],
                      ),
                      const Spacer(),
                      if (trailing != null) trailing!,
                    ],
                  ),
                ),
                const Divider(color: Colors.white),
                Expanded(
                  child: scrollable
                      ? SingleChildScrollView(
                          padding: EdgeInsets.all(maxWidth == double.infinity ? 0 : 20),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: maxWidth), // const hata diya
                              child: child,
                            ),
                          ),
                        )
                      : child,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void goBackToSettings(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/settings');
  }
}