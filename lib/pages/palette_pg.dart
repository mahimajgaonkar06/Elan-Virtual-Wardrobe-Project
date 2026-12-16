
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';

class PalettePage extends StatelessWidget {
  const PalettePage({super.key});

  // CHANGE: Edit your palette colours here.
  final List<Color> palette = const [
    Color(0xFF702B35),
    Color(0xFF9C5155),
    Color(0xFFC98276),
    Color(0xFFE3B49D),
    Color(0xFFEBD8C5),
    Color(0xFF6D806C),
    Color(0xFF354C45),
    Color(0xFF343A56),
  ];

  // CHANGE: Edit colour names here.
  final List<String> colorNames = const [
    'Wine',
    'Rose',
    'Terracotta',
    'Peach',
    'Beige',
    'Sage',
    'Forest',
    'Navy',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolors.beige,

      body: Row(
        children: [

          // LEFT SIDEBAR
          Container(
            width: 155, // CHANGE: Sidebar width
            color: Appcolors.maroon,

            child: Column(
              children: [

                const SizedBox(height: 8),

                const Text(
                  'Élan',
                  style: TextStyle(
                    fontFamily: 'Island Moments',
                    fontSize: 43,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 20),

                _sideButton(context, 'Home', Icons.home, '/home'),
                _sideButton(context, 'Wardrobe', Icons.checkroom, '/wardrobe'),
                _sideButton(context, 'Try-On', Icons.person, '/try-on'),
                _sideButton(context, 'Planner', Icons.calendar_month, '/planner'),
                _sideButton(context, 'Saved Looks', Icons.favorite, '/saved-looks'),
                _sideButton(context, 'Profile', Icons.person_outline, '/profile'),
                _sideButton(context, 'Settings', Icons.settings, '/settings'),

                const Spacer(),

                _sideButton(context, 'Log-Out', Icons.logout, '/login'),

                const SizedBox(height: 15),
              ],
            ),
          ),

          // MAIN CONTENT
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [

                  const Text(
                    'Your Personal Colour Palette',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Gelasio',
                      fontSize: 25,
                      color: Appcolors.maroon,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Discover the colours that complement your look.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13),
                  ),

                  const SizedBox(height: 25),

                  // COLOUR PALETTE CARD
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      color: Appcolors.buttonBeige,
                      borderRadius: BorderRadius.circular(18),
                    ),

                    child: Column(
                      children: [

                        const Text(
                          'YOUR BEST COLOURS',
                          style: TextStyle(
                            fontFamily: 'Gelasio',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Appcolors.maroon,
                          ),
                        ),

                        const SizedBox(height: 22),

                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 20,
                          runSpacing: 22,

                          children: List.generate(
                            palette.length,
                            (index) {
                              return Column(
                                children: [

                                  CircleAvatar(
                                    radius: 27, // CHANGE: Circle size
                                    backgroundColor: palette[index],
                                  ),

                                  const SizedBox(height: 7),

                                  Text(
                                    colorNames[index],
                                    style: const TextStyle(
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // BODY SHAPE SECTION
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      color: Appcolors.buttonBeige,
                      borderRadius: BorderRadius.circular(18),
                    ),

                    child: Column(
                      children: [

                        const Text(
                          'YOUR BODY SHAPE',
                          style: TextStyle(
                            fontFamily: 'Gelasio',
                            fontSize: 20,
                            color: Appcolors.maroon,
                          ),
                        ),

                        const SizedBox(height: 15),

                        // CHANGE: Replace with your actual body shape image.
                        Image.asset(
                          'assets/images/body_shapes/Hourglass.png',
                          height: 210,
                          fit: BoxFit.contain,

                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox(
                              height: 180,
                              child: Center(
                                child: Text('Add body shape image'),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 10),

                        // CHANGE: Connect actual body shape from backend.
                        const Text(
                          'HOURGLASS',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: Appcolors.maroon,
                          ),
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'Your proportions are balanced with a '
                          'defined waistline.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // STYLING RECOMMENDATIONS
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Style Recommendations',
                      style: TextStyle(
                        fontFamily: 'Gelasio',
                        fontSize: 20,
                        color: Appcolors.maroon,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  _recommendation(
                    'Wrap Dresses',
                    'Highlight your natural waistline.',
                    Icons.checkroom,
                  ),

                  _recommendation(
                    'High-Waisted Outfits',
                    'Create a balanced silhouette.',
                    Icons.style,
                  ),

                  _recommendation(
                    'Balanced Silhouettes',
                    'Choose outfits that complement your proportions.',
                    Icons.favorite,
                  ),

                  const SizedBox(height: 25),

                  // WARDROBE BUTTON
                  ElevatedButton(
                    onPressed: () => context.go('/wardrobe'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Appcolors.maroon,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 13,
                      ),
                    ),
                    child: const Text('Explore My Wardrobe →'),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SIDEBAR BUTTON
  Widget _sideButton(
    BuildContext context,
    String title,
    IconData icon,
    String route,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      child: SizedBox(
        width: double.infinity,
        height: 34,

        child: TextButton.icon(
          onPressed: () => context.go(route),
          icon: Icon(
            icon,
            size: 15,
            color: Appcolors.maroon,
          ),
          label: Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Appcolors.maroon,
            ),
          ),
          style: TextButton.styleFrom(
            backgroundColor: Appcolors.beige,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
        ),
      ),
    );
  }

  // RECOMMENDATION CARD
  Widget _recommendation(
    String title,
    String description,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),

      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        children: [

          Icon(
            icon,
            color: Appcolors.maroon,
            size: 25,
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  description,
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
