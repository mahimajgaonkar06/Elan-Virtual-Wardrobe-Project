import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:elan/data/wardrobe_store.dart';
import 'package:elan/data/try_on_photo_store.dart';
import 'package:elan/models/clothing_item.dart';
import 'package:elan/services/try_on_service.dart';
import 'package:elan/widgets/elan_page_shell.dart';

import 'rating_pg.dart';

// Temporarily stores saved outfit item IDs.
final List<List<String>> savedLooks = [];

// Separate full-body Try-On photo and generated result.
Uint8List? tryOnFullBodyPhotoBytes;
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

  // Selected accessory category.
  String selectedAccessory = 'Footwear';

  // Page states.
  bool photoLoading = true;
  bool photoUploading = false;
  bool generating = false;

  // Figma colours.
  final Color maroon = const Color(0xFF30050D);
  final Color beige = const Color(0xFFCBB7AA);
  final Color darkText = const Color(0xFF211719);

  @override
  void initState() {
    super.initState();
    loadFullBodyPhoto();
  }

  // Load the user's saved full-body photo from Supabase.
  Future<void> loadFullBodyPhoto() async {
    try {
      final photo = await TryOnPhotoStore.instance.loadPhoto();

      if (!mounted) return;

      setState(() {
        tryOnFullBodyPhotoBytes = photo;
        photoLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => photoLoading = false);
      message('Could not load your photo: $e');
    }
  }

  // Select and upload a full-body photo.
  Future<void> uploadFullBodyPhoto() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );

      if (result == null || result.files.single.bytes == null) {
        return;
      }

      final bytes = result.files.single.bytes!;

      setState(() => photoUploading = true);

      await TryOnPhotoStore.instance.savePhoto(bytes);

      if (!mounted) return;

      setState(() {
        tryOnFullBodyPhotoBytes = bytes;
        generatedTryOnImage = null;
        photoUploading = false;
      });

      message('Full-body photo saved successfully!');
    } catch (e) {
      if (!mounted) return;

      setState(() => photoUploading = false);
      message('Photo upload failed: $e');
    }
  }

  // Delete only the full-body photo.
  Future<void> deleteFullBodyPhoto() async {
    try {
      await TryOnPhotoStore.instance.deletePhoto();

      if (!mounted) return;

      setState(() {
        tryOnFullBodyPhotoBytes = null;
        generatedTryOnImage = null;
      });

      message('Full-body photo deleted.');
    } catch (e) {
      if (!mounted) return;
      message('Could not delete photo: $e');
    }
  }

  // Display a confirmation before deleting the photo.
  Future<void> confirmDeletePhoto() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Photo?'),
        content: const Text(
          'Are you sure you want to delete your saved full-body photo?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await deleteFullBodyPhoto();
    }
  }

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

  // Select or unselect a wardrobe item.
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

  // Generate the virtual try-on image using the backend.
  Future<void> generateTryOn() async {
    if (tryOnFullBodyPhotoBytes == null) {
      message('Please upload your full-body photo first.');
      return;
    }

    final top = worn['Top'];
    final bottom = worn['Bottom'];

    if (worn.containsKey('Dress')) {
      message(
        'Dress-only Try-On is not supported by the current API. '
        'Please select a Top and Bottom.',
      );
      return;
    }

    if (top == null || bottom == null) {
      message('Please select both a Top and a Bottom.');
      return;
    }

    setState(() => generating = true);

    try {
      final response = await TryOnService().generateTryOn(
        personImage: tryOnFullBodyPhotoBytes!,
        upperImage: top.image,
        lowerImage: bottom.image,
      );

      if (!mounted) return;

      setState(() => generating = false);

      final success = response['success'] == true;
      final serverMessage =
          response['message']?.toString() ?? 'Try-On request completed.';

      if (!success) {
        message(serverMessage);
        return;
      }

      // The current API contract does not yet return generated image data.
      message(serverMessage);
    } catch (e) {
      if (!mounted) return;

      setState(() => generating = false);
      message(e.toString());
    }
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
    if (items.isEmpty) {
      return const Center(child: Text('No items'));
    }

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

  // Model preview also contains full-body photo controls.
  Widget modelPreview() {
    final Uint8List? image =
        generatedTryOnImage ?? tryOnFullBodyPhotoBytes;

    return Center(
      child: AspectRatio(
        aspectRatio: 1 / 2,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFF806F68),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                color: beige,
                child: photoLoading
                    ? const Center(child: CircularProgressIndicator())
                    : image != null
                        ? Image.memory(image, fit: BoxFit.contain)
                        : const Icon(
                            Icons.person_outline,
                            size: 100,
                            color: Color(0xFF806F68),
                          ),
              ),

              if (photoUploading)
                Container(
                  color: Colors.black45,
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),

              if (!photoLoading && !photoUploading)
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 8,
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _photoActionButton(
                        tryOnFullBodyPhotoBytes == null
                            ? 'Upload Photo'
                            : 'Replace Photo',
                        Icons.upload,
                        uploadFullBodyPhoto,
                      ),
                      if (tryOnFullBodyPhotoBytes != null)
                        _photoActionButton(
                          'Delete',
                          Icons.delete_outline,
                          confirmDeletePhoto,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photoActionButton(
    String label,
    IconData icon,
    VoidCallback onPressed,
  ) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 14),
      label: Text(
        label,
        style: const TextStyle(fontSize: 11),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: maroon,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
        style: const TextStyle(
          fontFamily: 'Gelasio',
          fontSize: 17,
        ),
      ),
    );
  }

  Widget slotRow(List<ClothingItem> items, int slots, double height) {
    const double gap = 16;
    final int count = items.length > slots ? items.length : slots;

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, box) {
          final double width =
              (box.maxWidth - gap * (slots - 1)) / slots;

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
              separatorBuilder: (context, index) =>
                  const SizedBox(width: gap),
              itemBuilder: (context, index) {
                if (index < items.length) {
                  return itemCard(items[index], width, height);
                }

                return Container(
                  width: width,
                  decoration: BoxDecoration(
                    color: const Color(0x5593807B),
                    borderRadius: BorderRadius.circular(10),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget chip(String label, String category, IconData icon) {
    return SizedBox(
      width: 120,
      height: 36,
      child: accessoryButton(label, category, icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    const double pageHeight = 900;
    const double cardHeight = 100;
    const double sideCard = 95;

    return ElanPageShell(
      title: 'Virtual Try On',
      sidebarIndex: 2,
      scrollable: true,
      maxWidth: double.infinity,
      child: Container(
        color: beige,
        width: double.infinity,
        height: pageHeight,
        padding: const EdgeInsets.fromLTRB(48, 8, 48, 10),
        child: AnimatedBuilder(
          animation: WardrobeStore.instance,
          builder: (context, _) => Column(
            children: [
              slotRow(itemsOf(['Top', 'Dress']), 5, cardHeight),

              const Divider(
                height: 17,
                color: Color(0xFF806F68),
              ),

              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 120,
                      child: Column(
                        children: [
                          chip('Purse', 'Bag', Icons.shopping_bag),
                          const SizedBox(height: 10),
                          chip(
                            'Jewellery',
                            'Accessories',
                            Icons.diamond_outlined,
                          ),
                          const SizedBox(height: 10),
                          chip(
                            'Shoes',
                            'Footwear',
                            Icons.directions_walk,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(child: modelPreview()),

                    const SizedBox(width: 12),

                    SizedBox(
                      width: 120,
                      child: carousel(
                        itemsOf([selectedAccessory]),
                        axis: Axis.vertical,
                        width: 120,
                        height: sideCard,
                        gap: 10,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              slotRow(itemsOf(['Bottom']), 4, cardHeight),

              const SizedBox(height: 8),

              // Existing actions plus the Generate Try-On action.
              Wrap(
                alignment: WrapAlignment.spaceEvenly,
                spacing: 12,
                runSpacing: 8,
                children: [
                  SizedBox(
                    width: 175,
                    height: 38,
                    child: footerButton('Save this Look', saveLook),
                  ),
                  SizedBox(
                    width: 175,
                    height: 38,
                    child: footerButton('Get Rating', getRating),
                  ),
                  SizedBox(
                    width: 175,
                    height: 38,
                    child: footerButton(
                      generating ? 'Generating...' : 'Generate Try-On',
                      generating ? () {} : generateTryOn,
                    ),
                  ),
                ],
              ),

              if (generating) ...[
                const SizedBox(height: 8),
                const LinearProgressIndicator(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}