import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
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
  // Tanvi ke FastAPI ka base URL. Deploy ke baad yahan live URL daalna.
  static const String apiBaseUrl = 'http://localhost:8000';

  final ProfileStore _store = ProfileStore.instance;

  Uint8List? photoBytes;

  String gender = 'Female';
  String bodyShape = '';
  bool showResults = false;
  bool checkingFace = false;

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
    // Tab switch ke baad wapas aane pe pichla data restore karo.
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

    // Naya login / app restart: Supabase se saved profile laao.
    if (!_store.loaded) {
      _loadFromDb();
    }
  }

  String _fmt(dynamic v) {
    if (v == null) return '';
    final n = v as num;
    return n == n.truncate() ? n.truncate().toString() : n.toString();
  }

  // Supabase se saved profile (data + photo) load karo.
  Future<void> _loadFromDb() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final row = await supabase
          .from('profiles')
          .select(
              'gender, height, weight, waist, bust, shoulder, hip, body_shape')
          .eq('id', user.id)
          .maybeSingle();

      Uint8List? photo;
      try {
        photo = await supabase.storage
            .from('profile-photos')
            .download('${user.id}/face.jpg');
      } catch (_) {
        // Photo abhi tak upload nahi hui, ignore.
      }

      if (!mounted) return;
      _store.loaded = true;

      if (row == null && photo == null) return;

      setState(() {
        if (row != null) {
          final g = row['gender'];
          if (g == 'Female' || g == 'Male') gender = g;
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
        if (photo != null) photoBytes = photo;
      });
    } catch (_) {
      // Load fail hua to khali form dikhega, app crash nahi hoga.
    }
  }

  // Get Palette ke baad profile Supabase me save karo.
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
    // Page band hone se pehle data store me save karo.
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

  // Upload profile photo.
  Future<void> uploadPhoto() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result != null && result.files.single.bytes != null) {
      setState(() {
        photoBytes = result.files.single.bytes;
        // Nayi photo aayi to purana result hata do, dobara check hoga.
        showResults = false;
      });
    }
  }

  // Tanvi ke API se check: seedha chehra hai ya nahi.
  Future<bool> _checkFace() async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$apiBaseUrl/validate-face'),
      )..files.add(
          http.MultipartFile.fromBytes(
            'file',
            photoBytes!,
            filename: 'face.jpg',
          ),
        );

      final response = await http.Response.fromStream(await request.send());

      if (response.statusCode != 200) {
        _snack('Photo check failed. Please try again.');
        return false;
      }

      final data = jsonDecode(response.body);

      if (data['ok'] == true) return true;

      _snack(
        (data['reason'] ?? 'Please upload a clear straight face photo.')
            .toString(),
      );
      return false;
    } catch (_) {
      _snack('Could not verify your photo. Please try again.');
      return false;
    }
  }

  // Validate, check face, then calculate one of the four body shapes.
  Future<void> getPalette() async {
    // 1. Photo compulsory
    if (photoBytes == null) {
      _snack('Please add your straight face photo first.');
      return;
    }

    // 2. Measurements compulsory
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

    // 3. Straight face detection (Tanvi ka API)
    setState(() => checkingFace = true);
    final faceOk = await _checkFace();
    if (!mounted) return;
    setState(() => checkingFace = false);
    if (!faceOk) return;

    // 4. Body shape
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

    // Supabase me save, taaki logout / app band hone ke baad bhi data rahe.
    await _saveToDb();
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
    // Sidebar + title bar + divider ElanPageShell deta hai (Profile = 5)
    return ElanPageShell(
      title: 'Palette',
      sidebarIndex: 5,
      scrollable: false, // shell ka 680px limit nahi chahiye, apna scroll
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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

                const SizedBox(height: 6),

                const Center(
                  child: Text(
                    'Look straight at the camera. No tilt, sunglasses or filters.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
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
                    child: Text(photoBytes == null ? 'Add' : 'Change'),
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

                // MEASUREMENT FIELDS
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

                // GET PALETTE BUTTON
                Center(
                  child: ElevatedButton(
                    onPressed: checkingFace ? null : getPalette,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Appcolors.button1,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 35,
                        vertical: 12,
                      ),
                    ),
                    child: Text(
                      checkingFace ? 'Checking photo...' : 'Get My Palette',
                    ),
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
                        final imageWidth = constraints.maxWidth * 0.36;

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