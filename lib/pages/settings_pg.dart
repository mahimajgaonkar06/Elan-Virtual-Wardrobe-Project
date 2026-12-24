import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/data/account_store.dart';
import 'package:elan/widgets/elan_page_shell.dart';
import 'package:elan/widgets/settings_widgets.dart';

class SettingsPg extends StatelessWidget {
  const SettingsPg({super.key});

  // Popup sirf Delete Account ke liye
  Future<void> _deleteAccount(BuildContext context) async {
    final passC = TextEditingController();
    String? error;

    final bool? proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Dialog(
          backgroundColor: Appcolors.maroon,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Are you sure you want to Delete Your Account?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Gelasio',
                      fontSize: 17,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'This will permanently remove your wardrobe, saved looks and planner.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontFamily: 'Gelasio', fontSize: 11, color: Colors.white70),
                  ),
                  const SizedBox(height: 16),
                  // Purana password
                  TextField(
                    controller: passC,
                    obscureText: true,
                    decoration: elanInput('Enter your password', error: error),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(ctx, false);
                        context.push('/settings/forgot-password');
                      },
                      child: const Text('Forgot password?',
                          style: TextStyle(
                              fontFamily: 'Gelasio',
                              fontSize: 12,
                              color: Colors.white,
                              decoration: TextDecoration.underline)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _btn('Proceed', () {
                        if (!AccountStore.instance.verifyPassword(passC.text)) {
                          setS(() => error = 'Wrong password');
                          return;
                        }
                        Navigator.pop(ctx, true);
                      }),
                      _btn('Cancel', () => Navigator.pop(ctx, false)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    passC.dispose();

    if (proceed == true) {
      AccountStore.instance.deleteAccount();
      if (context.mounted) context.go('/');
    }
  }

  Widget _btn(String text, VoidCallback onTap) => ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Appcolors.beige,
          foregroundColor: Appcolors.maroon,
        ),
        child: Text(text, style: const TextStyle(fontFamily: 'Gelasio')),
      );

  @override
  Widget build(BuildContext context) {
    final a = AccountStore.instance;

    return ElanPageShell(
      title: 'Settings',
      sidebarIndex: 6,
      child: AnimatedBuilder(
        animation: a,
        builder: (context, _) => Column(
          children: [
            SettingsSection(
              title: 'Notifications',
              children: [
                SettingsToggleTile(
                  label: 'Daily outfit reminders',
                  value: a.dailyOutfit,
                  onChanged: (v) => a.update(() => a.dailyOutfit = v),
                ),
                SettingsToggleTile(
                  label: 'weekly planner reminders',
                  value: a.weeklyPlanner,
                  onChanged: (v) => a.update(() => a.weeklyPlanner = v),
                ),
                SettingsToggleTile(
                  label: 'styling suggestion pop-ups',
                  value: a.stylingPopups,
                  onChanged: (v) => a.update(() => a.stylingPopups = v),
                ),
                SettingsToggleTile(
                  label: 'Forgotten clothes reminder',
                  value: a.forgottenClothes,
                  onChanged: (v) => a.update(() => a.forgottenClothes = v),
                ),
              ],
            ),
            SettingsSection(
              title: 'Privacy & Security',
              children: [
                SettingsTile(
                  label: 'Change Password',
                  onTap: () => context.push('/settings/change-password'),
                ),
                SettingsTile(
                  label: 'Two-Factor Authentication',
                  onTap: () => context.push('/settings/two-factor'),
                  trailing: Text(
                    a.twoFactorEnabled ? 'On' : 'Off',
                    style: kRowText.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                SettingsTile(
                  label: 'Manage Data',
                  onTap: () => context.push('/settings/manage-data'),
                ),
                SettingsTile(
                  label: 'Delete Account',
                  onTap: () => _deleteAccount(context),
                ),
              ],
            ),
            SettingsSection(
              title: 'Help & Support',
              children: [
                SettingsTile(
                  label: 'FAQs',
                  onTap: () => context.push('/settings/faqs'),
                ),
                SettingsTile(
                  label: 'Contact Support',
                  onTap: () => context.push('/settings/contact'),
                ),
                SettingsTile(
                  label: 'Report Problem',
                  onTap: () => context.push('/settings/report'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}