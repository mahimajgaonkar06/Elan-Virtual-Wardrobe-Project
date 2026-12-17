
import 'dart:typed_data';

// This class represents ONE clothing item in the wardrobe.
class ClothingItem {
  // Unique ID helps identify individual clothes.
  final String id;

  // Stores the uploaded image as bytes.
  final Uint8List image;

  // Stores the selected clothing category.
  final String category;

  // Stores the selected color.
  // final String color;

  // Stores the optional description.
  final String description;

  // Constructor: all required information is passed
  // whenever a new ClothingItem object is created.
  ClothingItem({
    required this.id,
    required this.image,
    required this.category,
    // required this.color,
    required this.description,
  });
}
