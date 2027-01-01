
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:elan/models/clothing_item.dart';

class FashionApi {
  static const String baseUrl = 'http://127.0.0.1:8000';

  // Only allow clothes tagged for the exact selected occasion.
  static bool _matchesOccasion(
    ClothingItem item,
    String occasion,
  ) {
    return item.suitableFor.any(
      (value) =>
          value.trim().toLowerCase() ==
          occasion.trim().toLowerCase(),
    );
  }

  static Future<List<Map<String, dynamic>>> recommend({
    required List<ClothingItem> wardrobe,
    required String occasion,
    String palette = '',
    String bodyShape = '',
  }) async {
    final eligibleWardrobe = wardrobe
        .where((item) => _matchesOccasion(item, occasion))
        .toList();

    if (eligibleWardrobe.isEmpty) {
      return [];
    }

    final response = await http.post(
      Uri.parse('$baseUrl/fashion/recommend'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'occasion': occasion,
        'palette': palette,
        'body_shape': bodyShape,
        'limit': 5,
        'wardrobe': eligibleWardrobe.map((item) {
          return {
            'id': item.id,
            'category': item.category,
            'colour': item.colour,
            'pattern': item.pattern,
            'suitable_for': item.suitableFor,
          };
        }).toList(),
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Recommendation failed: ${response.statusCode} ${response.body}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    return List<Map<String, dynamic>>.from(
      data['recommendations'] ?? [],
    );
  }
}
