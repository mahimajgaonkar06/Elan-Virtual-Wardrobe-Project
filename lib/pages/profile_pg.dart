
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';

import 'package:elan/theme/app_colors.dart';
import 'package:elan/widgets/elan_page_shell.dart';
import 'package:elan/data/profile_store.dart';
import 'package:elan/supabase_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileStore _store = ProfileStore.instance;

  // Stores the uploaded full-body photograph.
  Uint8List? photoBytes;

  String gender = 'Female';
  String bodyShape = '';

  bool showResults = false;
  bool savingProfile = false;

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

  @override
  void initState() {
    super.initState();

    // Restore previously entered profile information.
    photoBytes = _store.photoBytes;
    gender = _store.gender;
    bodyShape = _store.bodyShape;
    showResults = _store.showResults;

    height.text = _store.height;
    weight.text = _store.weight;
    waist.text = _store.waist;
    bust.text = _store.bust;
    shoulder.text = _store.shoulder;
    hip.text = _store.hip;

    // Load saved profile from Supabase if needed.
    if (!_store.loaded) {
      _loadFromDb();
    }
  }

  String _fmt(dynamic v) {
    if (v == null) return '';
    final n = v as num;
    return n == n.truncate() ? n.truncate().toString() : n.toString();
  }

  // Load saved profile details and full-body photograph.
  Future<void> _loadFromDb() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final row = await supabase
          .from('profiles')
          .select(
            'gender, height, weight, waist, bust, shoulder, hip, body_shape',
          )
          .eq('id', user.id)
          .maybeSingle();

      Uint8List? photo;

      try {
        // Keep the existing storage path for compatibility.
        // Tanvi can coordinate a new path when backend integration happens.
        photo = await supabase.storage
            .from('profile-photos')
            .download('${user.id}/face.jpg');
      } catch (_) {
        // No photograph has been uploaded yet.
      }

      if (!mounted) return;

      _store.loaded = true;

      if (row == null && photo == null) return;

      setState(() {
        if (row != null) {
          final g = row['gender'];

          if (g == 'Female' || g == 'Male') {
            gender = g;
          }

          height.text = _fmt(row['height']);
          weight.text = _fmt(row['weight']);
          waist.text = _fmt(row['waist']);
          bust.text = _fmt(row['bust']);
          shoulder.text = _fmt(row['shoulder']);
          hip.text = _fmt(row['hip']);

          final shape = row['body_shape'] as String?;

          if (shape != null && shape.isNotEmpty) {
            bodyShape = shape;
            showResults = true;
          }
        }

        if (photo != null) {
          photoBytes = photo;
        }
      });
    } catch (e) {
      debugPrint('Profile loading error: $e');
    }
  }

  // Save profile details and photograph to Supabase.
  Future<void> _saveToDb() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      await supabase.from('profiles').update({
        'gender': gender,
        'height': double.tryParse(height.text),
        'weight': double.tryParse(weight.text),
        'waist': double.tryParse(waist.text),
        'bust': double.tryParse(bust.text),
        'shoulder': double.tryParse(shoulder.text),
        'hip': double.tryParse(hip.text),
        'body_shape': bodyShape,
      }).eq('id', user.id);

      if (photoBytes != null) {
        await supabase.storage.from('profile-photos').uploadBinary(
          '${user.id}/face.jpg',
          photoBytes!,
          fileOptions: const FileOptions(upsert: true),
        );
      }
    } catch (e) {
      _snack('Profile could not be saved: $e');
    }
  }

  @override
  void dispose() {
    // Preserve the profile data when navigating to another page.
    _store.photoBytes = photoBytes;
    _store.gender = gender;
    _store.bodyShape = bodyShape;
    _store.showResults = showResults;

    _store.height = height.text;
    _store.weight = weight.text;
    _store.waist = waist.text;
    _store.bust = bust.text;
    _store.shoulder = shoulder.text;
    _store.hip = hip.text;

    height.dispose();
    weight.dispose();
    waist.dispose();
    bust.dispose();
    shoulder.dispose();
    hip.dispose();

    super.dispose();
  }

  void _snack(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Select a full-body photograph from the device.
  Future<void> uploadPhoto() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (!mounted) return;

    if (result != null && result.files.single.bytes != null) {
      setState(() {
        photoBytes = result.files.single.bytes;
        showResults = false;
      });
    }
  }

  // Validate measurements and calculate the body shape.
  // Actual full-body photo validation will be handled by Tanvi's backend.
  Future<void> getPalette() async {
    // 1. Full-body photograph is compulsory.
    if (photoBytes == null) {
      _snack('Please upload your full-body photograph first.');
      return;
    }

    // 2. All six measurements are compulsory.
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
      _snack('Please enter all six measurements.');
      return;
    }

    // 3. Calculate body shape using measurements.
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
    // Pear: hips are wider than bust and shoulders.
    else if (hipValue > bustValue * 1.05 &&
        hipValue > shoulderValue * 1.05) {
      result = 'Pear';
    }
    // Inverted Triangle: shoulders or bust are wider than hips.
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
      savingProfile = true;
    });

    // Save the profile after calculating the result.
    await _saveToDb();

    if (!mounted) return;

    setState(() {
      savingProfile = false;
    });
  }

  // Image filename changes according to gender and body shape.
  String get bodyShapeImage {
    final genderPrefix = gender == 'Male' ? 'male' : 'female';
    final shapeName = bodyShape.toLowerCase().replaceAll(' ', '');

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
  Widget build(BuildContext context) {
    return ElanPageShell(
      title: 'Palette',
      sidebarIndex: 5,
      scrollable: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // FULL-BODY PHOTO UPLOAD SECTION.
                Center(
                  child: RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: 'Upload Your Full-Body Photo ',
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

                const SizedBox(height: 8),

                const Center(
                  child: Text(
                    'Stand straight and face the camera. Your complete body should be visible, from head to toe.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ),

                const SizedBox(height: 5),

                const Center(
                  child: Text(
                    'Use good lighting. Avoid filters, cropped photos and objects blocking your body.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.black54,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Rectangular preview suitable for a full-body photograph.
                Center(
                  child: GestureDetector(
                    onTap: uploadPhoto,
                    child: Container(
                      width: 180,
                      height: 240,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E2E2),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Appcolors.maroon.withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                      ),
                      child: photoBytes != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.memory(
                                photoBytes!,
                                fit: BoxFit.contain,
                              ),
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_a_photo_outlined,
                                  size: 48,
                                  color: Appcolors.maroon,
                                ),
                                SizedBox(height: 10),
                                Text(
                                  'Full-body photo',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Center(
                  child: ElevatedButton.icon(
                    onPressed: uploadPhoto,
                    icon: const Icon(Icons.upload),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Appcolors.button1,
                      foregroundColor: Colors.white,
                    ),
                    label: Text(
                      photoBytes == null ? 'Upload Photo' : 'Change Photo',
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // GENDER SELECTION.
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

                const SizedBox(height: 15),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceAround,
                    children: ['Female', 'Male'].map((value) {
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

                // MEASUREMENT FIELDS.
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final fieldWidth = (constraints.maxWidth - 24) / 3;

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

                // GET PALETTE BUTTON.
                Center(
                  child: ElevatedButton(
                    onPressed: savingProfile ? null : getPalette,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Appcolors.button1,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 35,
                        vertical: 12,
                      ),
                    ),
                    child: Text(
                      savingProfile ? 'Saving Profile...' : 'Get My Palette',
                    ),
                  ),
                ),

                // RESULTS APPEAR BELOW THE FORM.
                if (showResults) ...[
                  const SizedBox(height: 20),

                  // COLOUR PALETTE.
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

                  // BODY SHAPE RESULT CARD.
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final imageWidth = constraints.maxWidth * 0.36;

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // BODY SHAPE IMAGE.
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

                            // BODY SHAPE DETAILS.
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
    );
  }

  // Reusable measurement input field.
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
          fontSize: 15,
        ),
        filled: true,
        fillColor: const Color(0xFF8F7A7D),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 20,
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
