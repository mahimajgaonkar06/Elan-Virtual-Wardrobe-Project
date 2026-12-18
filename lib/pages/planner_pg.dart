import 'package:flutter/material.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/pages/sidebar_pg.dart';
import 'package:elan/pages/loading_flow_pg.dart';

class PlannerPg extends StatefulWidget {
  const PlannerPg({super.key});

  @override
  State<PlannerPg> createState() => _PlannerPgState();
}

class _PlannerPgState extends State<PlannerPg> {
  DateTime startDate = DateTime.now(); // default: aaj se shuru

  // 7 din = 7 controllers. Alag list me rakhe taaki date badalne pe text na jaaye
  final List<TextEditingController> controllers =
      List.generate(7, (_) => TextEditingController());

  static const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  @override
  void dispose() {
    for (final c in controllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => startDate = picked); // yahi se rows dobara ban jaati hain
    }
  }

  // i-th din ki date (DateTime(y, m, d + i) month/year rollover khud handle karta hai)
  DateTime dateAt(int i) =>
      DateTime(startDate.year, startDate.month, startDate.day + i);

  void saveAndGenerate() {
    // {date: event} map banao, backend ko bhejne ke kaam aayega
    final Map<DateTime, String> schedule = {
      for (int i = 0; i < 7; i++) dateAt(i): controllers[i].text.trim(),
    };

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LoadingFlowPg(schedule: schedule)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          const ElanSidebar(selectedIndex: 3),
          Expanded(
            child: Container(
              color: Appcolors.beige,
              child: Column(
                children: [
                  // Top title bar
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: Colors.black38)),
                    ),
                    child: const Text('Weekly Planner',
                        style: TextStyle(fontSize: 18)),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 600),
                          child: Column(
                            children: [
                              const Text('Add your weekly schedule',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontStyle: FontStyle.italic)),
                              const SizedBox(height: 14),

                              // Date picker button
                              ElevatedButton.icon(
                                onPressed: pickDate,
                                icon: const Icon(Icons.calendar_today, size: 16),
                                label: Text(
                                  '${startDate.day} ${months[startDate.month - 1]} ${startDate.year}',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Appcolors.maroon,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 14),
                                ),
                              ),
                              const SizedBox(height: 24),

                              // 7 dynamic rows
                              for (int i = 0; i < 7; i++) _dayRow(i),

                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: saveAndGenerate,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Appcolors.maroon,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 28, vertical: 16),
                                ),
                                child: const Text(
                                    'Save Schedule and Generate outfits'),
                              ),
                            ],
                          ),
                        ),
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

  Widget _dayRow(int i) {
    final d = dateAt(i);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          // Date box: "06 / Dec"
          Container(
            width: 56,
            height: 52,
            decoration: BoxDecoration(
              color: Appcolors.maroon,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(d.day.toString().padLeft(2, '0'),
                    style: const TextStyle(color: Colors.white, fontSize: 18)),
                Text(months[d.month - 1],
                    style: const TextStyle(color: Colors.white, fontSize: 10)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          // Event field
          Expanded(
            child: TextField(
              controller: controllers[i],
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "what's the event?",
                hintStyle: const TextStyle(
                    color: Colors.white70, fontStyle: FontStyle.italic),
                filled: true,
                fillColor: Appcolors.button2,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}