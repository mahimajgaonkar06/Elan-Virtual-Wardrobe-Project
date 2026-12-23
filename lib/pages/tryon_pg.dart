
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

// import 'package:elan/theme/app_colors.dart';
import 'package:elan/data/wardrobe_store.dart';
import 'package:elan/models/clothing_item.dart';
import 'package:elan/widgets/elan_page_shell.dart';

import 'rating_pg.dart';

// Temporary saved looks list. Existing rating flow can use this.
final List<List<String>> savedLooks = [];

// Separate Try-On photo. This does NOT use the Profile face photo.
Uint8List? tryOnFullBodyPhotoBytes;

// Generated result will be stored here after backend integration.
Uint8List? generatedTryOnImage;

class TryOnEntryPage extends StatefulWidget {
  const TryOnEntryPage({super.key});

  @override
  State<TryOnEntryPage> createState() => _TryOnEntryPageState();
}

class _TryOnEntryPageState extends State<TryOnEntryPage> {
  @override
  void initState() {
    super.initState();

    // Load wardrobe items when the Try-On page opens.
    WardrobeStore.instance.ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: WardrobeStore.instance,
      builder: (context, child) {
        if (WardrobeStore.instance.loading) {
          return const ElanPageShell(
            title: 'Virtual Try On',
            sidebarIndex: 2,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (WardrobeStore.instance.isEmpty) {
          return const ElanPageShell(
            title: 'Virtual Try On',
            sidebarIndex: 2,
            child: Center(
              child: Text(
                'Add items in Wardrobe to activate Try On',
                style: TextStyle(fontSize: 16),
              ),
            ),
          );
        }

        return const TryOnPage();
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
  // Stores the selected clothing items.
  final Map<String, ClothingItem> worn = {};

  String? openPanel;

  final List<String> categories = [
    'Top',
    'Bottom',
    'Dress',
    'Jacket',
    'Footwear',
    'Bag',
    'Accessories',
  ];

  // Élan colours.
  final Color maroon = const Color(0xFF641E2B);
  final Color beige = const Color(0xFFF5EFE7);
  final Color darkText = const Color(0xFF30252A);

  List<ClothingItem> itemsOf(List<String> cats) {
    return WardrobeStore.instance.items
        .where((item) => cats.contains(item.category))
        .toList();
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  // Upload a separate full-body photograph for Virtual Try-On.
  Future<void> uploadFullBodyPhoto() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );

      if (result == null || result.files.single.bytes == null) return;

      setState(() {
        tryOnFullBodyPhotoBytes = result.files.single.bytes;
        generatedTryOnImage = null;
      });
    } catch (e) {
      message('Unable to upload photo. Please try again.');
    }
  }

  // Select or deselect a clothing item.
  void select(ClothingItem item) {
    setState(() {
      if (worn[item.category]?.id == item.id) {
        worn.remove(item.category);
      } else {
        if (item.category == 'Dress') {
          worn.remove('Top');
          worn.remove('Bottom');
        }

        if (item.category == 'Top' || item.category == 'Bottom') {
          worn.remove('Dress');
        }

        worn[item.category] = item;

        // A changed outfit needs a new generated result.
        generatedTryOnImage = null;
      }
    });
  }

  // Generate action will connect to Tanvi's backend later.
  void generateTryOn() {
    if (tryOnFullBodyPhotoBytes == null) {
      message('Please upload your full-body photo first.');
      return;
    }

    if (worn.isEmpty) {
      message('Please select clothes from your wardrobe.');
      return;
    }

    message('Try-On generation will be connected after backend integration.');
  }

  // Save the selected clothing item IDs.
  void saveLook() {
    if (worn.isEmpty) {
      message('Please select an outfit first.');
      return;
    }

    savedLooks.add(worn.values.map((item) => item.id).toList());

    message('Look saved successfully!');
  }

  // Open the existing rating page.
  void getRating() {
    if (worn.isEmpty) {
      message('Please select an outfit first.');
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RatingPage(
          lookImage: '',
          items: worn.values.toList(),
        ),
      ),
    );
  }

  // Clothing thumbnail.
  Widget clothingTile(ClothingItem item) {
    final bool isSelected = worn[item.category]?.id == item.id;

    return GestureDetector(
      onTap: () => select(item),
      child: Container(
        width: 90,
        margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? maroon : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Image.memory(
                item.image,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 4),
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              color: isSelected ? maroon : Colors.grey,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  // Horizontal wardrobe carousel.
  Widget clothingCarousel(List<ClothingItem> items) {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Text(
          'No items in this category yet.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return SizedBox(
      height: 125,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        itemBuilder: (context, index) {
          return clothingTile(items[index]);
        },
      ),
    );
  }

  // Small category button.
  Widget categoryChip(String label, String category) {
    final bool selected = openPanel == category;

    return GestureDetector(
      onTap: () {
        setState(() {
          openPanel = selected ? null : category;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 9,
        ),
        margin: const EdgeInsets.only(right: 8, bottom: 8),
        decoration: BoxDecoration(
          color: selected ? maroon : beige,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: maroon),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : maroon,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  // Shows the currently selected clothing items.
  Widget selectedOutfit() {
    if (worn.isEmpty) {
      return const Text(
        'Select clothes from your wardrobe',
        style: TextStyle(color: Colors.grey),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: worn.values.map((item) {
        return Container(
          width: 65,
          height: 70,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Image.memory(
            item.image,
            fit: BoxFit.contain,
          ),
        );
      }).toList(),
    );
  }

  // Main central Try-On preview.
  Widget modelPreview() {
    final Uint8List? previewImage =
        generatedTryOnImage ?? tryOnFullBodyPhotoBytes;

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 340),
      decoration: BoxDecoration(
        color: beige,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (previewImage != null)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Image.memory(
                  previewImage,
                  fit: BoxFit.contain,
                ),
              ),
            )
          else
            const Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person_outline,
                    size: 90,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Your Try-On Preview',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 8),

          if (generatedTryOnImage != null)
            const Text(
              'Generated Try-On',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.green,
              ),
            )
          else if (tryOnFullBodyPhotoBytes != null)
            const Text(
              'Your Uploaded Photo',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.black54,
              ),
            ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: uploadFullBodyPhoto,
            icon: const Icon(Icons.upload),
            label: Text(
              tryOnFullBodyPhotoBytes == null
                  ? 'Upload Full-Body Photo'
                  : 'Change Photo',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: maroon,
              side: BorderSide(color: maroon),
            ),
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  // Shows wardrobe items for the currently opened category.
  Widget categoryPanel() {
    if (openPanel == null) return const SizedBox.shrink();

    final Map<String, List<String>> categoryMap = {
      'Top': ['Top'],
      'Bottom': ['Bottom'],
      'Dress': ['Dress'],
      'Jacket': ['Jacket'],
      'Footwear': ['Footwear'],
      'Bag': ['Bag'],
      'Accessories': ['Accessories'],
    };

    final List<ClothingItem> items =
        itemsOf(categoryMap[openPanel] ?? []);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: beige,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            openPanel!,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: maroon,
            ),
          ),
          clothingCarousel(items),
        ],
      ),
    );
  }

  // Bottom action buttons.
  Widget actionButtons() {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        ElevatedButton(
          onPressed: generateTryOn,
          style: ElevatedButton.styleFrom(
            backgroundColor: maroon,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 13,
            ),
          ),
          child: const Text('Generate Try-On'),
        ),
        OutlinedButton(
          onPressed: saveLook,
          style: OutlinedButton.styleFrom(
            foregroundColor: maroon,
            side: BorderSide(color: maroon),
          ),
          child: const Text('Save This Look'),
        ),
        OutlinedButton(
          onPressed: getRating,
          style: OutlinedButton.styleFrom(
            foregroundColor: maroon,
            side: BorderSide(color: maroon),
          ),
          child: const Text('Get Rating'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: WardrobeStore.instance,
      builder: (context, child) {
        return ElanPageShell(
          title: 'Virtual Try On',
          sidebarIndex: 2,
          scrollable: true,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top and jacket selection.
                Text(
                  'Tops & Jackets',
                  style: TextStyle(
                    color: darkText,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                clothingCarousel(
                  itemsOf(['Top', 'Jacket', 'Dress']),
                ),

                const Divider(height: 25),

                // Accessories selection.
                Wrap(
                  children: [
                    categoryChip('Purse', 'Bag'),
                    categoryChip('Jewellery', 'Accessories'),
                    categoryChip('Shoes', 'Footwear'),
                  ],
                ),

                categoryPanel(),

                const SizedBox(height: 15),

                // Main photo / generated result preview.
                Center(
                  child: Text(
                    'Your Virtual Try-On',
                    style: TextStyle(
                      color: maroon,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  height: 430,
                  child: modelPreview(),
                ),

                const SizedBox(height: 20),

                // Bottom selection.
                Text(
                  'Bottom Wear',
                  style: TextStyle(
                    color: darkText,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                clothingCarousel(itemsOf(['Bottom'])),

                const SizedBox(height: 12),

                // Selected outfit preview.
                Center(
                  child: Text(
                    'Selected Outfit',
                    style: TextStyle(
                      color: maroon,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                Center(child: selectedOutfit()),

                const SizedBox(height: 20),

                actionButtons(),

                const SizedBox(height: 25),
              ],
            ),
          ),
        );
      },
    );
  }
}
