import 'package:flutter/material.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/models/clothing_item.dart';
import 'package:elan/widgets/wardrobe_sidebar.dart';
import 'tryon_pg.dart';

// DEMO: recommendation abhi fixed hai. Asli logic backend se aayega.
const recommendedExtras = ['jewel1', 'purse1'];
const recommendedLook = 'assets/tryon/look_recommended.png';

class RatingPage extends StatefulWidget {
  final String lookImage;
  final List<ClothingItem> items;
  const RatingPage({super.key, required this.lookImage, required this.items});

  @override
  State<RatingPage> createState() => _RatingPageState();
}

class _RatingPageState extends State<RatingPage> {
  // Ye do flags hi Figma ke saare frames banate hain
  bool recommended = false; // recommendation dikh rahi hai?
  bool saved = false; // green tick dikhana hai?

  List<String> get shownIds => [
        ...widget.items.map((i) => i.id),
        if (recommended) ...recommendedExtras,
      ];

  // Wardrobe ki photos memory se, recommended wali assets se
  List<ImageProvider> get shownImages => [
        for (final i in widget.items) MemoryImage(i.image),
        if (recommended)
          for (final id in recommendedExtras)
            AssetImage('assets/tryon/${id}_thumb.png'),
      ];

  Future<void> askToSave() async {
    // Dialog band hone par true (Proceed) ya false (Try More) milta hai
    final proceed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Appcolors.maroon,
        content: const Text(
          'Are you sure you want to Add this Outfit to Saved Looks?',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontFamily: 'Georgia'),
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Proceed',
                style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Try More combinations',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (!mounted || proceed == null) return; // bahar click = kuch nahi
    if (proceed) {
      savedLooks.add(shownIds);
      setState(() => saved = true);
    } else {
      Navigator.pop(context); // wapas Try-On par
    }
  }

  void open(String title) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ComingSoonPage(title)),
    );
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
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Outfit Rating',
                        style:
                            TextStyle(fontSize: 22, fontFamily: 'Georgia')),
                  ),
                  const Divider(),
                  Expanded(
                    flex: 3,
                    child: Row(
                      children: [
                        Expanded(
                          child: Image.asset(
                            recommended ? recommendedLook : widget.lookImage,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                                Icons.person, size: 120, color: Appcolors.button2),
                          ),
                        ),
                        // scaleDown: choti screen par overflow nahi hoga
                        Expanded(
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: rightSide(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(flex: 2, child: itemsPanel()),
                  const SizedBox(height: 12),
                  bottomBar(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget rightSide() {
    if (saved) {
      return Column(
        children: [
          const Icon(Icons.check_circle_outline,
              color: Colors.green, size: 56),
          note('Outfit Saved\nCheck your Collections Now!'),
          button('Saved Looks', () => open('Saved Looks')),
          if (!recommended) ...[
            const SizedBox(height: 40),
            note('check out what we recommended'),
            button('Get Recommendation', () {
              setState(() {
                recommended = true;
                saved = false;
              });
            }),
          ],
        ],
      );
    }
    if (recommended) {
      return Column(
        children: [
          button('Save this Look', askToSave),
          const SizedBox(height: 16),
          button('Redo ?', () => Navigator.pop(context)),
        ],
      );
    }
    return Container(
      width: 260,
      padding: const EdgeInsets.all(20),
      decoration: panelStyle,
      child: Column(
        children: [
          const Text('RATING',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const CircleAvatar(
            radius: 60,
            backgroundColor: Appcolors.maroon,
            child: Text.rich(TextSpan(
              text: '8.7', // DEMO score
              style: TextStyle(fontSize: 30, color: Colors.green),
              children: [
                TextSpan(
                    text: '/10',
                    style: TextStyle(fontSize: 18, color: Colors.white)),
              ],
            )),
          ),
          const SizedBox(height: 16),
          note('great choice , but can be better'),
          button('Redo ?', () => Navigator.pop(context)),
        ],
      ),
    );
  }

  Widget itemsPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: panelStyle,
      child: SingleChildScrollView(
        child: Column(
          children: [
            Text(recommended ? 'Items Recommended' : 'Items You Choose',
                style: const TextStyle(fontSize: 18, fontFamily: 'Georgia')),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final image in shownImages)
                  Container(
                    width: 90,
                    height: 90,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Appcolors.button2,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Image(
                      image: image,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.checkroom),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget bottomBar() {
    if (saved) {
      return Column(
        children: [
          note('wanna plan outfit for whole week?'),
          button('Planner', () => open('Planner')),
        ],
      );
    }
    if (recommended) return const SizedBox();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        button('Save this Look', askToSave),
        button('Get Recommendation',
            () => setState(() => recommended = true)),
      ],
    );
  }

  final panelStyle = BoxDecoration(
    color: Colors.white24,
    borderRadius: BorderRadius.circular(16),
  );

  Widget note(String text) => Padding(
        padding: const EdgeInsets.all(8),
        child: Text(text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontStyle: FontStyle.italic)),
      );

  Widget button(String label, VoidCallback onTap) => ElevatedButton(
        style: ElevatedButton.styleFrom(
            backgroundColor: Appcolors.maroon, foregroundColor: Colors.white),
        onPressed: onTap,
        child: Text(label),
      );
}

// Planner aur Saved Looks ka temporary page
class ComingSoonPage extends StatelessWidget {
  final String title;
  const ComingSoonPage(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolors.beige,
      appBar: AppBar(title: Text(title), backgroundColor: Appcolors.beige),
      body: const Center(child: Text('Coming soon')),
    );
  }
}