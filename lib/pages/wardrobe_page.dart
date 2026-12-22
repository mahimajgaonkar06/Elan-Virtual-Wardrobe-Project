
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:elan/data/wardrobe_store.dart';
import 'package:elan/models/clothing_item.dart';
import 'package:elan/widgets/elan_page_shell.dart';
import 'package:elan/widgets/wardrobe_view.dart';

class WardrobePage extends StatefulWidget {
  const WardrobePage({super.key});

  @override
  State<WardrobePage> createState() => _WardrobePageState();
}

class _WardrobePageState extends State<WardrobePage> {
  final WardrobeStore store = WardrobeStore.instance;

  // Élan colours.
  static const Color maroon = Color(0xFF641E2B);
  static const Color beige = Color(0xFFF5EFE6);
  static const Color darkText = Color(0xFF302526);

  @override
  void initState() {
    super.initState();

    // Load saved clothes when the page opens.
    store.ensureLoaded();
  }

  // Opens the Add Item page.
  void openAddItem() {
    context.go('/add-item');
  }

  // Deletes an item after confirmation.
  Future<void> deleteItem(ClothingItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: beige,
          title: const Text('Remove Item?'),
          content: const Text(
            'Are you sure you want to remove this item from your wardrobe?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Remove',
                style: TextStyle(color: maroon),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await store.removeItem(item.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item removed from wardrobe.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not remove item: $e')),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return ElanPageShell(
      title: 'My Wardrobe',
      sidebarIndex: 1,
      scrollable: false,
      child: WardrobeView(onAddItem: openAddItem),
    );
  }
  // UI shown when the user has not added any clothes.
  Widget _buildEmptyWardrobe() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.checkroom_outlined,
              size: 95,
              color: maroon,
            ),

            const SizedBox(height: 25),

            const Text(
              'Your wardrobe is empty',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Gelasio',
                fontSize: 25,
                fontWeight: FontWeight.w600,
                color: darkText,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Start building your virtual wardrobe by adding your clothes.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: darkText,
              ),
            ),

            const SizedBox(height: 28),

            ElevatedButton(
              onPressed: openAddItem,
              style: ElevatedButton.styleFrom(
                backgroundColor: maroon,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 35,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Add Item',
                style: TextStyle(fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Displays all the clothes saved by the user.
  Widget _buildWardrobeGrid(List<ClothingItem> items) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;

        final crossAxisCount = screenWidth >= 1000
            ? 4
            : screenWidth >= 650
                ? 3
                : 2;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'All Wardrobe',
                style: TextStyle(
                  fontFamily: 'Gelasio',
                  fontSize: 23,
                  fontWeight: FontWeight.w600,
                  color: darkText,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                '${items.length} ${items.length == 1 ? 'item' : 'items'} in your wardrobe',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 22),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 18,
                  mainAxisSpacing: 20,
                  childAspectRatio: 0.72,
                ),
                itemBuilder: (context, index) {
                  final item = items[index];

                  return _buildClothingCard(item);
                },
              ),

              const SizedBox(height: 25),

              Center(
                child: OutlinedButton.icon(
                  onPressed: openAddItem,
                  icon: const Icon(Icons.add),
                  label: const Text('Add More Items'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: maroon,
                    side: const BorderSide(color: maroon),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 25,
                      vertical: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Individual clothing card.
  Widget _buildClothingCard(ClothingItem item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.memory(
                  item.image,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: 40,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),

                Positioned(
                  top: 7,
                  right: 7,
                  child: Material(
                    color: Colors.white.withOpacity(0.9),
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: () => deleteItem(item),
                      tooltip: 'Remove item',
                      icon: const Icon(
                        Icons.delete_outline,
                        color: maroon,
                        size: 21,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: darkText,
                  ),
                ),

                if (item.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
