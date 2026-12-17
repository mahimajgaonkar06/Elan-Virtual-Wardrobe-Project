
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/data/wardrobe_store.dart';

class WardrobeSidebar extends StatelessWidget {
  const WardrobeSidebar({super.key});

  // Reusable function to create each sidebar navigation button.
  Widget sideButton(
    BuildContext context,
    String title,
    IconData icon,
    String route, {
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),

      child: InkWell(
        // Disabled buttons cannot be clicked.
        onTap: enabled ? () => context.go(route) : null,

        child: Container(
          height: 29,
          padding: const EdgeInsets.symmetric(horizontal: 9),

          decoration: BoxDecoration(
            color: Appcolors.buttonBeige,
            borderRadius: BorderRadius.circular(7),
          ),

          child: Row(
            children: [
              Icon(
                icon,
                size: 13,
                color: enabled
                    ? Appcolors.maroon
                    : Colors.grey,
              ),

              const SizedBox(width: 9),

              Text(
                title,
                style: TextStyle(
                  fontSize: 10,
                  color: enabled
                      ? Colors.black
                      : Colors.grey,
                  fontFamily: 'Gelasio',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: WardrobeStore.instance,

      builder: (context, child) {

        // Check whether at least one clothing item exists.
        final bool hasItems =
            !WardrobeStore.instance.isEmpty;

        return Container(
          width: 125,
          color: Appcolors.maroon,

          child: Column(
            children: [
              const SizedBox(height: 5),

              // Élan logo.
              const Text(
                'Élan',
                style: TextStyle(
                  fontFamily: 'Island Moments',
                  fontSize: 37,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 15),

              // Sidebar navigation options.
              sideButton(
                context,
                'Home',
                Icons.home,
                '/home',
              ),

              sideButton(
                context,
                'Wardrobe',
                Icons.checkroom,
                '/wardrobe',
              ),

              // Try-On is enabled only when wardrobe has items.
              sideButton(
                context,
                'Try-On',
                Icons.person,
                '/try-on',
                enabled: hasItems,
              ),

              sideButton(
                context,
                'Planner',
                Icons.calendar_month,
                '/planner',
              ),

              sideButton(
                context,
                'Saved Looks',
                Icons.favorite,
                '/saved-looks',
              ),

              sideButton(
                context,
                'Profile',
                Icons.person_outline,
                '/profile',
              ),

              sideButton(
                context,
                'Settings',
                Icons.settings,
                '/settings',
              ),

              // Pushes logout to the bottom.
              const Spacer(),

              sideButton(
                context,
                'Log-Out',
                Icons.logout,
                '/login',
              ),

              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}
