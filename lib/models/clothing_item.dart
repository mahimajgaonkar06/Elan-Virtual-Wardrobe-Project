
import 'dart:typed_data';

// Represents one clothing item in the wardrobe.
class ClothingItem {
  final String id;
  final Uint8List image;
  final String category;
  final String description;

  // Occasions saved for this clothing item.
  final List<String> suitableFor;

  ClothingItem({
    required this.id,
    required this.image,
    required this.category,
    required this.description,
    this.suitableFor = const [],
  });
}
