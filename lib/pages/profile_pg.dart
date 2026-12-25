
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';

import 'package:elan/theme/app_colors.dart';
import 'package:elan/widgets/elan_page_shell.dart';
import 'package:elan/data/profile_store.dart';
import 'package:elan/supabase_client.dart';
import 'package:elan/services/color_analysis_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileStore _store = ProfileStore.instance;
  final ColorAnalysisService _colorService = ColorAnalysisService();

  Uint8List? photoBytes;

  String gender = 'Female';
  String bodyShape = '';

  bool showResults = false;
  bool savingProfile = false;
  bool photoLoading = true;
  bool photoSaving = false;
  bool analyzingColor = false;

  // These colours are replaced by the actual API result after analysis.
  List<Color> palette = const [
    Color(0xFF4B0710),
    Color(0xFF6D4738),
    Color(0xFF585F86),
    Color(0xFF0B4B60),
    Color(0xFFC4A2C1),
    Color(0xFF352B21),
    Color(0xFF383838),
    Color(0xFF174827),
  ];

  final height = TextEditingController();
  final weight = TextEditingController();
  final waist = TextEditingController();
  final bust = TextEditingController();
  final shoulder = TextEditingController();
  final hip = TextEditingController();

  // Supabase storage bucket.
  static const String photoBucket = 'profile_photos';

  @override
  void initState() {
    super.initState();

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

    if (_store.loaded) {
      photoLoading = false;
    } else {
      _loadFromDb();
    }
  }

  String _fmt(dynamic value) {
    if (value == null) return '';

    if (value is num) {
      return value == value.truncate()
          ? value.truncate().toString()
          : value.toString();
    }

    return value.toString();
  }

  // Load profile details and saved face photo.
  Future<void> _loadFromDb() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      if (mounted) setState(() => photoLoading = false);
      return;
    }

    try {
      final row = await supabase
          .from('profiles')
          .select(
            'gender, height, weight, waist, bust, shoulder, hip, body_shape',
          )
          .eq('user_id', user.id)
          .maybeSingle();

      Uint8List? photo;

      try {
        photo = await supabase.storage
            .from(photoBucket)
            .download('${user.id}/face.jpg');
      } catch (_) {
        photo = null;
      }

      if (!mounted) return;

      _store.loaded = true;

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

        photoBytes = photo;
        photoLoading = false;
        _store.photoBytes = photo;
      });

      _updateStore();
    } catch (e) {
      if (!mounted) return;

      setState(() => photoLoading = false);
      _snack('Profile loading error: $e');
    }
  }

  // Keep local profile cache updated.
  void _updateStore() {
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
  }

  // Convert backend hex colours into Flutter Color objects.
  List<Color> _getColorsFromAnalysis(Map<String, dynamic> data) {
    final paletteData =
        data['palette'] as Map<String, dynamic>;

    final colors =
        paletteData['recommended_colors'] as List<dynamic>;

    return colors.map((item) {
      final hex = item['hex'].toString().replaceAll('#', '');

      return Color(
        int.parse('FF$hex', radix: 16),
      );
    }).toList();
  }

  // Detect image type.
  String _getImageExtension(Uint8List bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'jpg';
    }

    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'png';
    }

    if (bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      return 'webp';
    }

    throw Exception('Please select a valid JPG, PNG or WEBP image.');
  }

  String _getContentType(String extension) {
    switch (extension) {
      case 'jpg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        throw Exception('Unsupported image format.');
    }
  }

  // Upload face photo to Supabase Storage.
  Future<void> _uploadPhotoToDb(Uint8List bytes) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    final extension = _getImageExtension(bytes);

    await supabase.storage.from(photoBucket).uploadBinary(
      '${user.id}/face.jpg',
      bytes,
      fileOptions: FileOptions(
        upsert: true,
        contentType: _getContentType(extension),
      ),
    );
  }

  // Pick and save face photo.
  Future<void> uploadPhoto() async {
    if (photoSaving) return;

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );

      if (result == null || result.files.single.bytes == null) return;

      final bytes = result.files.single.bytes!;

      _getImageExtension(bytes);

      if (!mounted) return;

      setState(() => photoSaving = true);

      await _uploadPhotoToDb(bytes);

      // New photo means the previous colour analysis is outdated.
      await _colorService.deleteSavedAnalysis();

      if (!mounted) return;

      setState(() {
        photoBytes = bytes;
        showResults = false;
        photoSaving = false;
      });

      _updateStore();

      _snack('Face photo saved successfully!');
    } catch (e) {
      if (!mounted) return;

      setState(() => photoSaving = false);
      _snack('Photo upload failed: $e');
    }
  }

  // Delete face photo.
  Future<void> deletePhoto() async {
    if (photoSaving || photoBytes == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Face Photo?'),
        content: const Text(
          'Are you sure you want to delete your saved face photo?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Please log in first.');
      }

      setState(() => photoSaving = true);

      await supabase.storage
          .from(photoBucket)
          .remove(['${user.id}/face.jpg']);

      // Remove the saved analysis as well.
      await _colorService.deleteSavedAnalysis();

      if (!mounted) return;

      setState(() {
        photoBytes = null;
        showResults = false;
        photoSaving = false;
      });

      _updateStore();

      _snack('Face photo deleted successfully.');
    } catch (e) {
      if (!mounted) return;

      setState(() => photoSaving = false);
      _snack('Could not delete photo: $e');
    }
  }

  // Save profile details. Creates a row if one doesn't exist.
  Future<void> _saveToDb() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    await supabase.from('profiles').upsert(
      {
        'user_id': user.id,
        'gender': gender,
        'height': double.tryParse(height.text),
        'weight': double.tryParse(weight.text),
        'waist': double.tryParse(waist.text),
        'bust': double.tryParse(bust.text),
        'shoulder': double.tryParse(shoulder.text),
        'hip': double.tryParse(hip.text),
        'body_shape': bodyShape,
      },
      onConflict: 'user_id',
    );

    _store.loaded = true;
  }

  @override
  void dispose() {
    _updateStore();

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

  // Calculate body shape, call colour analysis API and open Palette page.
  Future<void> getPalette() async {
    if (savingProfile) return;

    if (photoBytes == null) {
      _snack('Please upload your face photograph first.');
      return;
    }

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

    // Calculate body shape using the existing measurement logic.
    String result;

    final largest = [
      bustValue,
      shoulderValue,
      hipValue,
    ].reduce((a, b) => a > b ? a : b);

    final waistRatio = waistValue / largest;

    if ((bustValue - hipValue).abs() / largest <= 0.05 &&
        waistRatio <= 0.75) {
      result = 'Hourglass';
    } else if (hipValue > bustValue * 1.05 &&
        hipValue > shoulderValue * 1.05) {
      result = 'Pear';
    } else if (shoulderValue > hipValue * 1.05 ||
        bustValue > hipValue * 1.05) {
      result = 'Inverted Triangle';
    } else {
      result = 'Rectangle';
    }

    setState(() {
      bodyShape = result;
      savingProfile = true;
      analyzingColor = true;
    });

    try {
      // Save body measurements and body shape first.
      await _saveToDb();

      // Check whether colour analysis is already saved in Supabase.
      Map<String, dynamic>? analysisData =
          await _colorService.getSavedAnalysis();

      // If no saved result exists, call the FastAPI endpoint.
      if (analysisData == null) {
        analysisData = await _colorService.analyzeColor(photoBytes!);

        // Save the new result for future use.
        await _colorService.saveAnalysis(analysisData);
      }

      // Convert backend hex codes into Flutter colours.
      final generatedColors = _getColorsFromAnalysis(analysisData);

      if (generatedColors.isEmpty) {
        throw Exception('No recommended colours were returned.');
      }

      if (!mounted) return;

      setState(() {
        palette = generatedColors;
        showResults = true;
      });

      _updateStore();

      _snack('Profile and colour analysis completed!');

      // Pass the generated colours to the existing Palette page.
      context.go(
        '/palette',
        extra: {
          'gender': gender,
          'bodyShape': bodyShape,
          'palette': generatedColors,
        },
      );
    } catch (e) {
      if (!mounted) return;

      _snack('Could not complete analysis: $e');
    } finally {
      if (mounted) {
        setState(() {
          savingProfile = false;
          analyzingColor = false;
        });
      }
    }
  }

  String get bodyShapeImage {
    final genderPrefix = gender == 'Male' ? 'male' : 'female';
    final shapeName = bodyShape.toLowerCase().replaceAll(' ', '');

    return 'assets/images/${genderPrefix}_$shapeName.png';
  }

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

  // Photo controls.
  Widget _photoManagementButtons() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: [
        ElevatedButton.icon(
          onPressed: photoSaving ? null : uploadPhoto,
          icon: Icon(
            photoBytes == null ? Icons.upload : Icons.edit_outlined,
            size: 18,
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Appcolors.button1,
            foregroundColor: Colors.white,
          ),
          label: Text(
            photoBytes == null ? 'Upload Face Photo' : 'Replace Photo',
          ),
        ),
        if (photoBytes != null)
          OutlinedButton.icon(
            onPressed: photoSaving ? null : deletePhoto,
            icon: const Icon(Icons.delete_outline, size: 18),
            style: OutlinedButton.styleFrom(
              foregroundColor: Appcolors.maroon,
              side: const BorderSide(color: Appcolors.maroon),
            ),
            label: const Text('Delete Photo'),
          ),
      ],
    );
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
                Center(
                  child: RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: 'Upload Your Face Photo ',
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
                    'Face the camera directly. Keep your head straight and make sure your face is clearly visible.',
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
                    'Use good lighting. Avoid tilted photos, filters, shadows and objects covering your face.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.black54,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Face photo preview.
                Center(
                  child: GestureDetector(
                    onTap: photoSaving ? null : uploadPhoto,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E2E2),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Appcolors.maroon.withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                      ),
                      child: photoLoading
                          ? const Center(
                              child: CircularProgressIndicator(),
                            )
                          : photoBytes != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.memory(
                                    photoBytes!,
                                    fit: BoxFit.cover,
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
                                      'Face photo',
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

                if (photoSaving)
                  const Center(child: CircularProgressIndicator())
                else
                  _photoManagementButtons(),

                const SizedBox(height: 24),

                // Gender selection.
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
                              _updateStore();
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

                // Measurement fields.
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
                      analyzingColor
                          ? 'Analysing Your Colours...'
                          : savingProfile
                              ? 'Saving Profile...'
                              : 'Get My Palette',
                    ),
                  ),
                ),

                // Results.
                if (showResults) ...[
                  const SizedBox(height: 20),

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

  // Reusable measurement field.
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
