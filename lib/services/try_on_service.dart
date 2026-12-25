import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class TryOnService {
  // Change this URL when the backend is deployed.
  static const String baseUrl = 'http://127.0.0.1:8000';

  static const String endpoint = '/try-on/generate';

  // Detect image format before sending it to FastAPI.
  String _getExtension(Uint8List bytes) {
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

    throw Exception('Unsupported image format. Use JPG, PNG or WEBP.');
  }

  // Send person, top and bottom images to the backend.
  Future<Map<String, dynamic>> generateTryOn({
    required Uint8List personImage,
    required Uint8List upperImage,
    required Uint8List lowerImage,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl$endpoint'),
      );

      request.files.addAll([
        http.MultipartFile.fromBytes(
          'person_image',
          personImage,
          filename: 'person.${_getExtension(personImage)}',
        ),
        http.MultipartFile.fromBytes(
          'upper_image',
          upperImage,
          filename: 'upper.${_getExtension(upperImage)}',
        ),
        http.MultipartFile.fromBytes(
          'lower_image',
          lowerImage,
          filename: 'lower.${_getExtension(lowerImage)}',
        ),
      ]);

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );

      final response = await http.Response.fromStream(streamedResponse);

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid response received from server.');
      }

      if (response.statusCode != 200) {
        throw Exception(
          decoded['message'] ??
              'Server error: ${response.statusCode}',
        );
      }

      return decoded;
    } catch (e) {
      throw Exception('Try-On failed: $e');
    }
  }
}