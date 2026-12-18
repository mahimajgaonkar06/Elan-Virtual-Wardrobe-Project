import 'dart:async';
import 'package:flutter/material.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/pages/sidebar_pg.dart';

// ====== YAHAN APNE 5 SENTENCES EDIT KAR ======
const List<String> loadingMessages = [
  'Understanding Your Schedule',
  'Getting your Palette and Body Shape',
  'Loading message 3',
  'Loading message 4',
  'Loading message 5',
];
// =============================================

class LoadingFlowPg extends StatefulWidget {
  final Map<DateTime, String> schedule;
  const LoadingFlowPg({super.key, required this.schedule});

  @override
  State<LoadingFlowPg> createState() => _LoadingFlowPgState();
}

class _LoadingFlowPgState extends State<LoadingFlowPg> {
  int step = 0; // 0-4 = loading screens, 5 = success
  Timer? timer;

  @override
  void initState() {
    super.initState();
    // Har 3 sec me next screen. Jab backend jud jaye to timer hata ke
    // API ke response pe step badha dena.
    timer = Timer.periodic(const Duration(seconds: 3), (t) {
      if (step < loadingMessages.length) {
        setState(() => step++);
      }
      if (step >= loadingMessages.length) t.cancel();
    });
  }

  @override
  void dispose() {
    timer?.cancel(); // page band ho to timer bhi band, warna memory leak
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool done = step >= loadingMessages.length;
    return Scaffold(
      body: Row(
        children: [
          const ElanSidebar(selectedIndex: 3),
          Expanded(
            child: Container(
              color: Appcolors.beige,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: done
                      ? const SuccessScreen(key: ValueKey('success'))
                      : LoadingScreen(
                          key: ValueKey(step), // key badalne se animation chalta hai
                          message: loadingMessages[step],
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

// Reusable loading screen: sirf message badalta hai
class LoadingScreen extends StatelessWidget {
  final String message;
  const LoadingScreen({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 80,
          height: 80,
          child: CircularProgressIndicator(
            color: Colors.black87,
            strokeWidth: 5,
          ),
        ),
        const SizedBox(height: 24),
        Text(message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic)),
      ],
    );
  }
}

// 6th screen: success
class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFBFE3C0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.check, size: 56, color: Color(0xFF2E9E4F)),
        ),
        const SizedBox(height: 20),
        const Text('DONE!',
            style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic)),
        const Text('Thankyou for being Patient',
            style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic)),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () {
            // TODO: generated outfits wale page pe jao
          },
          style: ElevatedButton.styleFrom(
              backgroundColor: Appcolors.maroon,
              foregroundColor: Colors.white),
          child: const Text('View Outfits'),
        ),
      ],
    );
  }
}