
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/pages/sidebar_pg.dart';

const List<String> loadingMessages = [
  'Understanding Your Schedule',
  'Getting your Palette and Body Shape',
  'Fetching Your Wardrobe',
  'Trying out Combinations',
  'We’re Almost Done',
];

const Duration stepDuration = Duration(milliseconds: 900);

class LoadingFlowPg extends StatefulWidget {
  final Map<DateTime, String> schedule;

  const LoadingFlowPg({
    super.key,
    required this.schedule,
  });

  @override
  State<LoadingFlowPg> createState() => _LoadingFlowPgState();
}

class _LoadingFlowPgState extends State<LoadingFlowPg> {
  int step = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();

    timer = Timer.periodic(stepDuration, (t) {
      if (step < loadingMessages.length) {
        setState(() => step++);
      }

      if (step >= loadingMessages.length) {
        t.cancel();
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = step >= loadingMessages.length;

    return Scaffold(
      backgroundColor: Appcolors.beige,
      body: Row(
        children: [
          const ElanSidebar(selectedIndex: 3),
          Expanded(
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: done
                    ? SuccessScreen(
                        key: const ValueKey('success'),
                        schedule: widget.schedule,
                      )
                    : Column(
                        key: const ValueKey('loading'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const DotsLoader(color: Appcolors.maroon),
                          const SizedBox(height: 40),
                          SizedBox(
                            height: 30,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 400),
                              child: Text(
                                loadingMessages[step],
                                key: ValueKey(step),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'Gelasio',
                                  fontSize: 16,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DotsLoader extends StatefulWidget {
  final Color color;
  final double dotSize;

  const DotsLoader({
    super.key,
    this.color = Colors.black87,
    this.dotSize = 25,
  });

  @override
  State<DotsLoader> createState() => _DotsLoaderState();
}

class _DotsLoaderState extends State<DotsLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final t = (controller.value - i * 0.2) % 1.0;
            final bounce = math.sin(t * math.pi).clamp(0.0, 1.0);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Transform.translate(
                offset: Offset(0, -14 * bounce),
                child: Opacity(
                  opacity: 0.4 + 0.6 * bounce,
                  child: Container(
                    width: widget.dotSize,
                    height: widget.dotSize,
                    decoration: BoxDecoration(
                      color: widget.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class SuccessScreen extends StatelessWidget {
  final Map<DateTime, String> schedule;

  const SuccessScreen({
    super.key,
    required this.schedule,
  });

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
          child: const Icon(
            Icons.check,
            size: 56,
            color: Color(0xFF2E9E4F),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'DONE!',
          style: TextStyle(
            fontFamily: 'Gelasio',
            fontSize: 16,
            fontStyle: FontStyle.italic,
          ),
        ),
        const Text(
          'Thankyou for being Patient',
          style: TextStyle(
            fontFamily: 'Gelasio',
            fontSize: 16,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () {
            context.go('/planner-outfits', extra: schedule);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Appcolors.maroon,
            foregroundColor: Colors.white,
          ),
          child: const Text(
            'View Outfits',
            style: TextStyle(fontFamily: 'Gelasio'),
          ),
        ),
      ],
    );
  }
}
