
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';

import 'package:elan/models/clothing_item.dart';
import 'package:elan/data/wardrobe_store.dart';
import 'package:elan/data/occassion_opt.dart';
import 'package:elan/widgets/elan_page_shell.dart';

class AddItemPage extends StatefulWidget {
  const AddItemPage({super.key});

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  Uint8List? imageBytes;

  String? selectedCategory;

  final Set<String> selectedSuitableFor = {};

  bool saving = false;

  final TextEditingController descriptionController =
      TextEditingController();

  final List<String> categories = [
    'Top',
    'Bottom',
    'Dress',
    'Jacket',
    'Footwear',
    'Bag',
    'Accessories',
  ];

  // Pick image.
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

  // Save item.
  Future<void> saveItem() async {
    debugPrint('SAVE BUTTON PRESSED');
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

    final item = ClothingItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      image: imageBytes!,
      category: selectedCategory!,
      description: descriptionController.text.trim(),
      suitableFor: selectedSuitableFor.toList(),
    );
    debugPrint('Saving suitable_for: $selectedSuitableFor');
    setState(() {
      saving = true;
    });

    try {
      await WardrobeStore.instance.addItem(item);

      if (!mounted) return;

      setState(() {
        imageBytes = null;
        selectedCategory = null;
        selectedSuitableFor.clear();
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

  // Navigate to wardrobe.
  void goToWardrobe() {
    if (WardrobeStore.instance.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least one item first.'),
        ),
      );
      return;
    }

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

 
  
  // Open one occasion group's multi-select dialog.
 
  // Open one occasion group's multi-select dialog.
  Future<void> openOccasionGroup(
    String groupName,
    List<String> occasions,
  ) async {
    final temporarySelection = Set<String>.from(
      selectedSuitableFor,
    );

    final result = await showDialog<Set<String>>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            final allSelected = occasions.every(
              temporarySelection.contains,
            );

            return AlertDialog(
              backgroundColor: Appcolors.buttonBeige,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              title: Text(
                groupName,
                style: TextStyle(
                  fontFamily: 'Gelasio',
                  color: Appcolors.maroon,
                  fontSize: 19,
                ),
              ),
              content: SizedBox(
                width: 320,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxHeight: 350,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CheckboxListTile(
                          value: allSelected,
                          title: const Text(
                            'Select All',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          activeColor: Appcolors.maroon,
                          controlAffinity:
                              ListTileControlAffinity.leading,
                          onChanged: (checked) {
                            dialogSetState(() {
                              if (checked == true) {
                                temporarySelection.addAll(occasions);
                              } else {
                                temporarySelection.removeAll(occasions);
                              }
                            });
                          },
                        ),
                        const Divider(),
                        ...occasions.map((occasion) {
                          return CheckboxListTile(
                            value: temporarySelection.contains(occasion),
                            title: Text(
                              occasion,
                              style: const TextStyle(fontSize: 13),
                            ),
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            activeColor: Appcolors.maroon,
                            controlAffinity:
                                ListTileControlAffinity.leading,
                            onChanged: (checked) {
                              dialogSetState(() {
                                if (checked == true) {
                                  temporarySelection.add(occasion);
                                } else {
                                  temporarySelection.remove(occasion);
                                }
                              });
                            },
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Appcolors.maroon,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(
                      dialogContext,
                      Set<String>.from(temporarySelection),
                    );
                  },
                  child: const Text('Done'),
                ),
              ],
            );
          },
        );
      },
    );

    // Update the main Add Item page after the dialog closes.
    if (!mounted || result == null) return;

    setState(() {
      selectedSuitableFor
        ..removeWhere(occasions.contains)
        ..addAll(result);
    });

    debugPrint('Selected occasions: $selectedSuitableFor');
  }


  // One category dropdown-style button.
  Widget occasionGroupButton(
    String groupName,
    List<String> occasions,
  ) {
    final selectedCount = occasions
        .where(selectedSuitableFor.contains)
        .length;

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: saving
            ? null
            : () => openOccasionGroup(groupName, occasions),
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFF78645F),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 13,
          ),
          side: BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                groupName,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (selectedCount > 0)
              Container(
                margin: const EdgeInsets.only(right: 5),
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$selectedCount',
                  style: TextStyle(
                    color: Appcolors.maroon,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const Icon(
              Icons.keyboard_arrow_down,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  // Two-column occasion category layout.
  Widget suitableForSection() {
    final groups = OccasionOptions.groups.entries.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Suitable For',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 5),

        const Text(
          'Choose the occasions for this item.',
          style: TextStyle(
            fontSize: 11,
            color: Colors.black54,
          ),
        ),

        const SizedBox(height: 12),

        // Two category buttons in each row.
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: groups.length,
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 9,
            mainAxisExtent: 43,
          ),
          itemBuilder: (context, index) {
            final group = groups[index];

            return occasionGroupButton(
              group.key,
              group.value,
            );
          },
        ),

        // Selected occasions.
        if (selectedSuitableFor.isNotEmpty) ...[
          const SizedBox(height: 12),

          const Text(
            'Selected occasions',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 7),

          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: selectedSuitableFor.map((occasion) {
              return Container(
                padding: const EdgeInsets.only(
                  left: 10,
                  right: 5,
                  top: 5,
                  bottom: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Appcolors.maroon.withOpacity(0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      occasion,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: saving
                          ? null
                          : () {
                              setState(() {
                                selectedSuitableFor.remove(occasion);
                              });
                            },
                      child: Icon(
                        Icons.close,
                        size: 14,
                        color: Appcolors.maroon,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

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

                // Image section.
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

                // Item details section.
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
                          onChanged: saving
                              ? null
                              : (value) {
                                  setState(() {
                                    selectedCategory = value;
                                  });
                                },
                        ),
                      ),

                      const SizedBox(height: 20),

                      suitableForSection(),

                      const SizedBox(height: 20),

                      const Text(
                        'description (optional)',
                        style: TextStyle(fontSize: 15),
                      ),

                      const SizedBox(height: 7),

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

                      Center(
                        child: actionButton(
                          saving ? 'Saving...' : 'Save',
                          saving ? null : saveItem,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Center(
                        child: actionButton(
                          'Go to Wardrobe',
                          saving ? null : goToWardrobe,
                        ),
                      ),
                    ],
                  ),
                );

                // Wide screen.
                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: imageSection),
                      const SizedBox(width: 15),
                      Expanded(child: detailsSection),
                    ],
                  );
                }

                // Small screen.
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
