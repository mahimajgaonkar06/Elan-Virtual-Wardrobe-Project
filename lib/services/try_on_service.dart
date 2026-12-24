
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class TryOnService {
  // Change this when using an Android emulator or hosted server.
  static const String baseUrl = 'http://127.0.0.1:8000';

  // Tanvi's proposed endpoint. Confirm before final integration.
  static const String endpoint = '/try-on/generate';

  // Checks whether FastAPI is reachable.
  Future<bool> checkServer() async {
    try {
      final response = await http
          .get(Uri.parse(baseUrl))
          .timeout(const Duration(seconds: 5));

      return response.statusCode < 500;
    } catch (_) {
      return false;
    }
  }

  // API generation method will be completed once Tanvi confirms
  // the exact request fields and response format.
  Future<Uint8List> generateTryOn({
    required Uint8List personImage,
    Uint8List? upperImage,
    Uint8List? lowerImage,
    Uint8List? dressImage,
    Uint8List? shoeImage,
    Uint8List? bagImage,
  }) async {
    throw UnimplementedError(
      'Waiting for Tanvi to finalize the FastAPI endpoint contract.',
    );
  }
}
