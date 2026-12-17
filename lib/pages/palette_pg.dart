
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';

class PalettePage extends StatelessWidget {
  final String gender;
  final String bodyShape;
  final List<Color> palette;

  const PalettePage({
    super.key,
    required this.gender,
    required this.bodyShape,
    required this.palette,
  });

  String get bodyShapeImage {
    final genderPrefix = gender == 'Male'
        ? 'male'
        : gender == 'Female'
            ? 'female'
            : 'unisex';

    final shapeName = bodyShape
        .toLowerCase()
        .replaceAll(' ', '_');

    return 'assets/images/${genderPrefix}_$shapeName.png';
  }

  String get bodyShapeDescription {
    switch (bodyShape) {
      case 'Hourglass':
        return 'Your upper and lower proportions are balanced with a defined waistline.';

      case 'Pear':
        return 'Your hip measurements are wider in proportion to your upper body.';

      case 'Rectangle':
        return 'Your shoulders, waist and hips have relatively similar proportions.';

      case 'Inverted Triangle':
        return 'Your upper body measurements are wider in proportion to your hips.';

      
      default:
        return '';
    }
  }

  List<Map<String, dynamic>> get recommendations {
    switch (bodyShape) {
      case 'Hourglass':
        return [
          {
            'title': 'Wrap Dresses',
            'description': 'Highlight your natural waistline.',
            'icon': Icons.checkroom,
          },
          {
            'title': 'High-Waisted Outfits',
            'description': 'Complement your balanced proportions.',
            'icon': Icons.style,
          },
          {
            'title': 'Fitted Silhouettes',
            'description': 'Follow your natural body shape.',
            'icon': Icons.favorite,
          },
        ];

      case 'Pear':
        return [
          {
            'title': 'Structured Tops',
            'description': 'Add visual balance to your upper body.',
            'icon': Icons.checkroom,
          },
          {
            'title': 'A-Line Outfits',
            'description': 'Complement your hip proportions.',
            'icon': Icons.style,
          },
          {
            'title': 'Wide Necklines',
            'description': 'Create a balanced silhouette.',
            'icon': Icons.favorite,
          },
        ];

      case 'Rectangle':
        return [
          {
            'title': 'Layered Outfits',
            'description': 'Add dimension to your silhouette.',
            'icon': Icons.checkroom,
          },
          {
            'title': 'Belted Styles',
            'description': 'Create more waist definition.',
            'icon': Icons.style,
          },
          {
            'title': 'Structured Pieces',
            'description': 'Add shape to your outfits.',
            'icon': Icons.favorite,
          },
        ];

      case 'Inverted Triangle':
        return [
          {
            'title': 'V-Neck Tops',
            'description': 'Create a visually balanced upper silhouette.',
            'icon': Icons.checkroom,
          },
          {
            'title': 'Wide-Leg Bottoms',
            'description': 'Add balance to your lower silhouette.',
            'icon': Icons.style,
          },
          {
            'title': 'A-Line Styles',
            'description': 'Complement your proportions.',
            'icon': Icons.favorite,
          },
        ];


      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolors.beige,
      body: Row(
        children: [
          Container(
            width: 165,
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

                const SizedBox(height: 25),

                _sideButton(context, 'Home', Icons.home, '/home'),
                _sideButton(context, 'Wardrobe', Icons.checkroom, '/wardrobe'),
                _sideButton(context, 'Try-On', Icons.person, '/try-on'),
                _sideButton(context, 'Planner', Icons.calendar_month, '/planner'),
                _sideButton(context, 'Saved Looks', Icons.favorite, '/saved-looks'),
                _sideButton(context, 'Profile', Icons.person_outline, '/profile'),
                _sideButton(context, 'Settings', Icons.settings, '/settings'),

                const Spacer(),

                _sideButton(context, 'Log-Out', Icons.logout, '/login'),

                const SizedBox(height: 20),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // COLOUR PALETTE
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Appcolors.buttonBeige,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 20,
                      runSpacing: 22,
                      children: palette.map((color) {
                        return CircleAvatar(
                          radius: 27,
                          backgroundColor: color,
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // BODY SHAPE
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

                        Image.asset(
                          bodyShapeImage,
                          height: 220,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox(
                              height: 180,
                              child: Center(
                                child: Text(
                                  'Body shape image not found.',
                                ),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 10),

                        Text(
                          bodyShape.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: Appcolors.maroon,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          bodyShapeDescription,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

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

                  ...recommendations.map((item) {
                    return _recommendation(
                      item['title'],
                      item['description'],
                      item['icon'],
                    );
                  }),

                  const SizedBox(height: 25),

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
