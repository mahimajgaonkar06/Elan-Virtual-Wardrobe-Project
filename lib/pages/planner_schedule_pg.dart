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
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
];

class PlannerSchedulePg extends StatefulWidget {
  const PlannerSchedulePg({super.key});

  @override
  State<PlannerSchedulePg> createState() => _PlannerSchedulePgState();
}

class _PlannerSchedulePgState extends State<PlannerSchedulePg> {
  late DateTime startDate;
  final List<TextEditingController> controllers =
      List.generate(7, (_) => TextEditingController());

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    startDate = DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    for (final c in controllers) {
      c.dispose();
    }
    super.dispose();
  }

  DateTime dateAt(int i) => startDate.add(Duration(days: i));

  String label(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}-${_months[d.month - 1]} '
      '(${_weekdays[d.weekday - 1]})';

  Future<void> pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => startDate = DateTime(picked.year, picked.month, picked.day));
    }
  }

  void save() {
    // Sirf wahi din jinka schedule likha hai
    final Map<DateTime, String> schedule = {};
    for (int i = 0; i < 7; i++) {
      final text = controllers[i].text.trim();
      if (text.isNotEmpty) schedule[dateAt(i)] = text;
    }

    if (schedule.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kam se kam ek din ka schedule daalo')),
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
              width: double.infinity,
              height: double.infinity,
              color: Appcolors.beige,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Plan your week',
                          style: TextStyle(
                            fontSize: 20,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Start date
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
                                Text('Start date: ${label(startDate)}'),
                                const Spacer(),
                                const Text('change',
                                    style: TextStyle(
                                        fontSize: 12,
                                        decoration: TextDecoration.underline)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // 7 rows
                        for (int i = 0; i < 7; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 170,
                                  child: Text(label(dateAt(i)),
                                      style: const TextStyle(fontSize: 13)),
                                ),
                                Expanded(
                                  child: TextField(
                                    controller: controllers[i],
                                    decoration: InputDecoration(
                                      hintText: 'e.g. College, Date night, Wedding',
                                      hintStyle: const TextStyle(fontSize: 12),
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
                                  horizontal: 32, vertical: 14),
                            ),
                            child: const Text('Generate Outfits'),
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