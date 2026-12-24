import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/pages/sidebar_pg.dart';
import 'package:elan/data/saved_looks_store.dart';
import 'package:elan/data/wardrobe_store.dart';
import 'package:elan/models/clothing_item.dart';
import 'package:elan/services/outfit_api.dart';
import 'package:elan/data/occassion_opt.dart';

const Color _cardColor = Color(0xFFD9C6BA);
const Color _chipColor = Color(0xFF6B4A4F);

const List<String> _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

// Ek din ka plan: event + us event ke liye saari valid outfit combinations.
class PlanDay {
  final DateTime date;
  final String event;

  // API se aayi saari outfit options (poori wardrobe se).
  List<List<ClothingItem>> options = [];

  // Abhi kaun si option dikh rahi hai.
  int index = 0;

  bool loading = true;
  String? error;

  PlanDay({
    required this.date,
    required this.event,
  });

  // Abhi dikhne wali outfit.
  List<ClothingItem> get outfit =>
      options.isEmpty ? const [] : options[index];

  String get dayLabel => date.day.toString().padLeft(2, '0');

  String get fullLabel => '$dayLabel-${_months[date.month - 1]}';

  String get outfitId {
    final ids = outfit.map((item) => item.id).toList()..sort();
    return ids.join('_');
  }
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

  // Same event ke liye API ek hi baar call hoti hai.
  final Map<String, Future<List<List<ClothingItem>>>> _cache = {};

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

    _generateAll();
  }

  String _key(PlanDay day) => day.event.trim().toLowerCase();

  // Saare dino ke liye outfits generate karo.
  Future<void> _generateAll() async {
    // Wardrobe Supabase se load hona zaroori hai.
    await WardrobeStore.instance.ensureLoaded();
    if (!mounted) return;

    // Same event wale alag dino ko alag outfit se start karne ke liye.
    final seen = <String, int>{};

    for (final day in week) {
      final key = _key(day);
      final occurrence = seen[key] ?? 0;
      seen[key] = occurrence + 1;

      _loadDay(day, occurrence);
    }
  }

  Future<void> _loadDay(PlanDay day, int occurrence) async {
    final key = _key(day);

    setState(() {
      day.loading = true;
      day.error = null;
    });

    try {
      final options = await (_cache[key] ??= _fetchOptions(day.event));
      if (!mounted) return;

      setState(() {
        day.options = options;
        day.index = options.isEmpty ? 0 : occurrence % options.length;
        day.loading = false;
      });
    } catch (e) {
      _cache.remove(key); // retry pe dobara call ho
      if (!mounted) return;

      setState(() {
        day.error = 'Could not generate outfits. Check your connection.';
        day.loading = false;
      });
    }
  }

  // Poori wardrobe bhejo, API event ke rules ke hisaab se combinations de.
  // Selects the most relevant wardrobe items for the chosen event.
Future<List<List<ClothingItem>>> _fetchOptions(String event) async {
  final items = WardrobeStore.instance.items;

  if (items.isEmpty) return [];

  // Checks whether the selected clothes can form a basic outfit.
  bool hasOutfitCoverage(List<ClothingItem> clothes) {
    final categories = clothes.map((item) => item.category.toLowerCase()).toSet();

    return categories.contains('dress') ||
        (categories.contains('top') && categories.contains('bottom'));
  }

  // First preference: exact event matches.
  final exactMatches = items.where((item) {
    return item.suitableFor.any(
      (occasion) => occasion.toLowerCase() == event.toLowerCase(),
    );
  }).toList();

  // Second preference: clothes tagged for related events.
  final relatedEvents = OccasionOptions.relatedTo(event);

  final relatedMatches = items.where((item) {
    return item.suitableFor.any(
      (occasion) => relatedEvents.any(
        (related) => related.toLowerCase() == occasion.toLowerCase(),
      ),
    );
  }).toList();

  // Prefer exact matches if they can form an outfit.
  List<ClothingItem> selectedItems;

  if (exactMatches.isNotEmpty && hasOutfitCoverage(exactMatches)) {
    selectedItems = exactMatches;
  } else if (relatedMatches.isNotEmpty &&
      hasOutfitCoverage(relatedMatches)) {
    selectedItems = relatedMatches;
  } else {
    // Final fallback: use the entire wardrobe.
    selectedItems = items;
  }

  final combos = await OutfitApi.generate(
    event: event,
    items: selectedItems,
  );

  final byId = {
    for (final item in items) item.id: item,
  };

  return combos
      .map((combo) =>
          combo.map((id) => byId[id]).whereType<ClothingItem>().toList())
      .where((combo) => combo.isNotEmpty)
      .toList();
}
  // Shuffle: us event ki saari combinations me se agli dikhao.
  void shuffleOutfit() {
    if (week.isEmpty) return;

    final day = week[selected];

    if (day.loading) return;

    if (day.options.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No more combinations for this event'),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    setState(() {
      day.index = (day.index + 1) % day.options.length;
    });
  }

  void toggleSave() {
    final day = week[selected];

    if (day.outfit.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No outfit available to save')),
      );
      return;
    }

    final store = SavedLooksStore.instance;
    final wasSaved = store.contains(day.outfitId);

    store.toggle(day.outfit, label: day.fullLabel);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasSaved ? 'Removed from Saved Looks' : 'Added to Saved Looks',
          style: const TextStyle(fontFamily: 'Gelasio'),
        ),
        backgroundColor: Appcolors.maroon,
        duration: const Duration(seconds: 1),
      ),
    );

    setState(() {});
  }

  void changeSchedule() {
    final schedule = <DateTime, String>{};

    for (final day in week) {
      schedule[DateTime(day.date.year, day.date.month, day.date.day)] =
          day.event;
    }

    context.go('/planner', extra: schedule);
  }

  void addNextWeek() {
    context.go('/planner');
  }

  Widget _header() => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, 15, 20, 10),
            child: Text(
              'Weekly Planner',
              style: TextStyle(fontFamily: 'Gelasio', fontSize: 23),
            ),
          ),
          Divider(color: Colors.white),
        ],
      );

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
              onTap: () => setState(() => selected = i),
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
                    fontFamily: 'Gelasio',
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
              ),
            );
          }),
        ),
      );

  Widget _outfitImage(ClothingItem item) => Container(
        width: 125,
        height: 175,
        margin: const EdgeInsets.all(6),
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Appcolors.beige,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Expanded(
              child: Image.memory(
                item.image,
                fit: BoxFit.contain,
                width: double.infinity,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.checkroom, size: 45),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              item.category,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Gelasio',
                fontSize: 11,
              ),
            ),
          ],
        ),
      );

  // Outfit card ke andar ka content: loading / error / empty / outfit.
  Widget _outfitBody(PlanDay day) {
    if (day.loading) {
      return Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            const CircularProgressIndicator(color: Appcolors.maroon),
            const SizedBox(height: 14),
            Text(
              'Styling your ${day.event} look...',
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'Gelasio', fontSize: 12),
            ),
          ],
        ),
      );
    }

    if (day.error != null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(day.error!, textAlign: TextAlign.center),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => _loadDay(day, 0),
              style: ElevatedButton.styleFrom(
                backgroundColor: Appcolors.maroon,
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (day.options.isEmpty) {
      final wardrobeEmpty = WardrobeStore.instance.isEmpty;

      return Padding(
        padding: const EdgeInsets.all(30),
        child: Text(
          wardrobeEmpty
              ? 'Add clothes to your wardrobe to generate outfits.'
              : 'No suitable outfit found for "${day.event}". '
                  'Try adding more clothes to your wardrobe.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          children: day.outfit.map(_outfitImage).toList(),
        ),
        const SizedBox(height: 6),
        Text(
          'Outfit ${day.index + 1} of ${day.options.length}',
          style: const TextStyle(fontSize: 11, color: Colors.black54),
        ),
      ],
    );
  }

  Widget _outfitSection(PlanDay day) => LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 650;

          final outfitCard = Container(
            width: narrow ? double.infinity : 430,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  day.fullLabel,
                  style: const TextStyle(
                    fontFamily: 'Gelasio',
                    fontSize: 13,
                  ),
                ),
                if (day.event.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    day.event,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Gelasio',
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                _outfitBody(day),
              ],
            ),
          );

          final actions = Container(
            width: narrow ? double.infinity : 220,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _actionBtn(Icons.shuffle, 'Shuffle outfit', shuffleOutfit),
                    _actionBtn(
                      SavedLooksStore.instance.contains(day.outfitId)
                          ? Icons.favorite
                          : Icons.favorite_border,
                      'Add to Saves',
                      toggleSave,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _actionBtn(
                  Icons.edit_calendar,
                  'Change Schedule',
                  changeSchedule,
                  fullWidth: true,
                ),
                const SizedBox(height: 8),
                _actionBtn(
                  Icons.add,
                  "Add Next Week's Schedule",
                  addNextWeek,
                  fullWidth: true,
                ),
              ],
            ),
          );

          if (narrow) {
            return Column(
              children: [
                outfitCard,
                const SizedBox(height: 14),
                actions,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: outfitCard),
              const SizedBox(width: 16),
              actions,
            ],
          );
        },
      );

  Widget _actionBtn(
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool fullWidth = false,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: fullWidth ? double.infinity : 88,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
          decoration: BoxDecoration(
            color: _chipColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Gelasio',
                  color: Colors.white,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (week.isEmpty) {
      return Scaffold(
        backgroundColor: Appcolors.beige,
        body: Row(
          children: [
            const ElanSidebar(selectedIndex: 3),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('No schedule found'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: addNextWeek,
                      child: const Text('Plan your week'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Appcolors.beige,
      body: Row(
        children: [
          const ElanSidebar(selectedIndex: 3),
          Expanded(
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
                            fontFamily: 'Gelasio',
                            fontSize: 18,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _dateChips(),
                        const SizedBox(height: 24),
                        _outfitSection(week[selected]),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}