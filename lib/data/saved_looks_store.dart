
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

  List<SavedLook> get items => List.unmodifiable(_items);

  bool askBeforeRemove = true;

  bool contains(List<ClothingItem> outfit) {
    final ids = outfit.map((item) => item.id).toSet();

    return _items.any((look) {
      final savedIds = look.items.map((item) => item.id).toSet();

      return savedIds.length == ids.length &&
          savedIds.containsAll(ids);
    });
  }

  void add(SavedLook look) {
    if (contains(look.items)) return;

    _items.add(look);
    notifyListeners();
  }

  void remove(String id) {
    _items.removeWhere((look) => look.id == id);
    notifyListeners();
  }

  void toggle(
    List<ClothingItem> outfit, {
    String label = 'Planner',
  }) {
    final existing = _items.where(
      (look) => look.id == _createId(outfit),
    );

    if (existing.isNotEmpty) {
      remove(existing.first.id);
    } else {
      add(SavedLook(items: outfit, label: label));
    }
  }

  String _createId(List<ClothingItem> outfit) {
    final ids = outfit.map((item) => item.id).toList()..sort();
    return ids.join('_');
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
