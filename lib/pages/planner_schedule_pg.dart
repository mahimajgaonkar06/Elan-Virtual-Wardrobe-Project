
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/pages/sidebar_pg.dart';

const Color _cardColor = Color(0xFFD9C6BA);
const Color _fieldColor = Color(0xFFE8DAD0);

const List<String> _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

const List<String> _weekdays = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday',
  'Friday', 'Saturday', 'Sunday',
];

class PlannerSchedulePg extends StatefulWidget {
  final Map<DateTime, String> initialSchedule;

  const PlannerSchedulePg({
    super.key,
    this.initialSchedule = const {},
  });

  @override
  State<PlannerSchedulePg> createState() => _PlannerSchedulePgState();
}

class _PlannerSchedulePgState extends State<PlannerSchedulePg> {
  late DateTime startDate;

  final List<TextEditingController> controllers =
      List.generate(7, (_) => TextEditingController());

  bool get isEditing => widget.initialSchedule.isNotEmpty;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    startDate = DateTime(now.year, now.month, now.day);

    if (widget.initialSchedule.isNotEmpty) {
      final dates = widget.initialSchedule.keys.toList()..sort();
      startDate = DateTime(dates.first.year, dates.first.month, dates.first.day);

      for (int i = 0; i < 7; i++) {
        final date = dateAt(i);
        controllers[i].text = widget.initialSchedule.entries
            .where((entry) =>
                entry.key.year == date.year &&
                entry.key.month == date.month &&
                entry.key.day == date.day)
            .map((entry) => entry.value)
            .firstOrNull ?? '';
      }
    }
  }

  @override
  void dispose() {
    for (final controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  DateTime dateAt(int i) => startDate.add(Duration(days: i));

  String label(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}-${_months[date.month - 1]} '
      '(${_weekdays[date.weekday - 1]})';

  Future<void> pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked == null) return;

    final newStart = DateTime(picked.year, picked.month, picked.day);

    // Preserve existing event text when the start date changes.
    final oldEntries = <DateTime, String>{};
    for (int i = 0; i < 7; i++) {
      final text = controllers[i].text.trim();
      if (text.isNotEmpty) oldEntries[dateAt(i)] = text;
    }

    setState(() {
      startDate = newStart;

      for (int i = 0; i < 7; i++) {
        final date = dateAt(i);
        controllers[i].text = oldEntries.entries
                .where((entry) =>
                    entry.key.year == date.year &&
                    entry.key.month == date.month &&
                    entry.key.day == date.day)
                .map((entry) => entry.value)
                .firstOrNull ??
            '';
      }
    });
  }

  void save() {
    final Map<DateTime, String> schedule = {};

    for (int i = 0; i < 7; i++) {
      final text = controllers[i].text.trim();
      if (text.isNotEmpty) {
        schedule[dateAt(i)] = text;
      }
    }

    if (schedule.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one event')),
      );
      return;
    }

    context.go('/loading-flow', extra: schedule);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolors.beige,
      body: Row(
        children: [
          const ElanSidebar(selectedIndex: 3),
          Expanded(
            child: Container(
              color: Appcolors.beige,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 650),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEditing ? 'Change your schedule' : 'Plan your week',
                          style: const TextStyle(
                            fontFamily: 'Gelasio',
                            fontSize: 22,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 18),

                        InkWell(
                          onTap: pickStartDate,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _cardColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_month,
                                    color: Appcolors.maroon),
                                const SizedBox(width: 10),
                                Expanded(child: Text('Start date: ${label(startDate)}')),
                                const Text(
                                  'change',
                                  style: TextStyle(
                                    decoration: TextDecoration.underline,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),

                        for (int i = 0; i < 7; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 170,
                                  child: Text(
                                    label(dateAt(i)),
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                                Expanded(
                                  child: TextField(
                                    controller: controllers[i],
                                    decoration: InputDecoration(
                                      hintText: 'e.g. College, Date night, Wedding',
                                      hintStyle: const TextStyle(fontSize: 11),
                                      isDense: true,
                                      filled: true,
                                      fillColor: _fieldColor,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(height: 16),
                        Center(
                          child: ElevatedButton(
                            onPressed: save,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Appcolors.maroon,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 14,
                              ),
                            ),
                            child: const Text(
                              'Generate Outfits',
                              style: TextStyle(fontFamily: 'Gelasio'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
extension FirstOrNullExtension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}