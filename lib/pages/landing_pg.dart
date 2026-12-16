
import 'package:elan/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LandingPg extends StatelessWidget {
  const LandingPg({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:Appcolors.landingGrey,

      body: Column(
        children: [

          // TOP NAVIGATION BAR
          Container(
            height: 42,
            color:Appcolors.landingGrey,
            padding: const EdgeInsets.symmetric(horizontal: 25),

            child: Row(
              children: [

                // Navigation links
                _navItem(context, 'Home', '/'),
                _navItem(context, 'About Us', '/about'),
                _navItem(context, 'Login', '/login'),
                _navItem(context, 'Sign Up', '/signup'),
                // _navItem(context, 'Profile', '/profile'),

                const Spacer(),

                // Élan logo
                Transform.translate(
                  offset: const Offset(0, -6),
                child:const Text(
                  'Élan',
                  style: TextStyle(
                    fontFamily: 'Island Moments',
                    fontSize: 45,
                    color: Colors.white,
                    fontStyle: FontStyle.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(
            color: Colors.white,
            thickness: 1,
            height: 1,
          ),
          const SizedBox(height: 10),

          // MAIN LANDING PAGE IMAGE
          Expanded(
            child: Center(
              child: Container(
                width: 850,
                height: 550,
                padding: const EdgeInsets.all(7),

                decoration: BoxDecoration(
                  color:Appcolors.landingGrey,
                  borderRadius: BorderRadius.circular(18),
                ),

                // Display our existing fashion image
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(43),

                  child: Image.asset(
                    'assets/images/landing_page.png',
                    fit: BoxFit.cover,

                    // Shows an error if the image path is incorrect
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Text(
                          'Image not found. Check asset path.',
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Reusable navigation item
  Widget _navItem(
    BuildContext context,
    String title,
    String route,
  ) {
    return TextButton(
      onPressed: () {
        context.go(route);
      },

      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontFamily:'Gelasio',
          fontSize: 20,
        ),
      ),
    );
  }
}
