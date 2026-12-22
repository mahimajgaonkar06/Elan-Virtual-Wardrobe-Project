import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:elan/models/clothing_item.dart';

/// Tanvi ke FastAPI se event-specific outfit combinations laata hai.
///
/// POST /generate-outfits
/// Request:
///   {
///     "event": "College",
///     "items": [
///       {"id": "uuid", "category": "Top", "description": "white shirt"},
///       ...
///     ]
///   }
/// Response (best outfit pehle, har outfit item ids ki list):
///   {"outfits": [["id1", "id2", "id3"], ["id4", "id5"], ...]}
class OutfitApi {
  // Deploy ke baad yahan live URL daalna.
  static const String baseUrl = 'http://localhost:8000';

  static Future<List<List<String>>> generate({
    required String event,
    required List<ClothingItem> items,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/generate-outfits'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'event': event,
            'items': items
                .map((item) => {
                      'id': item.id,
                      'category': item.category,
                      'description': item.description,
                    })
                .toList(),
          }),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw Exception('Server error (${response.statusCode})');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final outfits = (data['outfits'] as List?) ?? [];

    return outfits
        .map<List<String>>(
          (combo) => (combo as List).map((id) => id.toString()).toList(),
        )
        .toList();
  }
}