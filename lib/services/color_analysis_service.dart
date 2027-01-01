
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:elan/supabase_client.dart';

class ColorAnalysisService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  // Detect the actual image format from its bytes.
  Map<String, String> _detectImageType(Uint8List bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return {'extension': 'jpg', 'mime': 'image/jpeg'};
    }

    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return {'extension': 'png', 'mime': 'image/png'};
    }

    if (bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      return {'extension': 'webp', 'mime': 'image/webp'};
    }

    throw Exception('Unsupported image format. Please upload JPG, PNG or WEBP.');
  }

  // Upload the image to FastAPI and receive the palette.
  Future<Map<String, dynamic>> analyzeColor(Uint8List imageBytes) async {
    if (imageBytes.isEmpty) {
      throw Exception('Selected image is empty.');
    }

    final imageType = _detectImageType(imageBytes);

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/color-analysis/analyze'),
    );

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        imageBytes,
        filename: 'profile_selfie.${imageType['extension']}',
        contentType: MediaType.parse(imageType['mime']!),
      ),
    );

    try {
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 120),
      );

      final response = await http.Response.fromStream(streamedResponse);

      Map<String, dynamic> data;

      try {
        data = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (_) {
        throw Exception(
          'Invalid response from server. Status: ${response.statusCode}',
        );
      }

      if (response.statusCode != 200) {
        throw Exception(
          data['detail']?.toString() ??
              'Colour analysis failed. Status: ${response.statusCode}',
        );
      }

      if (data['success'] != true || data['palette'] == null) {
        throw Exception('The server returned an invalid analysis result.');
      }

      return data;
    } catch (error) {
      if (error is Exception) rethrow;
      throw Exception('Could not connect to the analysis server: $error');
    }
  }

  // Save the result for the logged-in user.
  Future<void> saveAnalysis(Map<String, dynamic> data) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    final analysis = Map<String, dynamic>.from(data['analysis']);
    final palette = Map<String, dynamic>.from(data['palette']);

    await supabase.from('color_analysis').upsert({
      'user_id': user.id,
      'skin_depth': analysis['skin_depth'],
      'undertone': analysis['undertone'],
      'palette_name': palette['palette_name'],
      'characteristics': palette['characteristics'],
      'recommended_colors': palette['recommended_colors'],
      'avoid_colors': palette['avoid_colors'],
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'user_id');
  }

  // Retrieve the saved result.
  Future<Map<String, dynamic>?> getSavedAnalysis() async {
    final user = supabase.auth.currentUser;

    if (user == null) return null;

    final result = await supabase
        .from('color_analysis')
        .select()
        .eq('user_id', user.id)
        .maybeSingle();

    if (result == null) return null;

    return {
      'success': true,
      'analysis': {
        'skin_depth': result['skin_depth'],
        'undertone': result['undertone'],
      },
      'palette': {
        'skin_depth': result['skin_depth'],
        'undertone': result['undertone'],
        'palette_name': result['palette_name'],
        'characteristics': result['characteristics'],
        'recommended_colors': result['recommended_colors'],
        'avoid_colors': result['avoid_colors'],
      },
    };
  }

  // Delete saved analysis when the photo changes.
  Future<void> deleteSavedAnalysis() async {
    final user = supabase.auth.currentUser;

    if (user == null) return;

    await supabase
        .from('color_analysis')
        .delete()
        .eq('user_id', user.id);
  }
}
