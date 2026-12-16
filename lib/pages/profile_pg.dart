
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

  // Uploaded photo
  Uint8List? photoBytes;

  // Selected gender
  String gender = 'Female';

  // Measurement controllers
  final height = TextEditingController();
  final weight = TextEditingController();
  final waist = TextEditingController();
  final bust = TextEditingController();
  final shoulder = TextEditingController();
  final hip = TextEditingController();

  bool showResults = false;
  String bodyShape = '';

  // CHANGE: Edit these palette colours whenever required.
  final List<Color> palette = [
    const Color.fromARGB(255, 0, 73, 150),
    const Color.fromARGB(255, 56, 49, 129),
    const Color.fromARGB(255, 68, 49, 82),
    const Color.fromARGB(255, 64, 2, 64),
    const Color.fromARGB(255, 73, 26, 32),
    const Color.fromARGB(255, 67, 37, 5),
    const Color.fromARGB(255, 12, 69, 35),
    const Color.fromARGB(255, 49, 7, 7),
  ];

  // Upload image from PC or gallery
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

  // Basic temporary body-shape calculation.
  // Replace this with your backend/MediaPipe result later.
  void getPalette() {
    final b = double.tryParse(bust.text) ?? 0;
    final w = double.tryParse(waist.text) ?? 0;
    final h = double.tryParse(hip.text) ?? 0;

    if (b == 0 || w == 0 || h == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter Bust, Waist and Hip measurements')),
      );
      return;
    }

    String result;

    if ((b - h).abs() <= 5 && w < b * 0.75) {
      result = 'Hourglass';
    } else if (h > b * 1.05) {
      result = 'Pear';
    } else if (b > h * 1.05) {
      result = 'Inverted Triangle';
    } else if (w >= b * 0.75) {
      result = 'Rectangle';
    } else {
      result = 'Hourglass';
    }

    context.go('/palette');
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
            width: 155, // CHANGE: Sidebar width
            color: Appcolors.maroon,

            child: Column(
              children: [

                const SizedBox(height: 8),

                // Logo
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

                const SizedBox(height: 15),
              ],
            ),
          ),

          // MAIN PROFILE AREA
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25),

              child: Column(
                children: [

                  const Text(
                    'Profile',
                    style: TextStyle(
                      fontFamily: 'Gelasio',
                      fontSize: 24,
                      color: Color.fromARGB(255, 0, 0, 0),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // PHOTO UPLOAD
                  const Text(
                    'Add Your Straight Face Photo',
                    style: TextStyle(
                      fontFamily: 'Gelasio',
                      fontSize: 20,
                    ),
                  ),

                  const SizedBox(height: 15),

                  GestureDetector(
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

                  const SizedBox(height: 10),

                  ElevatedButton(
                    onPressed: uploadPhoto,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Appcolors.button1,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Add'),
                  ),

                  const SizedBox(height: 20),

                  // GENDER SELECTION
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Gender:  '),

                      ...['Female', 'Male', 'Non-Binary'].map((value) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Radio<String>(
                              value: value,
                              groupValue: gender,
                              activeColor: Appcolors.maroon,
                              onChanged: (v) {
                                setState(() {
                                  gender = v!;
                                });
                              },
                            ),
                            Text(value),
                            const SizedBox(width: 8),
                          ],
                        );
                      }),
                    ],
                  ),

                  const SizedBox(height: 15),

                  // MEASUREMENT FIELDS
                  Wrap(
                    spacing: 15,
                    runSpacing: 15,
                    children: [
                      _measurementField('Height', height),
                      _measurementField('Weight', weight),
                      _measurementField('Waist', waist),
                      _measurementField('Bust', bust),
                      _measurementField('Shoulder', shoulder),
                      _measurementField('Hip', hip),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // GET PALETTE BUTTON
                  ElevatedButton(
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

                  // RESULTS
                  if (showResults) ...[

                    const SizedBox(height: 30),

                    const Text(
                      'Your Colour Palette',
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Gelasio',
                      ),
                    ),

                    const SizedBox(height: 15),

                    Wrap(
                      spacing: 12,
                      children: palette.map((color) {
                        return CircleAvatar(
                          radius: 13,
                          backgroundColor: color,
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      'Your Body Shape',
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Gelasio',
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      bodyShape.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 0, 0, 0),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // CHANGE: Add your body-shape images here later.
                    Image.asset(
                      'assets/images/body_shapes/$bodyShape.png',
                      height: 220,
                      errorBuilder: (context, error, stackTrace) {
                        return const SizedBox(
                          height: 150,
                          child: Center(
                            child: Text('Body shape image coming soon'),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // REUSABLE SIDEBAR BUTTON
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
          icon: Icon(icon, size: 15, color: Appcolors.maroon),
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

  // REUSABLE MEASUREMENT FIELD
  Widget _measurementField(
    String label,
    TextEditingController controller,
  ) {
    return SizedBox(
      width: 175, // CHANGE: Measurement box width
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Appcolors.buttonBeige,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
