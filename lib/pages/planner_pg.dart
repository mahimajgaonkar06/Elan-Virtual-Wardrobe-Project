
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:elan/theme/app_colors.dart';
import 'package:elan/pages/sidebar_pg.dart';
import 'package:elan/models/clothing_item.dart';
import 'package:elan/data/wardrobe_store.dart';
import 'package:elan/data/saved_looks_store.dart';
import 'package:elan/data/fashion_api.dart';

const Color _chipColor = Color(0xFF6B4A4F);
const Color _cardColor = Color(0xFFD9C6BA);

const List<String> _months = [
  'January', 'February', 'March', 'April',
  'May', 'June', 'July', 'August',
  'September', 'October', 'November', 'December',
];

class PlanDay {
  final DateTime date;
  final String event;
  List<ClothingItem> outfit;
  int score;
  Map<String, dynamic> components;
  bool isSaved;
  bool recommendationRequested;

  PlanDay({
    required this.date,
    required this.event,
    this.outfit = const [],
    this.score = 0,
    this.components = const {},
    this.isSaved = false,
    this.recommendationRequested = false,
  });

  String get dayLabel => date.day.toString().padLeft(2, '0');

  String get fullLabel => '$dayLabel-${_months[date.month - 1]}';
}

class PlannerPg extends StatefulWidget {
  final Map<DateTime, String> schedule;

  const PlannerPg({
    super.key,
    required this.schedule,
  });

  @override
  State<PlannerPg> createState() => _PlannerPgState();
}

class _PlannerPgState extends State<PlannerPg> {
  int selected = 0;
  late List<PlanDay> week;

  bool loading = false;
  String? errorMessage;

  String palette = '';
  String bodyShape = '';

  @override
  void initState() {
    super.initState();

    final dates = widget.schedule.keys.toList()..sort();

    week = dates.map((date) {
      return PlanDay(
        date: date,
        event: widget.schedule[date] ?? '',
      );
    }).toList();

    WardrobeStore.instance.ensureLoaded();
  }

  // Generate recommendations for every scheduled day.
  Future<void> generateRecommendation() async {
    if (loading || week.isEmpty) return;

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      await WardrobeStore.instance.ensureLoaded();

      if (!mounted) return;

      final wardrobe = WardrobeStore.instance.items;

      if (wardrobe.isEmpty) {
        setState(() {
          errorMessage = 'Add clothes to your Wardrobe first.';
        });
        return;
      }

      int generated = 0;
      int unavailable = 0;

      // Generate one outfit for each day that has an event.
      for (final day in week) {
        if (day.event.trim().isEmpty) continue;

        try {
          final results = await FashionApi.recommend(
            wardrobe: wardrobe,
            occasion: day.event,
            palette: palette,
            bodyShape: bodyShape,
          );

          if (!mounted) return;

          if (results.isEmpty) {
            setState(() {
              day.outfit = [];
              day.score = 0;
              day.components = {};
              day.isSaved = false;
              day.recommendationRequested = true;
            });

            unavailable++;
            continue;
          }

          // Use the first recommendation returned by the API.
          setState(() {
            applyRecommendation(day, results.first);
            day.recommendationRequested = true;
          });

          if (day.outfit.isEmpty) {
            unavailable++;
          } else {
            generated++;
          }
        } catch (e) {
          if (!mounted) return;

          setState(() {
            day.outfit = [];
            day.score = 0;
            day.components = {};
            day.recommendationRequested = true;
          });

          unavailable++;
        }
      }

      if (!mounted) return;

      setState(() {
        if (generated == 0) {
          errorMessage =
              'No suitable outfits found. Check the Suitable For '
              'occasions of your wardrobe items.';
        } else if (unavailable > 0) {
          errorMessage =
              '$generated outfit(s) generated. '
              '$unavailable day(s) have no suitable outfit.';
        } else {
          errorMessage = '$generated outfits generated successfully!';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  // Apply only items that match the day's exact occasion.
  void applyRecommendation(
    PlanDay day,
    Map<String, dynamic> recommendation,
  ) {
    final ids = List<String>.from(
      recommendation['item_ids'] ?? [],
    );

    final actualItems = WardrobeStore.instance.items.where((item) {
      final matchesId = ids.contains(item.id);

      final matchesOccasion = item.suitableFor.any(
        (occasion) =>
            occasion.trim().toLowerCase() ==
            day.event.trim().toLowerCase(),
      );

      return matchesId && matchesOccasion;
    }).toList();

    day.outfit = actualItems;
    day.score = (recommendation['score'] as num?)?.toInt() ?? 0;

    day.components = Map<String, dynamic>.from(
      recommendation['components'] ?? {},
    );

    day.isSaved = actualItems.isNotEmpty &&
        SavedLooksStore.instance.contains(actualItems);
  }

  // Shuffle the currently selected day's outfit.
  Future<void> shuffleOutfit() async {
    if (loading || week.isEmpty) return;

    final day = week[selected];

    if (!day.recommendationRequested || day.outfit.isEmpty) {
      await generateRecommendation();
      return;
    }

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      await WardrobeStore.instance.ensureLoaded();

      final results = await FashionApi.recommend(
        wardrobe: WardrobeStore.instance.items,
        occasion: day.event,
        palette: palette,
        bodyShape: bodyShape,
      );

      if (!mounted) return;

      if (results.isEmpty) {
        setState(() {
          errorMessage = 'No other outfit found for this occasion.';
        });
        return;
      }

      final currentIds = day.outfit.map((item) => item.id).toSet();

      final alternatives = results.where((result) {
        final ids = List<String>.from(result['item_ids'] ?? []);
        final newIds = ids.toSet();

        return newIds.difference(currentIds).isNotEmpty ||
            currentIds.difference(newIds).isNotEmpty;
      }).toList();

      if (alternatives.isEmpty) {
        setState(() {
          errorMessage = 'No alternative combination found.';
        });
        return;
      }

      setState(() {
        applyRecommendation(day, alternatives.first);

        if (day.outfit.isEmpty) {
          errorMessage = 'No suitable outfit found for this occasion.';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  // Save or remove the selected day's outfit.
  void toggleSave() {
    if (week.isEmpty) return;

    final day = week[selected];

    if (day.outfit.isEmpty) {
      showMessage('No outfit available to save.');
      return;
    }

    SavedLooksStore.instance.toggle(
      day.outfit,
      label: 'Planner - ${day.event}',
    );

    setState(() {
      day.isSaved = SavedLooksStore.instance.contains(day.outfit);
    });

    showMessage(
      day.isSaved
          ? 'Look saved successfully!'
          : 'Look removed from Saves.',
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void openChangeSchedule() {
    context.push(
      '/planner-schedule',
      extra: widget.schedule,
    );
  }

  void openNextWeekSchedule() {
    context.push('/planner-schedule');
  }

  @override
  Widget build(BuildContext context) {
    if (week.isEmpty) {
      return Scaffold(
        body: Row(
          children: const [
            ElanSidebar(selectedIndex: 2),
            Expanded(
              child: ColoredBox(
                color: Appcolors.beige,
                child: Center(child: Text('No schedule found')),
              ),
            ),
          ],
        ),
      );
    }

    final current = week[selected];

    return Scaffold(
      body: Row(
        children: [
          const ElanSidebar(selectedIndex: 2),
          Expanded(
            child: Container(
              color: Appcolors.beige,
              child: Column(
                children: [
                  _header(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          const Text(
                            'Your Outfits for this week',
                            style: TextStyle(
                              fontSize: 18,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _dateChips(),
                          const SizedBox(height: 22),

                          // Main recommendation button stays above the preview.
                          _recommendationButton(),

                          const SizedBox(height: 18),

                          if (loading)
                            const Padding(
                              padding: EdgeInsets.all(15),
                              child: CircularProgressIndicator(),
                            ),

                          if (errorMessage != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: 14,
                              ),
                              child: Text(
                                errorMessage!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: errorMessage!.contains(
                                    'successfully',
                                  )
                                      ? Colors.green.shade800
                                      : Appcolors.maroon,
                                  fontSize: 13,
                                ),
                              ),
                            ),

                          _outfitSection(current),
                        ],
                      ),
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

  Widget _header() => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 10,
        ),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Appcolors.maroon,
              width: 0.5,
            ),
          ),
        ),
        child: const Text(
          'Weekly Planner',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      );

  Widget _recommendationButton() {
    return SizedBox(
      width: 310,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: loading ? null : generateRecommendation,
        icon: const Icon(Icons.auto_awesome, size: 21),
        label: const Text(
          'Get Recommendation',
          style: TextStyle(
            fontFamily: 'Gelasio',
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Appcolors.maroon,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Appcolors.maroon.withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget _dateChips() => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: List.generate(week.length, (i) {
            final isSelected = i == selected;

            return GestureDetector(
              onTap: () {
                setState(() {
                  selected = i;
                  errorMessage = null;
                });
              },
              child: Container(
                width: 44,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? Appcolors.maroon : _chipColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  week[i].dayLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
              ),
            );
          }),
        ),
      );

  // Sort clothes so the top appears above the bottom.
  List<ClothingItem> orderedOutfit(List<ClothingItem> outfit) {
    const order = [
      'top',
      'jacket',
      'dress',
      'bottom',
      'footwear',
      'bag',
      'accessories',
    ];

    final result = List<ClothingItem>.from(outfit);

    result.sort((a, b) {
      final aIndex = order.indexOf(a.category.toLowerCase());
      final bIndex = order.indexOf(b.category.toLowerCase());

      return (aIndex == -1 ? 99 : aIndex)
          .compareTo(bIndex == -1 ? 99 : bIndex);
    });

    return result;
  }

  // Show clothing images vertically.
  Widget _outfitPreview(PlanDay day) {
    if (!day.recommendationRequested) {
      return const SizedBox(
        height: 280,
        child: Center(
          child: Text(
            'Click Get Recommendation\nto find your best outfit.',
            textAlign: TextAlign.center,
            style: TextStyle(fontStyle: FontStyle.italic),
          ),
        ),
      );
    }

    if (day.outfit.isEmpty) {
      return const SizedBox(
        height: 280,
        child: Center(
          child: Text(
            'No suitable outfit available\nfor this occasion.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final items = orderedOutfit(day.outfit);

    return Column(
      children: items.map((item) {
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Appcolors.beige.withOpacity(0.55),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 155,
                child: Image.memory(
                  item.image,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                item.category,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (item.colour.trim().isNotEmpty)
                Text(
                  item.colour,
                  style: const TextStyle(fontSize: 10),
                ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _outfitSection(PlanDay day) => LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 650;

          final outfitCard = Container(
            width: narrow ? double.infinity : 280,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Text(
                  day.fullLabel,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (day.event.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      day.event,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                _outfitPreview(day),
              ],
            ),
          );

          final actions = Container(
            width: narrow ? double.infinity : 190,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                _actionBtn(
                  Icons.shuffle,
                  'Shuffle Outfit',
                  loading ? null : shuffleOutfit,
                ),
                const SizedBox(height: 12),
                _actionBtn(
                  day.isSaved
                      ? Icons.favorite
                      : Icons.favorite_border,
                  day.isSaved ? 'Saved' : 'Add to Saves',
                  day.outfit.isEmpty ? null : toggleSave,
                ),
                const SizedBox(height: 12),
                _actionBtn(
                  Icons.calendar_month,
                  'Change Schedule',
                  openChangeSchedule,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: openNextWeekSchedule,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Appcolors.maroon,
                      side: const BorderSide(
                        color: Appcolors.maroon,
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                      ),
                    ),
                    child: const Text(
                      "Add Next Week's Schedule",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ),
              ],
            ),
          );

          if (narrow) {
            return Column(
              children: [
                outfitCard,
                const SizedBox(height: 16),
                actions,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              outfitCard,
              const SizedBox(width: 18),
              actions,
            ],
          );
        },
      );

  // Full-width vertical action button.
  Widget _actionBtn(
    IconData icon,
    String label,
    VoidCallback? onTap,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: _chipColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _chipColor.withOpacity(0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 19),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
