
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';

import 'package:elan/models/clothing_item.dart';
import 'package:elan/data/wardrobe_store.dart';
import 'package:elan/widgets/wardrobe_sidebar.dart';

class AddItemPage extends StatefulWidget {
  const AddItemPage({super.key});

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {

  // Stores the currently selected image.
  Uint8List? imageBytes;

  // Stores the selected clothing category.
  String? selectedCategory;

  // Reads the optional description entered by the user.
  final TextEditingController descriptionController =
      TextEditingController();

  // Categories available in the dropdown.
  final List<String> categories = [
    'Top',
    'Bottom',
    'Dress',
    'Jacket',
    'Footwear',
    'Bag',
    'Accessories',
  ];

  // FUNCTION 1: IMAGE UPLOAD.
  Future<void> pickImage() async {

    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    // Updates the preview when an image is selected.
    if (result != null && result.files.single.bytes != null) {
      setState(() {
        imageBytes = result.files.single.bytes;
      });
    }
  }

  // FUNCTION 2: SAVE ITEM.
  void saveItem() {

    // Image and category are compulsory.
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

    // Creates a clothing object.
    final item = ClothingItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      image: imageBytes!,
      category: selectedCategory!,
      description: descriptionController.text.trim(),
    );

    // Adds the item to the shared wardrobe.
    WardrobeStore.instance.addItem(item);

    // Resets the form without deleting the saved item.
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

    // Opens the main wardrobe route.
    context.go('/wardrobe');
  }

  // Reusable heading style.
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

  // Reusable button style.
  Widget actionButton(
    String title,
    VoidCallback onPressed,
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

  // Dispose the controller when the page is removed.
  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Appcolors.beige,

      body: Row(
        children: [

          // Common sidebar.
          const WardrobeSidebar(),

          // Main Add Item content.
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 5, 20, 20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // PAGE HEADING.
                  const Text(
                    'Add item',
                    style: TextStyle(
                      fontFamily: 'Gelasio',
                      fontSize: 25,

                    ),
                  ),

                  // const Divider(color: Colors.black26),

                  const SizedBox(height: 20),

                  // Responsive page layout.
                  LayoutBuilder(
                    builder: (context, constraints) {

                      final isWide = constraints.maxWidth > 650;

                      // IMAGE SECTION.
                      Widget imageSection = Column(
                        children: [

                          sectionTitle('Add image'),

                          const SizedBox(height: 20),

                          // Enlarged image preview box.
                          GestureDetector(
                            onTap: pickImage,
                            child: Container(
                              width: 280,
                              height: 280,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE3E0DE),
                                borderRadius: BorderRadius.circular(7),
                              ),

                              child: imageBytes == null

                                  // Placeholder before image upload.
                                  ? const Icon(
                                      Icons.add_photo_alternate_outlined,
                                      size: 50,
                                      color: Colors.grey,
                                    )

                                  // Uploaded image preview.
                                  : ClipRRect(
                                      borderRadius:
                                          BorderRadius.circular(7),
                                      child: Image.memory(
                                        imageBytes!,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          actionButton('Add', pickImage),
                        ],
                      );

                      // ITEM DETAILS SECTION.
                      Widget detailsSection = Container(
                        width:40,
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

                            const Text(
                              'category *',
                              style: TextStyle(fontSize: 18),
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
                                    borderRadius:
                                        BorderRadius.circular(12),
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
                                      ),
                                    ),
                                  );
                                }).toList(),

                                // Updates selected category.
                                onChanged: (value) {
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

                            // Optional description field.
                            TextField(
                              controller: descriptionController,
                              maxLines: 4,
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

                            // Saves the uploaded clothing item.
                            Center(
                              child: actionButton(
                                'Save',
                                saveItem,
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Opens the wardrobe page.
                            Center(
                              child: actionButton(
                                'Go to Wardrobe',
                                goToWardrobe,
                              ),
                            ),
                          ],
                        ),
                      );

                      // WIDE SCREEN: SIDE-BY-SIDE LAYOUT.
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

                      // SMALL SCREEN: VERTICAL LAYOUT.
                      return Column(
                        children: [
                          imageSection,
                          const SizedBox(height: 25),
                          detailsSection,
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
