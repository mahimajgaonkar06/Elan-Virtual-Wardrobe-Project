
import 'package:flutter/foundation.dart';
import 'package:elan/models/clothing_item.dart';

class SavedLook {
  final List<ClothingItem> items;
  final String label;

  SavedLook({
    required List<ClothingItem> items,
    this.label = '',
  }) : items = List.unmodifiable(items);

  String get id {
    final ids = items.map((item) => item.id).toList()..sort();
    return ids.join('_');
  }
}

class SavedLooksStore extends ChangeNotifier {
  SavedLooksStore._();

  static final SavedLooksStore instance = SavedLooksStore._();

  final List<SavedLook> _items = [];

  bool askBeforeRemove = true;

  List<SavedLook> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;

  bool contains(String id) => _items.any((look) => look.id == id);

  void add(List<ClothingItem> items, {String label = ''}) {
    if (items.isEmpty) return;

    final look = SavedLook(items: items, label: label);

    if (contains(look.id)) return;

    _items.add(look);
    notifyListeners();
  }

  void remove(String id) {
    _items.removeWhere((look) => look.id == id);
    notifyListeners();
  }

  void toggle(List<ClothingItem> items, {String label = ''}) {
    final look = SavedLook(items: items, label: label);

    if (contains(look.id)) {
      remove(look.id);
    } else {
      add(items, label: label);
    }
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
