import 'package:flutter/material.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ElanSidebar extends StatelessWidget {
  final int selectedIndex;

  const ElanSidebar({super.key, required this.selectedIndex});

  static const items = [
    [Icons.home_outlined, 'Home'],
    [Icons.checkroom_outlined, 'Wardrobe'],
    // [Icons.accessibility_new, 'Try-On'],
    [Icons.calendar_month_outlined, 'Planner'],
    [Icons.favorite_border, 'Saved Looks'],
    [Icons.person_outline, 'Profile'],
    [Icons.settings_outlined, 'Settings'],
  ];
  static const routes = [
    '/home',
    '/wardrobe',
    // '/try-on',
    '/planner',
    '/saved-looks',
    '/profile',
    '/settings',
  ];
  Future<void> _logout(BuildContext context) async {
    try {
      await Supabase.instance.client.auth.signOut();

      if (!context.mounted) return;

      context.go('/login');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Logged out successfully!'),
        ),
      );
    } on AuthException catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Logout failed. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 190,
      color: Appcolors.maroon,
      padding: const EdgeInsets.symmetric(
        vertical: 20,
        horizontal: 14,
      ),
      child: Column(
        children: [
          const Text(
            'Élan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 40,
              fontFamily: 'Island Moments',
              fontStyle: FontStyle.italic,
            ),
          ),

          const SizedBox(height: 20),

          for (int i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: InkWell(
                onTap: () {
                  if (i != selectedIndex) {
                    context.go(routes[i]);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 10,
                  ),
                  decoration: BoxDecoration(
                    color: i == selectedIndex
                        ? Colors.white
                        : Colors.white.withOpacity(0.75),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        items[i][0] as IconData,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        items[i][1] as String,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          const Spacer(),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _logout(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.75),
                foregroundColor: Colors.black,
              ),
              child: const Text(
                'Log-Out',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}