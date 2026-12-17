
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';

import '../data/wardrobe_store.dart';
import '../models/clothing_item.dart';
import '../widgets/wardrobe_sidebar.dart';
import 'add_item_page.dart';


// ENTRY PAGE:
// This page decides where the user should go when
// they open Wardrobe from the sidebar.
class WardrobeEntryPage extends StatelessWidget {
  const WardrobeEntryPage({super.key});

  @override
  Widget build(BuildContext context) {

    // AnimatedBuilder listens for changes in saved items.
    return AnimatedBuilder(
      animation: WardrobeStore.instance,

      builder: (context, child) {

        // If there are no saved clothes, show Add Item.
        if (WardrobeStore.instance.isEmpty) {
          return const AddItemPage();
        }

        // Otherwise, display the actual wardrobe.
        return const WardrobePage();
      },
    );
  }
}

// ACTUAL WARDROBE PAGE.
class WardrobePage extends StatefulWidget {
  const WardrobePage({super.key});

  @override
  State<WardrobePage> createState() => _WardrobePageState();
}

class _WardrobePageState extends State<WardrobePage> {

  // Stores the currently selected category tab.
  // Default category is All.
  String selectedCategory = 'All';

  // Categories displayed above the clothing grid.
  final List<String> categories = [
    'All',
    'Tops',
    'Bottoms',
    'Dresses',
    'Jackets',
    'Footwear',
    'Bags',
    'Accessories',
  ];

  // Connects the tab names with the categories
  // stored in ClothingItem.
  final Map<String, String> categoryMap = {
    'Tops': 'Top',
    'Bottoms': 'Bottom',
    'Dresses': 'Dress',
    'Jackets': 'Jacket',
    'Footwear': 'Footwear',
    'Bags': 'Bag',
    'Accessories': 'Accessories',
  };

  // FUNCTION 1: FILTER CLOTHES.
  // Returns true when an item belongs to the selected category.
  bool matchesCategory(ClothingItem item) {

    // All displays every saved item.
    if (selectedCategory == 'All') {
      return true;
    }

    // Match the selected tab with the saved category.
    return item.category == categoryMap[selectedCategory];
  }

  // FUNCTION 2: CATEGORY TAB.
  // Creates the selectable category buttons.
  Widget categoryTab(String category) {

    // Checks whether the current tab is selected.
    final bool isSelected = selectedCategory == category;

    return GestureDetector(
      onTap: () {

        // Updates the selected tab.
        setState(() {
          selectedCategory = category;
        });
      },

      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 7,
        ),

        decoration: BoxDecoration(
          color: isSelected
              ? Appcolors.maroon
              : Colors.transparent,

          borderRadius: BorderRadius.circular(20),
        ),

        child: Text(
          category,

          style: TextStyle(
            fontFamily: 'Gelasio',
            fontSize: 12,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // FUNCTION 3: CLOTHING CARD.
  // Displays the actual image uploaded by the user.
  Widget clothingCard(ClothingItem item) {

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF99857D),
        borderRadius: BorderRadius.circular(11),
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),

        child: Padding(
          padding: const EdgeInsets.all(8),

          // Image.memory displays the saved image bytes.
          child: Image.memory(
            item.image,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Appcolors.beige,

      body: Row(
        children: [

          // Common sidebar.
          const WardrobeSidebar(),

          // Main wardrobe content.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // HEADER SECTION.
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    20, 15, 20, 10,
                  ),

                  child: Row(
                    children: [

                      const Text(
                        'My Wardrobe',

                        style: TextStyle(
                          fontFamily: 'Gelasio',
                          fontSize: 23,
                        ),
                      ),

                      const Spacer(),

                      // Opens Add Item page.
                      ElevatedButton(
                        onPressed: () {
                          context.go('/add-item');
                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Appcolors.maroon,
                          foregroundColor: Colors.white,
                        ),

                        child: const Text('+ Add Item'),
                      ),
                    ],
                  ),
                ),

                // CATEGORY FILTER SECTION.
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,

                  child: Row(
                    children: categories.map((category) {

                      return categoryTab(category);

                    }).toList(),
                  ),
                ),

                const Divider(color: Colors.white),

                // CLOTHING GRID.
                // AnimatedBuilder refreshes the grid whenever
                // a new item is saved to WardrobeStore.
                Expanded(
                  child: AnimatedBuilder(
                    animation: WardrobeStore.instance,

                    builder: (context, child) {

                      // Get saved items and apply category filter.
                      final List<ClothingItem> filteredItems =
                          WardrobeStore.instance.items
                              .where(matchesCategory)
                              .toList();

                      // Show this message when the selected
                      // category has no saved items.
                      if (filteredItems.isEmpty) {

                        return const Center(
                          child: Text(
                            'No items in this category.',

                            style: TextStyle(
                              fontFamily: 'Gelasio',
                              fontSize: 18,
                              color: Appcolors.maroon,
                            ),
                          ),
                        );
                      }

                      // Responsive grid.
                      return LayoutBuilder(
                        builder: (context, constraints) {

                          // Calculates the number of columns
                          // according to available screen width.
                          final int columns =
                              (constraints.maxWidth / 130)
                                  .floor()
                                  .clamp(1, 6);

                          return GridView.builder(

                            padding: const EdgeInsets.all(15),

                            // Controls the grid layout.
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              crossAxisSpacing: 15,
                              mainAxisSpacing: 15,
                              childAspectRatio: 0.85,
                            ),

                            // Important:
                            // Only the actual saved items are counted.
                            itemCount: filteredItems.length,

                            // Creates one card for each saved item.
                            itemBuilder: (context, index) {

                              return clothingCard(
                                filteredItems[index],
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}