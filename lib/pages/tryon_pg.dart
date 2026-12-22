
import 'package:flutter/material.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/data/wardrobe_store.dart';
import 'package:elan/models/clothing_item.dart';
import 'package:elan/widgets/elan_page_shell.dart';
import 'rating_pg.dart';

// Saved outfit IDs (temporary until database integration).
final List<List<String>> savedLooks = [];

class TryOnEntryPage extends StatelessWidget {
  const TryOnEntryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: WardrobeStore.instance,
      builder: (context, child) {
        if (!WardrobeStore.instance.isEmpty) {
          return const TryOnPage();
        }

        return const ElanPageShell(
          title: 'Virtual Try On',
          sidebarIndex: 2,
          scrollable: false,
          child: Center(
            child: Text('Add items in Wardrobe to activate Try On'),
          ),
        );
      },
    );
  }
}

class TryOnPage extends StatefulWidget {
  const TryOnPage({super.key});

  @override
  State<TryOnPage> createState() => _TryOnPageState();
}

class _TryOnPageState extends State<TryOnPage> {
  // One selected item per category.
  final Map<String, ClothingItem> worn = {};

  // Currently opened category panel.
  String? openPanel;

  // Available categories.
  final List<String> categories = [
    'Top',
    'Bottom',
    'Dress',
    'Jacket',
    'Footwear',
    'Bag',
    'Accessories',
  ];

  // Get wardrobe items for selected categories.
  List<ClothingItem> itemsOf(List<String> cats) {
    return WardrobeStore.instance.items
        .where((item) => cats.contains(item.category))
        .toList();
  }

  // Show messages.
  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  // Select or remove clothing.
  void select(ClothingItem item) {
    setState(() {
      if (worn[item.category]?.id == item.id) {
        worn.remove(item.category);
      } else {
        // A dress cannot be combined with separate top and bottom.
        if (item.category == 'Dress') {
          worn.remove('Top');
          worn.remove('Bottom');
        }

        if (item.category == 'Top' ||
            item.category == 'Bottom') {
          worn.remove('Dress');
        }

        worn[item.category] = item;
      }
    });
  }

  // Selected outfit thumbnails.
  Widget selectedOutfit() {
    if (worn.isEmpty) {
      return const Center(
        child: Text(
          'Select clothes to create your outfit',
          style: TextStyle(color: Colors.black54),
        ),
      );
    }

    return SingleChildScrollView(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final item in worn.values)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 100,
                  height: 105,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Appcolors.button2,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Appcolors.maroon,
                      width: 1.5,
                    ),
                  ),
                  child: Image.memory(
                    item.image,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  item.category,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // Main preview area.
  // Shows actual selected wardrobe images instead of fake demo looks.
  Widget model() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Appcolors.button2.withOpacity(0.35),
        borderRadius: BorderRadius.circular(16),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: worn.isEmpty
            ? const Center(
                key: ValueKey('empty'),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.checkroom,
                      size: 90,
                      color: Appcolors.maroon,
                    ),
                    SizedBox(height: 12),
                    Text('Your outfit will appear here'),
                  ],
                ),
              )
            : Center(
                key: ValueKey(
                  worn.values.map((item) => item.id).join(),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: selectedOutfit(),
                  ),
                ),
              ),
      ),
    );
  }

  // Individual clothing tile.
  Widget tile(ClothingItem item) {
    final selected = worn[item.category]?.id == item.id;

    return GestureDetector(
      onTap: () => select(item),
      child: Container(
        width: 82,
        height: 92,
        margin: const EdgeInsets.all(5),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Appcolors.button2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            width: 2,
            color: selected
                ? Appcolors.maroon
                : Colors.transparent,
          ),
        ),
        child: Image.memory(
          item.image,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  // Horizontal clothing carousel.
  Widget carousel(List<ClothingItem> items) {
    return SizedBox(
      height: 105,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final item in items) tile(item),
        ],
      ),
    );
  }

  // Side panel for additional categories.
  Widget sidePanel() {
    final panelItems = itemsOf([openPanel!]);

    return Container(
      width: 100,
      margin: const EdgeInsets.only(left: 8),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListView(
        children: [
          for (final item in panelItems) tile(item),
          if (panelItems.isEmpty)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                'No items found',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11),
              ),
            ),
        ],
      ),
    );
  }

  // Category button.
  Widget chip(String label, IconData icon, String category) {
    final active = openPanel == category;

    return ElevatedButton.icon(
      onPressed: () {
        setState(() {
          openPanel = active ? null : category;
        });
      },
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor:
            active ? Appcolors.maroon : Appcolors.button2,
        foregroundColor: Colors.white,
      ),
    );
  }

  // Save and rating buttons.
  Widget actions() {
    if (worn.isEmpty) {
      return const SizedBox(height: 40);
    }

    final style = ElevatedButton.styleFrom(
      backgroundColor: Appcolors.maroon,
      foregroundColor: Colors.white,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ElevatedButton(
          style: style,
          onPressed: () {
            final ids = worn.values.map((item) => item.id).toList();

            savedLooks.add(ids);

            message('Look saved successfully');
          },
          child: const Text('Save this Look'),
        ),
        ElevatedButton(
          style: style,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RatingPage(
                  lookImage: '',
                  items: worn.values.toList(),
                ),
              ),
            );
          },
          child: const Text('Get Rating'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild when wardrobe data changes.
    return AnimatedBuilder(
      animation: WardrobeStore.instance,
      builder: (context, child) {
        return ElanPageShell(
          title: 'Virtual Try On',
          sidebarIndex: 2,
          scrollable: false,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                carousel(itemsOf(['Top', 'Dress', 'Jacket'])),

                const Divider(height: 24),

                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    chip(
                      'Purse',
                      Icons.shopping_bag,
                      'Bag',
                    ),
                    chip(
                      'Jewellery',
                      Icons.diamond,
                      'Accessories',
                    ),
                    chip(
                      'Shoes',
                      Icons.ice_skating,
                      'Footwear',
                    ),
                  ],
                ),

                Expanded(
                  child: Row(
                    children: [
                      Expanded(child: model()),
                      if (openPanel != null) sidePanel(),
                    ],
                  ),
                ),

                carousel(itemsOf(['Bottom'])),

                const SizedBox(height: 12),

                actions(),
              ],
            ),
          ),
        );
      },
    );
  }
}
