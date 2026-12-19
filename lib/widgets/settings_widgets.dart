import 'package:flutter/material.dart';
import 'package:elan/theme/app_colors.dart';

const Color kSectionColor = Color(0xFFD9C6BA);
const Color kRowColor = Color(0xFF99857D);
const Color kFieldColor = Color(0xFFE8DAD0);

const TextStyle kRowText = TextStyle(
  fontFamily: 'Gelasio',
  fontSize: 13,
  color: Appcolors.maroon,
);

// Section card: "Notifications", "Privacy & Security" ...
class SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const SettingsSection({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 22),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kSectionColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontFamily: 'Gelasio', fontSize: 14)),
          const Divider(color: Colors.white54),
          for (final c in children)
            Padding(padding: const EdgeInsets.only(bottom: 6), child: c),
        ],
      ),
    );
  }
}

// Tap hone wali row (arrow ke saath)
class SettingsTile extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  const SettingsTile(
      {super.key, required this.label, required this.onTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: kRowColor,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Expanded(child: Text(label, style: kRowText)),
            trailing ??
                const Icon(Icons.chevron_right,
                    size: 18, color: Appcolors.maroon),
          ],
        ),
      ),
    );
  }
}

// Toggle row (green = on, red = off, jaise Figma mai)
class SettingsToggleTile extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const SettingsToggleTile(
      {super.key,
      required this.label,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 6),
      decoration: BoxDecoration(
        color: kRowColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: kRowText)),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: const Color(0xFF4CAF50),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFE5483A),
            trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
          ),
        ],
      ),
    );
  }
}

InputDecoration elanInput(String label, {String? error, Widget? suffix}) =>
    InputDecoration(
      labelText: label,
      errorText: error,
      suffixIcon: suffix,
      labelStyle: const TextStyle(fontFamily: 'Gelasio', fontSize: 13),
      filled: true,
      fillColor: kFieldColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
    );

// Eye icon wala password field
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? error;
  const PasswordField(
      {super.key, required this.controller, required this.label, this.error});

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool hide = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: hide,
      decoration: elanInput(
        widget.label,
        error: widget.error,
        suffix: IconButton(
          icon: Icon(hide ? Icons.visibility_off : Icons.visibility, size: 18),
          onPressed: () => setState(() => hide = !hide),
        ),
      ),
    );
  }
}

class ElanButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const ElanButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Appcolors.maroon,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
      ),
      child: Text(label, style: const TextStyle(fontFamily: 'Gelasio')),
    );
  }
}

// Strong password rules. null = sahi hai.
String? validateNewPassword(String p) {
  if (p.length < 8) return 'Kam se kam 8 characters';
  if (!RegExp(r'[A-Z]').hasMatch(p)) return 'Ek capital letter chahiye';
  if (!RegExp(r'[a-z]').hasMatch(p)) return 'Ek small letter chahiye';
  if (!RegExp(r'[0-9]').hasMatch(p)) return 'Ek number chahiye';
  if (!RegExp(r'[^A-Za-z0-9]').hasMatch(p)) return 'Ek special character chahiye';
  return null;
}

void showMsg(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(text, style: const TextStyle(fontFamily: 'Gelasio')),
    backgroundColor: Appcolors.maroon,
  ));
}