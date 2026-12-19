import 'package:flutter/material.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/pages/sidebar_pg.dart';
import 'package:elan/data/saved_looks_store.dart';

// ====== Outfit images: assets/outfits/out01.png, out02.png ... ======
// Kitni images hain woh yahan likh de (out01 se out?? tak)
const int outfitImageCount = 7;
// ====================================================================

// Chips / cards ke colours (agar Appcolors mai hain to unse replace kar sakti hai)
const Color _chipColor = Color(0xFF6B4A4F);
const Color _cardColor = Color(0xFFD9C6BA);

const List<String> _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

// Ek din ka data
class PlanDay {
  final DateTime date;
  final String event; // user ne us din ka jo schedule likha
  final String outfitImage;
  final bool isSaved;

  PlanDay({
    required this.date,
    required this.event,
    required this.outfitImage,
    this.isSaved = false,
  });

  String get dayLabel => date.day.toString().padLeft(2, '0'); // "06"
  String get fullLabel => '$dayLabel-${_months[date.month - 1]}'; // "06-December"

  PlanDay copyWith({String? outfitImage, bool? isSaved}) => PlanDay(
        date: date,
        event: event,
        outfitImage: outfitImage ?? this.outfitImage,
        isSaved: isSaved ?? this.isSaved,
      );
}

String _imagePath(int index) {
  // index 0 -> out01.png, 1 -> out02.png ...
  final n = (index % outfitImageCount) + 1;
  return 'assets/outfits/out${n.toString().padLeft(2, '0')}.png';
}

class PlannerPg extends StatefulWidget {
  // User ne jo dates aur events select kiye the (LoadingFlowPg se aata hai)
  final Map<DateTime, String> schedule;
  const PlannerPg({super.key, required this.schedule});

  @override
  State<PlannerPg> createState() => _PlannerPgState();
}

class _PlannerPgState extends State<PlannerPg> {
  int selected = 0;
  late List<PlanDay> week;

  @override
  void initState() {
    super.initState();
    // Dates ko sort karo aur har din ke liye ek outfit lagao.
    // Backend judne pe yahan API se aaye outfits lagana.
    final dates = widget.schedule.keys.toList()..sort();
    week = List.generate(dates.length, (i) {
      return PlanDay(
        date: dates[i],
        event: widget.schedule[dates[i]] ?? '',
        outfitImage: _imagePath(i),
      );
    });
  }

  void shuffleOutfit() {
    // Abhi: random-jaisa next image. Backend aane pe naya outfit API se.
    setState(() {
      final d = week[selected];
      final currentNo = int.tryParse(
              d.outfitImage.split('out').last.replaceAll('.png', '')) ??
          1;
      week[selected] = d.copyWith(outfitImage: _imagePath(currentNo + 2));
    });
  }

  void toggleSave() {
    final d = week[selected];
    final store = SavedLooksStore.instance;
    final wasSaved = store.contains(d.outfitImage);
    store.toggle(d.outfitImage, label: d.fullLabel);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
        wasSaved ? 'Removed from Saved Looks' : 'Added to Saved Looks',
        style: const TextStyle(fontFamily: 'Gelasio'),
      ),
      backgroundColor: Appcolors.maroon,
      duration: const Duration(seconds: 1),
    ));
  }

  @override
  Widget build(BuildContext context) {
    // Agar schedule khaali hai
    if (week.isEmpty) {
      return Scaffold(
        backgroundColor: Appcolors.beige,
        body: Row(
          children: const [
            ElanSidebar(selectedIndex: 3),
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
      backgroundColor: Appcolors.beige,
      body: Row(
        children: [
          const ElanSidebar(selectedIndex: 3),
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
                              fontFamily: 'Gelasio',
                              fontSize: 18,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _dateChips(),
                          const SizedBox(height: 24),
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

  // Baaki pages jaisa header: title left, neeche white divider
  Widget _header() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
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

  // User ki select ki hui dates ke chips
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
            final isSel = i == selected;
            return GestureDetector(
              onTap: () => setState(() => selected = i),
              child: Container(
                width: 44,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSel ? Appcolors.maroon : _chipColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  week[i].dayLabel,
                  style: const TextStyle(
                      fontFamily: 'Gelasio', color: Colors.white, fontSize: 13),
                ),
              ),
            );
          }),
        ),
      );

  Widget _outfitSection(PlanDay d) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Left: outfit card
          Container(
            width: 220,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(d.fullLabel,
                    style: const TextStyle(fontFamily: 'Gelasio', fontSize: 12)),
                if (d.event.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      d.event,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Gelasio',
                        fontSize: 10,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 320,
                  child: Image.asset(
                    d.outfitImage,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.checkroom, size: 80),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          // Right: buttons
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _actionBtn(Icons.shuffle, 'shuffle outfit', shuffleOutfit),
                    const SizedBox(width: 10),
                    _actionBtn(
                      SavedLooksStore.instance.contains(d.outfitImage)
                          ? Icons.favorite
                          : Icons.favorite_border,
                      'Add to Saves',
                      toggleSave,
                    ),
                    const SizedBox(width: 10),
                    _actionBtn(Icons.calendar_month, 'change Schedule', () {
                      context.go('/planner');
                    }),
                  ],
                ),
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: () {
                    context.go('/planner');
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Appcolors.maroon,
                    side: const BorderSide(color: Appcolors.maroon),
                  ),
                  child: const Text("Add Next week's schedule",
                      style: TextStyle(fontFamily: 'Gelasio')),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _actionBtn(IconData icon, String label, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 72,
          padding: const EdgeInsets.symmetric(vertical: 10),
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
                    fontFamily: 'Gelasio', color: Colors.white, fontSize: 9),
              ),
            ],
          ),
        ),
      );
}