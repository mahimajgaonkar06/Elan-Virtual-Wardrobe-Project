
import 'package:flutter/material.dart';
import 'package:elan/widgets/elan_page_shell.dart';

class TryOnEntryPage extends StatelessWidget {
  const TryOnEntryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ElanPageShell(
      title: 'Virtual Try On',
      sidebarIndex: 2,
      child: Center(
        child: Text(
          'Coming Soon',
          style: TextStyle(
            fontFamily: 'Gelasio',
            fontSize: 36,
            fontWeight: FontWeight.w600,
            color: Color(0xFF30050D),
          ),
        ),
      ),
    );
  }
}

// Keep this class so existing references do not break.
class TryOnPage extends StatelessWidget {
  const TryOnPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const TryOnEntryPage();
  }
}
