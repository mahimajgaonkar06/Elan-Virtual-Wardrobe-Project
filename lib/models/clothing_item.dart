
import 'dart:typed_data';

class ClothingItem {
  final String id;
  final Uint8List image;
  final String category;
  final String description;
  final String colour;
  final String pattern;
  final List<String> suitableFor;

  ClothingItem({
    required this.id,
    required this.image,
    required this.category,
    this.description = '',
    this.colour = '',
    this.pattern = 'Solid',
    this.suitableFor = const [],
  });

  ClothingItem copyWith({
    String? id,
    Uint8List? image,
    String? category,
    String? description,
    String? colour,
    String? pattern,
    List<String>? suitableFor,
  }) {
    return ClothingItem(
      id: id ?? this.id,
      image: image ?? this.image,
      category: category ?? this.category,
      description: description ?? this.description,
      colour: colour ?? this.colour,
      pattern: pattern ?? this.pattern,
      suitableFor: suitableFor ?? this.suitableFor,
    );
  }
}
