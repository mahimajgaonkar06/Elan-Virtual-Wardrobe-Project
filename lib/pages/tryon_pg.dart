import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:elan/data/wardrobe_store.dart';
import 'package:elan/models/clothing_item.dart';
import 'package:elan/widgets/elan_page_shell.dart';

import 'rating_pg.dart';

// Temporarily stores saved outfit item IDs.
final List<List<String>> savedLooks = [];

// Separate full-body Try-On photo.
Uint8List? tryOnFullBodyPhotoBytes;

// Generated image will replace the uploaded photo after backend integration.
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
              child: Text('Add items in Wardrobe to activate Try On'),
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
  // Selected wardrobe items.
  final Map<String, ClothingItem> worn = {};

  // Shoes are selected initially, as shown in the Figma design.
  String selectedAccessory = 'Footwear';

  // Figma colours.
  final Color maroon = const Color(0xFF30050D);
  final Color beige = const Color(0xFFCBB7AA);
  final Color darkText = const Color(0xFF211719);

  List<ClothingItem> itemsOf(List<String> categories) {
    return WardrobeStore.instance.items
        .where((item) => categories.contains(item.category))
        .toList();
  }

  void message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  void selectItem(ClothingItem item) {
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
      }
      generatedTryOnImage = null;
    });
  }

  Widget itemCard(ClothingItem item, double width, double height) {
    final bool selected = worn[item.category]?.id == item.id;

    return GestureDetector(
      onTap: () => selectItem(item),
      child: Container(
        width: width,
        height: height,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: const Color(0xFF93807B),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? maroon : Colors.transparent,
            width: 2,
          ),
        ),
        child: SizedBox.expand(
          child: Image.memory(item.image, fit: BoxFit.contain),
        ),
      ),
    );
  }

  Widget carousel(
    List<ClothingItem> items, {
    required Axis axis,
    required double width,
    required double height,
    required double gap,
  }) {
    if (items.isEmpty) return const Center(child: Text('No items'));

    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: false,
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
        },
      ),
      child: ListView.separated(
        // Separate key so each list keeps its own scroll position.
        key: ValueKey('$axis-${items.first.category}'),
        padding: EdgeInsets.zero,
        scrollDirection: axis,
        itemCount: items.length,
        separatorBuilder: (context, index) =>
            SizedBox(width: gap, height: gap),
        itemBuilder: (context, index) =>
            itemCard(items[index], width, height),
      ),
    );
  }

  Widget accessoryButton(String label, String category, IconData icon) {
    final bool selected = selectedAccessory == category;
    final Color textColor = selected ? Colors.white : darkText;

    return GestureDetector(
      onTap: () => setState(() => selectedAccessory = category),
      child: Container(
        decoration: BoxDecoration(
          color: selected ? maroon : const Color(0xFF93807B),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: textColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Gelasio',
                fontSize: 15,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget modelPreview() {
    final Uint8List? image = generatedTryOnImage ?? tryOnFullBodyPhotoBytes;

    return Center(
      child: AspectRatio(
        // TWEAK: beech wale box ka shape (width / height). Bada = chauda
        aspectRatio: 1 / 2, // width / height
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF806F68), width: 1.5),
            borderRadius: BorderRadius.circular(14),
          ),
          child: image != null
              ? Image.memory(image, fit: BoxFit.contain)
              : const Icon(Icons.person_outline,
                  size: 100, color: Color(0xFF806F68)),
        ),
      ),
    );
  }

  void saveLook() {
    if (worn.isEmpty) {
      message('Please select an outfit first.');
      return;
    }
    savedLooks.add(worn.values.map((item) => item.id).toList());
    message('Look saved successfully!');
  }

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

  Widget footerButton(String label, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: maroon,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(fontFamily: 'Gelasio', fontSize: 17),
      ),
    );
  }

  Widget slotRow(List<ClothingItem> items, int slots, double height) {
    // TWEAK: top/bottom cards ke beech ka gap
    const double gap = 16;
    final int count = items.length > slots ? items.length : slots;

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, box) {
          // TWEAK: card width apne aap banti hai. Slots badhao = patle cards
          final double width = (box.maxWidth - gap * (slots - 1)) / slots;

          return ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              scrollbars: false,
              dragDevices: {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
                PointerDeviceKind.trackpad,
              },
            ),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: count,
              separatorBuilder: (context, index) => const SizedBox(width: gap),
              itemBuilder: (context, index) => index < items.length
                  ? itemCard(items[index], width, height)
                  // Empty slot keeps the row full.
                  : Container(
                      width: width,
                      decoration: BoxDecoration(
                        color: const Color(0x5593807B),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget chip(String label, String category, IconData icon) {
    return SizedBox(
      // TWEAK: Purse/Jewellery/Shoes button ki width aur height
      width: 120,
      height: 36,
      child: accessoryButton(label, category, icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    // TWEAK: poore page ki height. Badi = lamba box, zyada scroll
    const double pageHeight = 900;
    // TWEAK: top/bottom cards ki height
    const double cardHeight = 100;
    // TWEAK: right side cards ki height
    const double sideCard = 95;

    return ElanPageShell(
      title: 'Virtual Try On',
      sidebarIndex: 2,
      scrollable: true,
      // Full width (ElanPageShell mein maxWidth option chahiye)
      maxWidth: double.infinity,
      child: Container(
        color: beige,
        width: double.infinity,
        height: pageHeight,
        // TWEAK: page ki side spacing (left, top, right, bottom)
        padding: const EdgeInsets.fromLTRB(48, 8, 48, 10),
        // Rebuilds when wardrobe items change.
        child: AnimatedBuilder(
          animation: WardrobeStore.instance,
          builder: (context, _) => Column(
            children: [
              // TWEAK: 5 = tops mein kitne cards ek saath dikhenge
              slotRow(itemsOf(['Top', 'Dress']), 5, cardHeight),
              // TWEAK: 17 = tops ke neeche line ke aas-paas ki jagah
              const Divider(height: 17, color: Color(0xFF806F68)),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      // TWEAK: left column ki width (right wali bhi same rakho)
                      width: 120,
                      child: Column(
                        children: [
                          chip('Purse', 'Bag', Icons.shopping_bag),
                          const SizedBox(height: 10),
                          chip('Jewellery', 'Accessories',
                              Icons.diamond_outlined),
                          const SizedBox(height: 10),
                          chip('Shoes', 'Footwear', Icons.directions_walk),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: modelPreview()),
                    const SizedBox(width: 12),
                    SizedBox(
                      // TWEAK: right column ki width
                      width: 120,
                      child: carousel(itemsOf([selectedAccessory]),
                          axis: Axis.vertical,
                          // Card width column se hi aati hai (upar wala 120 badlo)
                          width: 120,
                          height: sideCard,
                          gap: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // TWEAK: 4 = bottoms mein kitne cards ek saath dikhenge
              slotRow(itemsOf(['Bottom']), 4, cardHeight),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SizedBox(
                      // TWEAK: neeche ke buttons ki width/height (dono mein change karo)
                      width: 200,
                      height: 38,
                      child: footerButton('Save this Look', saveLook)),
                  SizedBox(
                      width: 200,
                      height: 38,
                      child: footerButton('Get Rating', getRating)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}