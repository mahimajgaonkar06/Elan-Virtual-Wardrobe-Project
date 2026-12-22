
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';

import 'package:elan/models/clothing_item.dart';
import 'package:elan/data/wardrobe_store.dart';
import 'package:elan/widgets/elan_page_shell.dart';

class AddItemPage extends StatefulWidget {
  const AddItemPage({super.key});

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {

  // Stores selected image.
  Uint8List? imageBytes;

  // Stores selected category.
  String? selectedCategory;

  // Tracks saving process.
  bool saving = false;

  // Description controller.
  final TextEditingController descriptionController =
      TextEditingController();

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

  // FUNCTION 1: PICK IMAGE.
  Future<void> pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (!mounted) return;

    if (result != null && result.files.single.bytes != null) {
      setState(() {
        imageBytes = result.files.single.bytes;
      });
    }
  }

  // FUNCTION 2: SAVE ITEM.
  Future<void> saveItem() async {

    if (imageBytes == null || selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please upload an image and select a category.',
          ),
        ),
      );

      return;
    }

    // Create clothing object.
    final item = ClothingItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      image: imageBytes!,
      category: selectedCategory!,
      description: descriptionController.text.trim(),
    );

    setState(() {
      saving = true;
    });

    try {
      // Save item in Supabase and wardrobe.
      await WardrobeStore.instance.addItem(item);

      if (!mounted) return;

      // Clear form after successful saving.
      setState(() {
        imageBytes = null;
        selectedCategory = null;
        descriptionController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Item saved to your wardrobe!'),
        ),
      );

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save item: $e'),
        ),
      );

    } finally {
      if (mounted) {
        setState(() {
          saving = false;
        });
      }
    }
  }

  // FUNCTION 3: GO TO WARDROBE.
  void goToWardrobe() {

    if (WardrobeStore.instance.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least one item first.'),
        ),
      );

      return;
    }

    // Open actual wardrobe view.
    context.go('/wardrobe-view');
  }

  // Section heading.
  Widget sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Gelasio',
        fontSize: 17,
        color: Colors.black,
      ),
    );
  }

  // Reusable button.
  Widget actionButton(
    String title,
    VoidCallback? onPressed,
  ) {
    return SizedBox(
      width: 145,
      height: 38,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Appcolors.maroon,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
        ),
        child: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Gelasio',
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  // Dispose controller.
  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return ElanPageShell(
      title: 'Add item',
      sidebarIndex: 1,
      scrollable: false,

      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 1000,
            ),

            child: LayoutBuilder(
              builder: (context, constraints) {

                final isWide = constraints.maxWidth > 650;

                // IMAGE SECTION.
                Widget imageSection = Column(
                  children: [

                    sectionTitle('Add image'),

                    const SizedBox(height: 10),

                    GestureDetector(
                      onTap: saving ? null : pickImage,

                      child: Container(
                        width: 280,
                        height: 280,

                        decoration: BoxDecoration(
                          color: Appcolors.buttonBeige,
                          borderRadius: BorderRadius.circular(7),
                        ),

                        child: imageBytes == null

                            ? const Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 50,
                                color: Colors.grey,
                              )

                            : ClipRRect(
                                borderRadius: BorderRadius.circular(7),
                                child: Image.memory(
                                  imageBytes!,
                                  fit: BoxFit.contain,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    actionButton(
                      'Add',
                      saving ? null : pickImage,
                    ),
                  ],
                );

                // ITEM DETAILS SECTION.
                Widget detailsSection = Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),

                  decoration: BoxDecoration(
                    color: Appcolors.buttonBeige,
                    borderRadius: BorderRadius.circular(9),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Center(
                        child: sectionTitle('Item Details'),
                      ),

                      const SizedBox(height: 20),

                      // Category label.
                      RichText(
                        text: const TextSpan(
                          children: [
                            TextSpan(
                              text: 'category ',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 18,
                              ),
                            ),
                            TextSpan(
                              text: '*',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 5),

                      // Category dropdown.
                      SizedBox(
                        width: 170,

                        child: DropdownButtonFormField<String>(
                          value: selectedCategory,
                          isExpanded: true,

                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFF78645F),

                            contentPadding:
                                const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),

                          dropdownColor: Appcolors.buttonBeige,

                          hint: const Text(
                            'Select category',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),

                          items: categories.map((category) {
                            return DropdownMenuItem<String>(
                              value: category,

                              child: Text(
                                category,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black,
                                ),
                              ),
                            );
                          }).toList(),

                          onChanged: saving ? null : (value) {
                            setState(() {
                              selectedCategory = value;
                            });
                          },
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'description (optional)',
                        style: TextStyle(fontSize: 15),
                      ),

                      const SizedBox(height: 7),

                      // Description field.
                      TextField(
                        controller: descriptionController,
                        maxLines: 4,
                        enabled: !saving,

                        decoration: InputDecoration(
                          hintText: 'Enter description here...',
                          hintStyle: const TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                          ),

                          filled: true,
                          fillColor: const Color(0xFF99857D),

                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      // Save button.
                      Center(
                        child: actionButton(
                          saving ? 'Saving...' : 'Save',
                          saving ? null : saveItem,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Go to Wardrobe button.
                      Center(
                        child: actionButton(
                          'Go to Wardrobe',
                          saving ? null : goToWardrobe,
                        ),
                      ),
                    ],
                  ),
                );

                // WIDE SCREEN.
                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Expanded(
                        child: imageSection,
                      ),

                      const SizedBox(width: 15),

                      Expanded(
                        child: detailsSection,
                      ),
                    ],
                  );
                }

                // SMALL SCREEN.
                return Column(
                  children: [
                    imageSection,

                    const SizedBox(height: 25),

                    detailsSection,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
