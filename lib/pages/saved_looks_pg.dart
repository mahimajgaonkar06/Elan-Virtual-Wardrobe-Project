import 'package:flutter/material.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/data/saved_looks_store.dart';
import 'package:elan/widgets/elan_page_shell.dart';

class SavedLooksPg extends StatelessWidget {
  const SavedLooksPg({super.key});

  // Remove karne se pehle maroon popup
  Future<void> _confirmRemove(BuildContext context, SavedLook look) async {
    final store = SavedLooksStore.instance;

    // "Don't ask again" tick hai to seedha hata do
    if (!store.askBeforeRemove) {
      store.remove(look.imagePath);
      return;
    }

    bool dontAsk = false;
    final bool? remove = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Dialog(
          backgroundColor: Appcolors.maroon,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Do you want to remove this look?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Gelasio',
                      fontSize: 17,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Checkbox(
                        value: dontAsk,
                        onChanged: (v) => setS(() => dontAsk = v ?? false),
                        activeColor: Colors.white,
                        checkColor: Appcolors.maroon,
                        side: const BorderSide(color: Colors.white),
                      ),
                      const Text("Don't ask again",
                          style: TextStyle(
                              fontFamily: 'Gelasio',
                              fontSize: 13,
                              color: Colors.white)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _popBtn('Yes, remove', () => Navigator.pop(ctx, true)),
                      _popBtn('Keep it', () => Navigator.pop(ctx, false)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (remove == true) {
      if (dontAsk) store.askBeforeRemove = false;
      store.remove(look.imagePath);
    }
  }

  Widget _popBtn(String text, VoidCallback onTap) => ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Appcolors.beige,
          foregroundColor: Appcolors.maroon,
        ),
        child: Text(text, style: const TextStyle(fontFamily: 'Gelasio')),
      );

  Widget _card(BuildContext context, SavedLook look) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFD9C6BA),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 26, 8, 8),
              child: Image.asset(
                look.imagePath,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.checkroom, size: 60),
              ),
            ),
          ),
          // Top-right "-" button
          Positioned(
            top: 2,
            right: 2,
            child: IconButton(
              tooltip: 'Remove',
              iconSize: 20,
              icon: const Icon(Icons.remove_circle_outline,
                  color: Appcolors.maroon),
              onPressed: () => _confirmRemove(context, look),
            ),
          ),
          if (look.label.isNotEmpty)
            Positioned(
              left: 10,
              top: 8,
              child: Text(look.label,
                  style: const TextStyle(fontFamily: 'Gelasio', fontSize: 10)),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ElanPageShell(
      title: 'Saved Looks',
      sidebarIndex: 4,
      scrollable: false,
      child: AnimatedBuilder(
        animation: SavedLooksStore.instance,
        builder: (context, _) {
          final items = SavedLooksStore.instance.items;

          if (items.isEmpty) {
            return const Center(
              child: Text(
                'No saved looks yet.\nTap the heart in Planner to save an outfit.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Gelasio',
                  fontSize: 16,
                  color: Appcolors.maroon,
                ),
              ),
            );
          }

          return LayoutBuilder(builder: (context, c) {
            final cols = (c.maxWidth / 170).floor().clamp(1, 6);
            return GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                crossAxisSpacing: 18,
                mainAxisSpacing: 18,
                childAspectRatio: 0.58,
              ),
              itemCount: items.length,
              itemBuilder: (context, i) => _card(context, items[i]),
            );
          });
        },
      ),
    );
  }
}