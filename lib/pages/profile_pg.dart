
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Uint8List? photoBytes;

  String gender = 'Female';
  String bodyShape = '';
  bool showResults = false;

  final height = TextEditingController();
  final weight = TextEditingController();
  final waist = TextEditingController();
  final bust = TextEditingController();
  final shoulder = TextEditingController();
  final hip = TextEditingController();

  // Edit these colours whenever you want.
  final List<Color> palette = const [
    Color(0xFF4B0710),
    Color.fromARGB(255, 109, 71, 56),
    Color.fromARGB(255, 88, 95, 134),
    Color.fromARGB(255, 11, 75, 96),
    Color.fromARGB(255, 196, 162, 193),
    Color.fromARGB(255, 53, 43, 33),
    Color(0xFF383838),
    Color.fromARGB(255, 23, 72, 39),
  ];

  // Upload profile photo.
  Future<void> uploadPhoto() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result != null && result.files.single.bytes != null) {
      setState(() {
        photoBytes = result.files.single.bytes;
      });
    }
  }

  // Calculate one of the four body shapes for all genders.
  void getPalette() {
    final h = double.tryParse(height.text) ?? 0;
    final w = double.tryParse(weight.text) ?? 0;
    final waistValue = double.tryParse(waist.text) ?? 0;
    final bustValue = double.tryParse(bust.text) ?? 0;
    final shoulderValue = double.tryParse(shoulder.text) ?? 0;
    final hipValue = double.tryParse(hip.text) ?? 0;

    if (h <= 0 ||
        w <= 0 ||
        waistValue <= 0 ||
        bustValue <= 0 ||
        shoulderValue <= 0 ||
        hipValue <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter all six measurements.'),
        ),
      );
      return;
    }

    String result;

    final largest = [
      bustValue,
      shoulderValue,
      hipValue,
    ].reduce((a, b) => a > b ? a : b);

    final waistRatio = waistValue / largest;

    // Hourglass: balanced bust and hips with a defined waist.
    if ((bustValue - hipValue).abs() / largest <= 0.05 &&
        waistRatio <= 0.75) {
      result = 'Hourglass';
    }
    // Pear: hips are noticeably wider than bust and shoulders.
    else if (hipValue > bustValue * 1.05 &&
        hipValue > shoulderValue * 1.05) {
      result = 'Pear';
    }
    // Inverted Triangle: shoulders or bust are noticeably wider than hips.
    else if (shoulderValue > hipValue * 1.05 ||
        bustValue > hipValue * 1.05) {
      result = 'Inverted Triangle';
    }
    // Remaining proportions.
    else {
      result = 'Rectangle';
    }

    setState(() {
      bodyShape = result;
      showResults = true;
    });
  }

  // Image filename changes according to gender and body shape.
  String get bodyShapeImage {
    final genderPrefix = gender == 'Male'
        ? 'male'
        : gender == 'Female'
            ? 'female'
            : 'unisex';

    final shapeName = bodyShape.toLowerCase().replaceAll(' ', '_');

    return 'assets/images/${genderPrefix}_$shapeName.png';
  }

  // Body-shape descriptions.
  String get bodyShapeDescription {
    switch (bodyShape) {
      case 'Hourglass':
        return 'Naturally balanced proportions with a defined waist and proportionate bust and hips.';
      case 'Pear':
        return 'Your hips are wider than your upper body. Balanced silhouettes can complement your proportions.';
      case 'Inverted Triangle':
        return 'Your upper body is broader than your lower body. Balanced silhouettes can complement your proportions.';
      case 'Rectangle':
        return 'Your shoulders, waist and hips have relatively similar measurements.';
      default:
        return '';
    }
  }

  // Style highlights change according to the calculated shape.
  List<String> get styleHighlights {
    switch (bodyShape) {
      case 'Hourglass':
        return [
          'Defined waistlines',
          'Fitted silhouettes',
          'Wrap & belted styles',
        ];
      case 'Pear':
        return [
          'Structured upper layers',
          'Balanced silhouettes',
          'Straight-leg styles',
        ];
      case 'Inverted Triangle':
        return [
          'Balanced lower silhouettes',
          'V-neck styles',
          'Relaxed bottom wear',
        ];
      case 'Rectangle':
        return [
          'Layered outfits',
          'Defined waist details',
          'Structured silhouettes',
        ];
      default:
        return [];
    }
  }

  String get stylingMotto {
    switch (bodyShape) {
      case 'Hourglass':
        return 'Celebrate your curves. Define your silhouette.';
      case 'Pear':
        return 'Balance your proportions. Own your style.';
      case 'Inverted Triangle':
        return 'Create balance. Wear your confidence.';
      case 'Rectangle':
        return 'Experiment with layers. Define your look.';
      default:
        return '';
    }
  }

  @override
  void dispose() {
    height.dispose();
    weight.dispose();
    waist.dispose();
    bust.dispose();
    shoulder.dispose();
    hip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolors.beige,
      body: Row(
        children: [
          // LEFT SIDEBAR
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

                const SizedBox(height: 20),

                _sideButton(context, 'Home', Icons.home, '/'),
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

          // MAIN CONTENT
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 25,
                vertical: 12,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Palette',
                        style: TextStyle(
                          fontFamily: 'Gelasio',
                          fontSize: 32,
                          color: Colors.black,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // PHOTO UPLOAD
                      Center(
                        child: RichText(
                          text: const TextSpan(
                            children: [
                              TextSpan(
                                text: 'Add Your Straight Face Photo ',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 20,
                                ),
                              ),
                              TextSpan(
                                text: '*',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      Center(
                        child: GestureDetector(
                          onTap: uploadPhoto,
                          child: Container(
                            height: 115,
                            width: 115,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFE2E2E2),
                            ),
                            child: photoBytes != null
                                ? ClipOval(
                                    child: Image.memory(
                                      photoBytes!,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : const Icon(
                                    Icons.person,
                                    size: 65,
                                    color: Colors.white,
                                  ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Center(
                        child: ElevatedButton(
                          onPressed: uploadPhoto,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Appcolors.button1,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Add'),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // GENDER SELECTION
                      RichText(
                        text: const TextSpan(
                          children: [
                            TextSpan(
                              text: 'Gender ',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 15,
                              ),
                            ),
                            TextSpan(
                              text: '*',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 5),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.spaceAround,
                          children: ['Female', 'Male', 'Non-Binary'].map((value) {
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Radio<String>(
                                  value: value,
                                  groupValue: gender,
                                  activeColor: Appcolors.maroon,
                                  onChanged: (newValue) {
                                    setState(() {
                                      gender = newValue!;
                                      showResults = false;
                                    });
                                  },
                                ),
                                Text(
                                  value,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // MEASUREMENT FIELDS
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final fieldWidth =
                                (constraints.maxWidth - 24) / 3;

                            return Wrap(
                              spacing: 12,
                              runSpacing: 14,
                              children: [
                                SizedBox(
                                  width: fieldWidth,
                                  child: _measurementField('Height', height),
                                ),
                                SizedBox(
                                  width: fieldWidth,
                                  child: _measurementField('Weight', weight),
                                ),
                                SizedBox(
                                  width: fieldWidth,
                                  child: _measurementField('Waist', waist),
                                ),
                                SizedBox(
                                  width: fieldWidth,
                                  child: _measurementField('Bust', bust),
                                ),
                                SizedBox(
                                  width: fieldWidth,
                                  child: _measurementField('Shoulder', shoulder),
                                ),
                                SizedBox(
                                  width: fieldWidth,
                                  child: _measurementField('Hip', hip),
                                ),
                              ],
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 20),

                      // GET PALETTE BUTTON
                      Center(
                        child: ElevatedButton(
                          onPressed: getPalette,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Appcolors.button1,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 35,
                              vertical: 12,
                            ),
                          ),
                          child: const Text('Get My Palette'),
                        ),
                      ),

                      // RESULTS APPEAR BELOW THE FORM.
                      if (showResults) ...[
                        const SizedBox(height: 20),

                        // COLOUR PALETTE
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 15,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              const Text(
                                'Color Palette',
                                style: TextStyle(
                                  fontFamily: 'Gelasio',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              ...palette.map(
                                (color) => CircleAvatar(
                                  radius: 14,
                                  backgroundColor: color,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 25),

                        // BODY SHAPE RESULT CARD
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final imageWidth =
                                  constraints.maxWidth * 0.36;

                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // BODY SHAPE IMAGE
                                  Container(
                                    width: imageWidth,
                                    height: 400,
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Image.asset(
                                      bodyShapeImage,
                                      fit: BoxFit.contain,
                                      errorBuilder: (context, error, stackTrace) {
                                        return const Center(
                                          child: Text(
                                            'Body shape image not found',
                                            textAlign: TextAlign.center,
                                          ),
                                        );
                                      },
                                    ),
                                  ),

                                  const SizedBox(width: 18),

                                  // BODY SHAPE DETAILS
                                  Expanded(
                                    child: Column(
                                      children: [
                                        const Text(
                                          'your body shape',
                                          style: TextStyle(
                                            fontFamily: 'Gelasio',
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),

                                        const SizedBox(height: 5),

                                        Text(
                                          bodyShape.toUpperCase(),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontFamily: 'Gelasio',
                                            fontSize: 23,
                                            fontWeight: FontWeight.bold,
                                            color: Appcolors.maroon,
                                          ),
                                        ),

                                        const SizedBox(height: 12),

                                        Text(
                                          bodyShapeDescription,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontFamily: 'Gelasio',
                                            fontSize: 18,
                                          ),
                                        ),

                                        const SizedBox(height: 20),

                                        const Text(
                                          'YOUR STYLE HIGHLIGHTS',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontFamily: 'Gelasio',
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),

                                        const SizedBox(height: 10),

                                        ...styleHighlights.map(
                                          (item) => Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 10,
                                            ),
                                            child: Text(
                                              item,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                fontFamily: 'Gelasio',
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                        ),

                                        const SizedBox(height: 8),

                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: Appcolors.maroon,
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Column(
                                            children: [
                                              const Text(
                                                'YOUR STYLING MOTTO',
                                                style: TextStyle(
                                                  fontFamily: 'Gelasio',
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                stylingMotto,
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(
                                                  fontFamily: 'Gelasio',
                                                  fontSize: 11,
                                                  fontStyle: FontStyle.italic,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        const SizedBox(height: 15),

                                        ElevatedButton(
                                          onPressed: () {
                                            context.go('/wardrobe');
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Appcolors.maroon,
                                            foregroundColor: Colors.white,
                                          ),
                                          child: const Text(
                                            'Explore my style →',
                                            style: TextStyle(
                                              fontFamily: 'Gelasio',
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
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

  // MEASUREMENT FIELD
  Widget _measurementField(
    String label,
    TextEditingController controller,
  ) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          color: Colors.white,
          fontFamily: 'Gelasio',
          fontSize: 13,
        ),
        filled: true,
        fillColor: const Color(0xFF8F7A7D),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
      ),
    );
  }
}
