
import 'package:flutter/material.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/models/clothing_item.dart';
import 'package:elan/widgets/wardrobe_sidebar.dart';
import 'tryon_pg.dart';

class RatingPage extends StatefulWidget {
  final String lookImage;
  final List<ClothingItem> items;

  const RatingPage({
    super.key,
    required this.lookImage,
    required this.items,
  });

  @override
  State<RatingPage> createState() => _RatingPageState();
}

class _RatingPageState extends State<RatingPage> {
  bool saved = false;

  // Rating will be assigned from Tanvi's API later.
  double? rating;

  // Recommendation items will come from the backend.
  List<ClothingItem> recommendedItems = [];

  bool recommendationLoaded = false;

  // Currently displayed outfit.
  List<ClothingItem> get shownItems {
    return recommendationLoaded
        ? recommendedItems
        : widget.items;
  }

  // Save confirmation.
  Future<void> askToSave() async {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Appcolors.maroon,
        content: const Text(
          'Are you sure you want to Add this Outfit to Saved Looks?',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Georgia',
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text(
              'Proceed',
              style: TextStyle(color: Colors.white),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text(
              'Try More combinations',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (!mounted || proceed == null) return;

    if (proceed) {
      savedLooks.add(
        shownItems.map((item) => item.id).toList(),
      );

      setState(() {
        saved = true;
      });
    } else {
      Navigator.pop(context);
    }
  }

  // Recommendation API will be connected here.
  void getRecommendation() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Recommendation service is waiting for backend integration.',
        ),
      ),
    );
  }

  // Open Saved Looks.
  void openSavedLooks() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ComingSoonPage(
          title: 'Saved Looks',
        ),
      ),
    );
  }

  // Connect to the actual Planner route.
  void openPlanner() {
    Navigator.pushNamed(context, '/planner');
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
                    child: Text(
                      'Outfit Rating',
                      style: TextStyle(
                        fontSize: 22,
                        fontFamily: 'Georgia',
                      ),
                    ),
                  ),

                  const Divider(),

                  // Main outfit preview and rating.
                  Expanded(
                    flex: 3,
                    child: Row(
                      children: [
                        Expanded(
                          child: outfitPreview(),
                        ),

                        const SizedBox(width: 12),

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

                  // Actual selected outfit items.
                  Expanded(
                    flex: 2,
                    child: itemsPanel(),
                  ),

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

  // Display actual selected clothing images.
  Widget outfitPreview() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Appcolors.button2.withOpacity(0.35),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(12),
      child: shownItems.isEmpty
          ? const Center(
              child: Text('No outfit selected'),
            )
          : SingleChildScrollView(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final item in shownItems)
                    Container(
                      width: 115,
                      height: 125,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Appcolors.button2,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Image.memory(
                        item.image,
                        fit: BoxFit.contain,
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  // Rating section.
  Widget rightSide() {
    if (saved) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: Colors.green,
            size: 56,
          ),

          note('Outfit Saved\nCheck your Collections Now!'),

          button('Saved Looks', openSavedLooks),

          const SizedBox(height: 24),

          note('Want to plan outfits for the whole week?'),

          button('Planner', openPlanner),
        ],
      );
    }

    if (recommendationLoaded) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          note('Recommended outfit'),

          button('Save this Look', askToSave),

          const SizedBox(height: 12),

          button(
            'Redo?',
            () => Navigator.pop(context),
          ),
        ],
      );
    }

    return Container(
      width: 260,
      padding: const EdgeInsets.all(20),
      decoration: panelStyle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'RATING',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          CircleAvatar(
            radius: 60,
            backgroundColor: Appcolors.maroon,
            child: rating == null
                ? const Icon(
                    Icons.hourglass_empty,
                    size: 38,
                    color: Colors.white,
                  )
                : Text.rich(
                    TextSpan(
                      text: rating!.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 30,
                        color: Colors.white,
                      ),
                      children: const [
                        TextSpan(
                          text: '/10',
                          style: TextStyle(fontSize: 18),
                        ),
                      ],
                    ),
                  ),
          ),

          const SizedBox(height: 16),

          note(
            rating == null
                ? 'Rating will appear after backend integration.'
                : 'Your outfit rating',
          ),

          button(
            'Redo?',
            () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  // Selected outfit items container.
  Widget itemsPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: panelStyle,
      child: SingleChildScrollView(
        child: Column(
          children: [
            Text(
              recommendationLoaded
                  ? 'Items Recommended'
                  : 'Items You Choose',
              style: const TextStyle(
                fontSize: 18,
                fontFamily: 'Georgia',
              ),
            ),

            const SizedBox(height: 12),

            Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: [
                for (final item in shownItems)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Appcolors.button2,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Image.memory(
                          item.image,
                          fit: BoxFit.contain,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        item.category,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Bottom actions.
  Widget bottomBar() {
    if (saved || recommendationLoaded) {
      return const SizedBox(height: 10);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        button('Save this Look', askToSave),

        button(
          'Get Recommendation',
          getRecommendation,
        ),
      ],
    );
  }

  final BoxDecoration panelStyle = BoxDecoration(
    color: Colors.white24,
    borderRadius: BorderRadius.circular(16),
  );

  Widget note(String text) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  Widget button(String label, VoidCallback onTap) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Appcolors.maroon,
        foregroundColor: Colors.white,
      ),
      onPressed: onTap,
      child: Text(label),
    );
  }
}

// Temporary Saved Looks page.
class ComingSoonPage extends StatelessWidget {
  final String title;

  const ComingSoonPage({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolors.beige,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Appcolors.beige,
      ),
      body: const Center(
        child: Text('Coming soon'),
      ),
    );
  }
}
