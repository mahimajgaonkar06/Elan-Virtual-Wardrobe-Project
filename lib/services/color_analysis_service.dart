
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:elan/supabase_client.dart';

class ColorAnalysisService {
  // Change this URL if your backend runs on another device.
  static const String baseUrl = 'http://127.0.0.1:8000';

  // Send the face photo to FastAPI.
  Future<Map<String, dynamic>> analyzeColor(Uint8List imageBytes) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/color-analysis/analyze'),
    );

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        imageBytes,
        filename: 'profile_selfie.jpg',
      ),
    );

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 90),
    );

    final response = await http.Response.fromStream(streamedResponse);

    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      throw Exception(
        data['detail']?.toString() ?? 'Colour analysis failed.',
      );
    }

    if (data['success'] != true || data['palette'] == null) {
      throw Exception('The server returned an invalid analysis result.');
    }

    return data;
  }

  // Save the API result for the logged-in user.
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

  // Retrieve the previously saved result.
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

  // Remove saved analysis when the face photo is replaced or deleted.
  Future<void> deleteSavedAnalysis() async {
    final user = supabase.auth.currentUser;

    if (user == null) return;

    await supabase
        .from('color_analysis')
        .delete()
        .eq('user_id', user.id);
  }
}
