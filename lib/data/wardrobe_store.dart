
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:elan/models/clothing_item.dart';
import 'package:elan/supabase_client.dart';

class WardrobeStore extends ChangeNotifier {
  WardrobeStore._();

  // One shared store for the entire app.
  static final WardrobeStore instance = WardrobeStore._();

  static const String _bucket = 'wardrobe-images';

  // We are using image_url instead of image_path.
  static const String _imageColumn = 'image_url';

  final List<ClothingItem> _items = [];

  bool _loaded = false;
  bool _loading = false;
  Future<void>? _loadFuture;

  int _generation = 0;

  List<ClothingItem> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;
  bool get loading => _loading;
  bool get loaded => _loaded;

  // Loads wardrobe only once.
  Future<void> ensureLoaded() {
    if (_loaded) return Future.value();

    return _loadFuture ??= _load().whenComplete(() {
      _loadFuture = null;
    });
  }

  // Fetches clothes and downloads their images.
  Future<void> _load() async {
    final user = supabase.auth.currentUser;

    if (user == null) return;

    final currentGeneration = _generation;

    _loading = true;
    notifyListeners();

    try {
      final rows = await supabase
          .from('wardrobe_items')
          .select('id, category, description, image_url')
          .eq('user_id', user.id)
          .order('created_at', ascending: true);

      final fetchedItems = await Future.wait(
        rows.map<Future<ClothingItem?>>((row) async {
          try {
            final imagePath = row[_imageColumn] as String;

            final imageBytes = await supabase.storage
                .from(_bucket)
                .download(imagePath);

            return ClothingItem(
              id: row['id'].toString(),
              image: imageBytes,
              category: row['category'] as String,
              description: (row['description'] as String?) ?? '',
            );
          } catch (e) {
            debugPrint('Image download error: $e');
            return null;
          }
        }),
      );

      if (currentGeneration != _generation) return;

      _items
        ..clear()
        ..addAll(fetchedItems.whereType<ClothingItem>());

      _loaded = true;
    } catch (e) {
      debugPrint('Wardrobe loading error: $e');
    } finally {
      if (currentGeneration == _generation) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  // Uploads image and saves clothing details.
  Future<void> addItem(ClothingItem item) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in again.');
    }

    // Each user gets their own folder.
    final imagePath = '${user.id}/${item.id}';

    // First upload the actual image.
    await supabase.storage.from(_bucket).uploadBinary(
      imagePath,
      item.image,
      fileOptions: const FileOptions(upsert: true),
    );

    try {
      // Save the image path in image_url column.
      final row = await supabase
          .from('wardrobe_items')
          .insert({
            'user_id': user.id,
            'category': item.category,
            'description': item.description,
            'image_url': imagePath,
          })
          .select('id')
          .single();

      // Add item to the current wardrobe.
      _items.add(
        ClothingItem(
          id: row['id'].toString(),
          image: item.image,
          category: item.category,
          description: item.description,
        ),
      );

      _loaded = true;
      notifyListeners();
    } catch (e) {
      // If database insert fails, remove uploaded image.
      try {
        await supabase.storage
            .from(_bucket)
            .remove([imagePath]);
      } catch (deleteError) {
        debugPrint('Image rollback error: $deleteError');
      }

      debugPrint('Wardrobe save error: $e');
      rethrow;
    }
  }

  // Deletes database row and its Storage image.
  Future<void> removeItem(String id) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in again.');
    }

    final row = await supabase
        .from('wardrobe_items')
        .select('image_url')
        .eq('id', id)
        .eq('user_id', user.id)
        .maybeSingle();

    await supabase
        .from('wardrobe_items')
        .delete()
        .eq('id', id)
        .eq('user_id', user.id);

    if (row != null && row['image_url'] != null) {
      try {
        await supabase.storage
            .from(_bucket)
            .remove([row['image_url'] as String]);
      } catch (e) {
        debugPrint('Storage delete error: $e');
      }
    }

    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  // Clears local cache during logout or user changes.
  void clear() {
    _generation++;

    _items.clear();
    _loaded = false;
    _loading = false;
    _loadFuture = null;

    notifyListeners();
  }
}
