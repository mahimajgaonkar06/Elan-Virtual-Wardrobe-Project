
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/models/clothing_item.dart';
import 'package:elan/widgets/wardrobe_sidebar.dart';
import 'package:elan/data/saved_looks_store.dart';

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
  double? rating;

  List<ClothingItem> recommendedItems = [];
  bool recommendationLoaded = false;

  List<ClothingItem> get shownItems {
    return recommendationLoaded ? recommendedItems : widget.items;
  }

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
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Proceed',
              style: TextStyle(color: Colors.white),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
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
      if (shownItems.isEmpty) return;

      SavedLooksStore.instance.add(
        SavedLook(
          items: shownItems,
          label: 'Rating Page',
        ),
      );

      setState(() {
        saved = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Outfit saved successfully!'),
        ),
      );
    } else {
      Navigator.pop(context);
    }
  }

  void getRecommendation() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Recommendation service is waiting for backend integration.',
        ),
      ),
    );
  }

  void openSavedLooks() {
    context.push('/saved-looks');
  }

  void openPlanner() {
    context.push('/planner-schedule');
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
                  const Text(
                    'Outfit Rating',
                    style: TextStyle(
                      fontSize: 22,
                      fontFamily: 'Georgia',
                    ),
                  ),
                  const Divider(),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final narrow = constraints.maxWidth < 750;

                        if (narrow) {
                          return SingleChildScrollView(
                            child: Column(
                              children: [
                                outfitPreview(),
                                const SizedBox(height: 16),
                                rightSide(),
                                const SizedBox(height: 16),
                                itemsPanel(),
                                const SizedBox(height: 16),
                                bottomBar(),
                              ],
                            ),
                          );
                        }

                        return Column(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: outfitPreview(),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    flex: 2,
                                    child: rightSide(),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Expanded(
                              flex: 2,
                              child: itemsPanel(),
                            ),
                            const SizedBox(height: 12),
                            bottomBar(),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget outfitPreview() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Appcolors.button2.withOpacity(0.35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Appcolors.maroon.withOpacity(0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Outfit',
            style: TextStyle(
              fontSize: 18,
              fontFamily: 'Georgia',
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: shownItems.isEmpty
                ? const Center(child: Text('No outfit selected'))
                : GridView.builder(
                    itemCount: shownItems.length,
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 180,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.78,
                    ),
                    itemBuilder: (context, index) {
                      final item = shownItems[index];

                      return Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Appcolors.button2,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: Image.memory(
                                item.image,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.colour,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget rightSide() {
    if (saved) {
      return _panel(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: Colors.green,
              size: 58,
            ),
            note('Outfit Saved\nCheck your Collections Now!'),
            button('Saved Looks', openSavedLooks),
            const SizedBox(height: 18),
            note('Want to plan outfits for the whole week?'),
            button('Planner', openPlanner),
          ],
        ),
      );
    }

    if (recommendationLoaded) {
      return _panel(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.auto_awesome,
              color: Appcolors.maroon,
              size: 42,
            ),
            note('Recommended outfit'),
            button('Save this Look', askToSave),
            const SizedBox(height: 12),
            button('Redo?', () => Navigator.pop(context)),
          ],
        ),
      );
    }

    return _panel(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'RATING',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: 135,
            height: 135,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Appcolors.maroon,
              boxShadow: [
                BoxShadow(
                  color: Appcolors.maroon.withOpacity(0.22),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: rating == null
                  ? const Icon(
                      Icons.hourglass_empty,
                      size: 42,
                      color: Colors.white,
                    )
                  : Text.rich(
                      TextSpan(
                        text: rating!.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 32,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                        children: const [
                          TextSpan(
                            text: '/10',
                            style: TextStyle(fontSize: 17),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          note(
            rating == null
                ? 'Rating will appear after backend integration.'
                : 'Your outfit rating',
          ),
          const SizedBox(height: 8),
          button('Redo?', () => Navigator.pop(context)),
        ],
      ),
    );
  }

  Widget itemsPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          Expanded(
            child: shownItems.isEmpty
                ? const Center(child: Text('No items selected'))
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: shownItems.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final item = shownItems[index];

                      return SizedBox(
                        width: 110,
                        child: Column(
                          children: [
                            Expanded(
                              child: Container(
                                width: double.infinity,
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
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item.category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                            Text(
                              item.colour,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget bottomBar() {
    if (saved || recommendationLoaded) {
      return const SizedBox(height: 10);
    }

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 12,
      runSpacing: 10,
      children: [
        button('Save this Look', askToSave),
        button('Get Recommendation', getRecommendation),
      ],
    );
  }

  Widget _panel({required Widget child}) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Appcolors.maroon.withOpacity(0.15),
        ),
      ),
      child: child,
    );
  }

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
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),
      ),
      onPressed: onTap,
      child: Text(label),
    );
  }
}
