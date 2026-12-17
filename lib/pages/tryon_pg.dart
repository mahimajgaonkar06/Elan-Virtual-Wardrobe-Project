import 'package:flutter/material.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/data/wardrobe_store.dart';
import 'package:elan/models/clothing_item.dart';
import 'package:elan/widgets/wardrobe_sidebar.dart';
import 'rating_pg.dart';

// DEMO: category ke hisaab se ready-made image. '' = black outfit.

const demoLooks = {
  '': 'assets/tryon/look_base.png',
  'Dress': 'assets/tryon/look_dress.png',
  'Dress+Footwear': 'assets/tryon/look_dress_heels.png',
};

// Dono pages isi list mein save karte hain
final List<List<String>> savedLooks = [];

// Route isi page ko kholega: wardrobe khali hai toh Try-On band
class TryOnEntryPage extends StatelessWidget {
  const TryOnEntryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: WardrobeStore.instance,
      builder: (context, child) {
        if (!WardrobeStore.instance.isEmpty) return const TryOnPage();
        return const Scaffold(
          backgroundColor: Appcolors.beige,
          body: Row(
            children: [
              WardrobeSidebar(),
              Expanded(
                child: Center(
                  child: Text('Pehle wardrobe mein kuch add karo'),
                ),
              ),
            ],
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
  // Model ne abhi kya pehna hai: har category ka max ek item
  final Map<String, ClothingItem> worn = {};
  // Right side panel mein kaunsi category khuli hai (null = band)
  String? openPanel;

  String lookKey(Map<String, ClothingItem> outfit) =>
      (outfit.keys.toList()..sort()).join('+');

  void select(ClothingItem item) {
    // Pehle copy par try karo, image ho tabhi screen badlo
    final next = Map.of(worn);
    if (next[item.category]?.id == item.id) {
      next.remove(item.category); // dobara tap = utaar do
    } else {
      // Dress ke saath alag top/bottom nahi pehen sakte
      if (item.category == 'Dress') {
        next.remove('Top');
        next.remove('Bottom');
      }
      if (item.category == 'Top' || item.category == 'Bottom') {
        next.remove('Dress');
      }
      next[item.category] = item;
    }
    if (!demoLooks.containsKey(lookKey(next))) {
      message('Yeh look demo mein abhi nahi hai');
      return;
    }
    setState(() {
      worn
        ..clear()
        ..addAll(next);
    });
  }

  // Yahan data seedha WardrobeStore se aata hai
  List<ClothingItem> itemsOf(List<String> cats) => WardrobeStore.instance.items
      .where((i) => cats.contains(i.category))
      .toList();

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolors.beige,
      body: Row(
        children: [
          const WardrobeSidebar(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Virtual Try On',
                      style: TextStyle(fontSize: 22, fontFamily: 'Georgia')),
                  const SizedBox(height: 16),
                  carousel(itemsOf(['Top', 'Dress', 'Jacket'])),
                  const Divider(height: 24),
                  Wrap(
                    spacing: 12,
                    children: [
                      chip('Purse', Icons.shopping_bag, 'Bag'),
                      chip('Jewellery', Icons.diamond, 'Accessories'),
                      chip('Shoes', Icons.ice_skating, 'Footwear'),
                    ],
                  ),
                  // Expanded: bachi hui height model ko milti hai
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
          ),
        ],
      ),
    );
  }

  // AnimatedSwitcher: key badalte hi purani image se nayi par animation
  Widget model() {
    final path = demoLooks[lookKey(worn)]!;
    return ClipRect(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        transitionBuilder: (child, animation) => SlideTransition(
          position: Tween(begin: const Offset(0.25, 0), end: Offset.zero)
              .animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: SizedBox.expand(
          key: ValueKey(path),
          child: picture(path, Icons.person),
        ),
      ),
    );
  }

  // Image na mile toh app crash ke bajay icon dikhata hai
  Widget picture(String path, IconData? fallback) {
    return Image.asset(
      path,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => fallback == null
          ? const SizedBox()
          : Icon(fallback, size: 120, color: Appcolors.button2),
    );
  }

  Widget tile(ClothingItem item) {
    final selected = worn[item.category]?.id == item.id;
    return GestureDetector(
      onTap: () => select(item),
      child: Container(
        width: 80,
        height: 90,
        margin: const EdgeInsets.all(6),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Appcolors.button2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              width: 2, color: selected ? Appcolors.maroon : Colors.transparent),
        ),
        child: Image.memory(item.image, fit: BoxFit.contain),
      ),
    );
  }

  // Horizontal scroll, taaki zyada kapde hone par overflow na ho
  Widget carousel(List<ClothingItem> items) {
    return SizedBox(
      height: 102,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [for (final i in items) tile(i)],
      ),
    );
  }

  Widget sidePanel() {
    return SizedBox(
      width: 92,
      child: ListView(
        children: [for (final i in itemsOf([openPanel!])) tile(i)],
      ),
    );
  }

  Widget chip(String label, IconData icon, String c) {
    final active = openPanel == c;
    return ElevatedButton.icon(
      onPressed: () => setState(() => openPanel = active ? null : c),
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: active ? Appcolors.maroon : Appcolors.button2,
        foregroundColor: Colors.white,
      ),
    );
  }

  // Figma screen 1 jaisa: kuch select nahi toh buttons hidden
  Widget actions() {
    if (worn.isEmpty) return const SizedBox(height: 40);
    final style = ElevatedButton.styleFrom(
        backgroundColor: Appcolors.maroon, foregroundColor: Colors.white);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ElevatedButton(
          style: style,
          onPressed: () {
            savedLooks.add(worn.values.map((i) => i.id).toList());
            message('Look saved');
          },
          child: const Text('Save this Look'),
        ),
        ElevatedButton(
          style: style,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RatingPage(
                lookImage: demoLooks[lookKey(worn)]!,
                items: worn.values.toList(),
              ),
            ),
          ),
          child: const Text('Get Rating'),
        ),
      ],
    );
  }
}