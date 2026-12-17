
import 'package:flutter/material.dart';
import '../models/clothing_item.dart';


// ChangeNotifier allows other pages to know
// whenever the wardrobe list changes.
class WardrobeStore extends ChangeNotifier {

  // Private constructor prevents creating multiple stores.
  WardrobeStore._();

  // One shared instance is used throughout the application.
  static final WardrobeStore instance = WardrobeStore._();

  // This list contains all clothes saved by the user.
  final List<ClothingItem> _items = [];

  // Other pages can read the list but cannot directly modify it.
  List<ClothingItem> get items => List.unmodifiable(_items);

  // Checks whether the wardrobe has any saved clothes.
  bool get isEmpty => _items.isEmpty;

  // Adds a new clothing item to the wardrobe.
  void addItem(ClothingItem item) {
    _items.add(item);

    // Notifies all listening widgets to refresh their UI.
    notifyListeners();
  }

  // Removes a clothing item using its unique ID.
  void removeItem(String id) {
    _items.removeWhere((item) => item.id == id);

    // Refreshes the UI after removing an item.
    notifyListeners();
  }
}
