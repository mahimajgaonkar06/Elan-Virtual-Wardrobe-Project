
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/pages/sidebar_pg.dart';
import 'package:elan/data/occassion_opt.dart';

const Color _cardColor = Color(0xFFD9C6BA);
const Color _fieldColor = Color(0xFFE8DAD0);

const List<String> _months = [
  'January', 'February', 'March', 'April',
  'May', 'June', 'July', 'August',
  'September', 'October', 'November', 'December',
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

  final List<String?> selectedEvents = List.filled(7, null);

  final List<TextEditingController> otherControllers =
      List.generate(7, (_) => TextEditingController());

  bool get isEditing => widget.initialSchedule.isNotEmpty;

  static const String otherOption = 'Other';

  List<String> get dropdownOptions => [
        ...OccasionOptions.all,
        otherOption,
      ];

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    startDate = DateTime(now.year, now.month, now.day);

    if (widget.initialSchedule.isNotEmpty) {
      final dates = widget.initialSchedule.keys.toList()..sort();

      startDate = DateTime(
        dates.first.year,
        dates.first.month,
        dates.first.day,
      );

      for (int i = 0; i < 7; i++) {
        final date = dateAt(i);

        final existingEvent = widget.initialSchedule.entries
            .where((entry) =>
                entry.key.year == date.year &&
                entry.key.month == date.month &&
                entry.key.day == date.day)
            .map((entry) => entry.value)
            .firstOrNull;

        if (existingEvent != null) {
          if (dropdownOptions.contains(existingEvent)) {
            selectedEvents[i] = existingEvent;
          } else {
            selectedEvents[i] = otherOption;
            otherControllers[i].text = existingEvent;
          }
        }
      }
    }
  }

  @override
  void dispose() {
    for (final controller in otherControllers) {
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

    final oldEntries = <DateTime, String>{};

    for (int i = 0; i < 7; i++) {
      final event = getEventText(i);
      if (event.isNotEmpty) oldEntries[dateAt(i)] = event;
    }

    setState(() {
      startDate = newStart;

      for (int i = 0; i < 7; i++) {
        final date = dateAt(i);

        final existingEvent = oldEntries.entries
            .where((entry) =>
                entry.key.year == date.year &&
                entry.key.month == date.month &&
                entry.key.day == date.day)
            .map((entry) => entry.value)
            .firstOrNull;

        selectedEvents[i] = null;
        otherControllers[i].clear();

        if (existingEvent != null) {
          if (dropdownOptions.contains(existingEvent)) {
            selectedEvents[i] = existingEvent;
          } else {
            selectedEvents[i] = otherOption;
            otherControllers[i].text = existingEvent;
          }
        }
      }
    });
  }

  String getEventText(int index) {
    final selected = selectedEvents[index];

    if (selected == null) return '';

    if (selected == otherOption) {
      return otherControllers[index].text.trim();
    }

    return selected;
  }

  void save() {
    final Map<DateTime, String> schedule = {};

    for (int i = 0; i < 7; i++) {
      final event = getEventText(i);

      if (selectedEvents[i] == otherOption && event.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Enter the event for ${_weekdays[dateAt(i).weekday - 1]}.',
            ),
          ),
        );
        return;
      }

      if (event.isNotEmpty) {
        schedule[dateAt(i)] = event;
      }
    }

    if (schedule.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one event')),
      );
      return;
    }

    // Send the newly saved or edited schedule to the loading flow.
    context.go('/loading-flow', extra: schedule);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Appcolors.beige,
      body: Row(
        children: [
          const ElanSidebar(selectedIndex: 2),
          Expanded(
            child: Container(
              color: Appcolors.beige,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 750),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEditing
                              ? 'Change your schedule'
                              : 'Plan your week',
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
                                const Icon(
                                  Icons.calendar_month,
                                  color: Appcolors.maroon,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Start date: ${label(startDate)}',
                                  ),
                                ),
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
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  label(dateAt(i)),
                                  style: const TextStyle(fontSize: 12),
                                ),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<String>(
                                  value: selectedEvents[i],
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    hintText: 'Select an event',
                                    filled: true,
                                    fillColor: _fieldColor,
                                    isDense: true,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                  items: dropdownOptions.map((event) {
                                    return DropdownMenuItem<String>(
                                      value: event,
                                      child: Text(
                                        event,
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      selectedEvents[i] = value;

                                      if (value != otherOption) {
                                        otherControllers[i].clear();
                                      }
                                    });
                                  },
                                ),
                                if (selectedEvents[i] == otherOption) ...[
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: otherControllers[i],
                                    decoration: InputDecoration(
                                      hintText: 'Enter your event',
                                      filled: true,
                                      fillColor: _fieldColor,
                                      isDense: true,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                ],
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
