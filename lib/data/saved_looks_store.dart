import 'package:flutter/foundation.dart';

class SavedLook {
  final String imagePath; // unique id bhi yahi hai
  final String label; // e.g. "06-December"
  const SavedLook({required this.imagePath, this.label = ''});
}

// Poori app mai saved looks ka ek hi store (WardrobeStore jaisa)
class SavedLooksStore extends ChangeNotifier {
  SavedLooksStore._();
  static final SavedLooksStore instance = SavedLooksStore._();

  final List<SavedLook> _items = [];

  // "Don't ask again" checkbox ka status
  bool askBeforeRemove = true;

  List<SavedLook> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;

  bool contains(String imagePath) =>
      _items.any((e) => e.imagePath == imagePath);

  void add(String imagePath, {String label = ''}) {
    if (contains(imagePath)) return;
    _items.add(SavedLook(imagePath: imagePath, label: label));
    notifyListeners();
  }

  void remove(String imagePath) {
    _items.removeWhere((e) => e.imagePath == imagePath);
    notifyListeners();
  }

  // Planner ka heart button: saved hai to hata do, nahi to add
  void toggle(String imagePath, {String label = ''}) {
    contains(imagePath) ? remove(imagePath) : add(imagePath, label: label);
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}