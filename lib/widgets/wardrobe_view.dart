import 'package:flutter/material.dart';
import 'package:elan/data/wardrobe_store.dart';

class WardrobeView extends StatefulWidget {
  const WardrobeView({super.key, required this.onAddItem});
  final VoidCallback onAddItem;

  @override
  State<WardrobeView> createState() => _WardrobeViewState();
}

class _WardrobeViewState extends State<WardrobeView> {
  static const maroon = Color(0xFF2B060D);
  static const beige = Color(0xFFC9B7A9);
  static const cardColor = Color(0xFF918079);
  static const tabs = [
    'All', 'Tops', 'Bottoms', 'Dresses', 'Jackets',
    'Footwear', 'Bags', 'Accessories',
  ];

  final store = WardrobeStore.instance;
  String selected = 'All';

  @override
  void initState() {
    super.initState();
    store.ensureLoaded(); // page khulte hi data lao
  }

  // Top/Tops aur Dress/Dresses ko same maano
  String clean(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'(?<=ss)es$|(?<!s)s$'), '');

  Future<void> confirmDelete(String id) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Remove this item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (yes != true) return;

    try {
      await store.removeItem(id);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: beige,
      // store badle to UI khud rebuild ho
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final items = store.items
              .where((i) =>
                  selected == 'All' || clean(i.category) == clean(selected))
              .toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Add Item button (heading shell mein hai)
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 16, 32, 12),
                child: Row(
                  children: [
                    const Spacer(),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: maroon),
                      onPressed: widget.onAddItem,
                      child: const Text('+ Add Item'),
                    ),
                  ],
                ),
              ),

              // Category tabs
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    for (final t in tabs)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor:
                                selected == t ? maroon : Colors.transparent,
                            foregroundColor:
                                selected == t ? Colors.white : maroon,
                          ),
                          onPressed: () => setState(() => selected = t),
                          child: Text(t),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(color: cardColor),

              // Items grid
              Expanded(
                child: store.loading
                    ? const Center(
                        child: CircularProgressIndicator(color: maroon),
                      )
                    : items.isEmpty
                        ? const Center(child: Text('Nothing here yet'))
                        : GridView.builder(
                            padding: const EdgeInsets.all(24),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 220,
                              childAspectRatio: 0.88,
                              crossAxisSpacing: 28,
                              mainAxisSpacing: 24,
                            ),
                            itemCount: items.length,
                            itemBuilder: (context, i) => GestureDetector(
                              onLongPress: () => confirmDelete(items[i].id),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: cardColor,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Image.memory(
                                  items[i].image,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}