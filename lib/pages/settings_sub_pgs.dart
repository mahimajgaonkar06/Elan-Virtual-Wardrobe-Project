import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:elan/theme/app_colors.dart';
import 'package:elan/data/account_store.dart';
import 'package:elan/data/saved_looks_store.dart';
import 'package:elan/widgets/elan_page_shell.dart';
import 'package:elan/widgets/settings_widgets.dart';

const TextStyle _body = TextStyle(fontFamily: 'Gelasio', fontSize: 13);
const SizedBox _gap = SizedBox(height: 14);

// =====================================================================
// 1) CHANGE PASSWORD  (purana password -> naya -> confirm, + Forgot password)
// =====================================================================
class ChangePasswordPg extends StatefulWidget {
  const ChangePasswordPg({super.key});

  @override
  State<ChangePasswordPg> createState() => _ChangePasswordPgState();
}

class _ChangePasswordPgState extends State<ChangePasswordPg> {
  final oldC = TextEditingController();
  final newC = TextEditingController();
  final confC = TextEditingController();
  String? oldErr, newErr, confErr;
  bool busy = false;

  @override
  void dispose() {
    oldC.dispose();
    newC.dispose();
    confC.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() {
      oldErr = newErr = confErr = null;
    });

    // ---- Step 1: app ke andar ke checks (internet nahi chahiye) ----
    if (oldC.text.isEmpty) {
      setState(() => oldErr = 'Old password daalo');
      return;
    }
    final v = validateNewPassword(newC.text);
    if (v != null) {
      setState(() => newErr = v);
      return;
    }
    if (newC.text == oldC.text) {
      setState(() => newErr = 'New password purane se alag hona chahiye');
      return;
    }
    if (newC.text != confC.text) {
      setState(() => confErr = 'Passwords match nahi kar rahe');
      return;
    }

    final auth = Supabase.instance.client.auth;
    final email = auth.currentUser?.email;
    if (email == null) {
      showMsg(context, 'Session khatam ho gaya, dobara login karo');
      context.go('/login');
      return;
    }

    setState(() => busy = true);
    try {
      // ---- Step 2: old password sahi hai? Supabase se dobara sign-in karke check ----
      try {
        await auth.signInWithPassword(email: email, password: oldC.text);
      } on AuthException {
        if (!mounted) return;
        setState(() => oldErr = 'Old password is incorrect');
        return;
      }

      // ---- Step 3: naya password Supabase mai save ----
      await auth.updateUser(UserAttributes(password: newC.text));
      if (!mounted) return;
      showMsg(context, 'Password changed successfully');
      goBackToSettings(context);
    } on AuthException catch (e) {
      if (mounted) setState(() => newErr = e.message);
    } catch (_) {
      if (mounted) showMsg(context, 'Kuch galat hua, dobara try karo');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElanPageShell(
      title: 'Change Password',
      sidebarIndex: 6,
      showBack: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PasswordField(
                controller: oldC, label: 'Old password', error: oldErr),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push('/settings/forgot-password'),
                child: const Text('Forgot password?',
                    style: TextStyle(
                        fontFamily: 'Gelasio',
                        fontSize: 12,
                        color: Appcolors.maroon,
                        decoration: TextDecoration.underline)),
              ),
            ),
            PasswordField(
                controller: newC, label: 'New password', error: newErr),
            const SizedBox(height: 6),
            const Text(
              '8+ characters, capital + small letter, number aur special character.',
              style: TextStyle(
                  fontFamily: 'Gelasio',
                  fontSize: 11,
                  fontStyle: FontStyle.italic),
            ),
            _gap,
            PasswordField(
                controller: confC,
                label: 'Confirm new password',
                error: confErr),
            const SizedBox(height: 22),
            ElanButton(
              label: busy ? 'Please wait...' : 'Update Password',
              onPressed: busy ? null : submit,
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// 2) FORGOT PASSWORD  (email -> code (email se) -> naya password)
// =====================================================================
class ForgotPasswordPg extends StatefulWidget {
  // standalone = true: login page se aaya hai (sidebar nahi dikhega)
  final bool standalone;
  const ForgotPasswordPg({super.key, this.standalone = false});

  @override
  State<ForgotPasswordPg> createState() => _ForgotPasswordPgState();
}

class _ForgotPasswordPgState extends State<ForgotPasswordPg> {
  int step = 0; // 0 email, 1 code + new password
  late final TextEditingController emailC = TextEditingController(
      text: Supabase.instance.client.auth.currentUser?.email ?? '');
  final otpC = TextEditingController();
  final newC = TextEditingController();
  final confC = TextEditingController();
  String? emailErr, otpErr, newErr, confErr;
  bool busy = false;

  @override
  void dispose() {
    emailC.dispose();
    otpC.dispose();
    newC.dispose();
    confC.dispose();
    super.dispose();
  }

  // Step 1: Supabase email pe code bhejta hai
  Future<void> sendCode() async {
    final e = emailC.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      setState(() => emailErr = 'Valid email daalo');
      return;
    }
    setState(() => busy = true);
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(e);
      if (!mounted) return;
      setState(() {
        emailErr = null;
        step = 1;
      });
      showMsg(context, 'Code bheja gaya: $e. Inbox aur spam dono dekho.');
    } on AuthException catch (err) {
      if (mounted) setState(() => emailErr = err.message);
    } catch (_) {
      if (mounted) showMsg(context, 'Kuch galat hua, dobara try karo');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  // Step 2: code verify + naya password
  Future<void> reset() async {
    setState(() => otpErr = newErr = confErr = null);

    if (otpC.text.trim().isEmpty) {
      setState(() => otpErr = 'Email wala code daalo');
      return;
    }
    final v = validateNewPassword(newC.text);
    if (v != null) {
      setState(() => newErr = v);
      return;
    }
    if (newC.text != confC.text) {
      setState(() => confErr = 'Passwords match nahi kar rahe');
      return;
    }

    final auth = Supabase.instance.client.auth;
    setState(() => busy = true);
    try {
      // Code sahi hai ya nahi
      try {
        await auth.verifyOTP(
          email: emailC.text.trim(),
          token: otpC.text.trim(),
          type: OtpType.recovery,
        );
      } on AuthException {
        if (!mounted) return;
        setState(() => otpErr = 'Galat ya expire hua code');
        return;
      }

      // Naya password save
      await auth.updateUser(UserAttributes(password: newC.text));
      if (!mounted) return;
      showMsg(context, 'Password reset ho gaya. Naye password se login karo.');

      if (widget.standalone) {
        await auth.signOut(); // fresh login karwate hain
        if (mounted) context.go('/login');
      } else {
        goBackToSettings(context);
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => newErr = e.message);
    } catch (_) {
      if (mounted) showMsg(context, 'Kuch galat hua, dobara try karo');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (step == 0) ...[
            const Text(
              'Apna registered email daalo, hum ek code bhejenge.',
              style: _body,
            ),
            _gap,
            TextField(
              controller: emailC,
              keyboardType: TextInputType.emailAddress,
              decoration: elanInput('Email', error: emailErr),
            ),
            const SizedBox(height: 22),
            ElanButton(
              label: busy ? 'Please wait...' : 'Send Code',
              onPressed: busy ? null : sendCode,
            ),
          ] else ...[
            Text('Code ${emailC.text.trim()} pe bheja gaya hai.', style: _body),
            _gap,
            TextField(
              controller: otpC,
              keyboardType: TextInputType.number,
              maxLength: 8,
              decoration: elanInput('Code from email', error: otpErr),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: busy ? null : sendCode,
                child: const Text('Resend code',
                    style: TextStyle(
                        fontFamily: 'Gelasio',
                        fontSize: 12,
                        color: Appcolors.maroon,
                        decoration: TextDecoration.underline)),
              ),
            ),
            PasswordField(
                controller: newC, label: 'New password', error: newErr),
            _gap,
            PasswordField(
                controller: confC,
                label: 'Confirm new password',
                error: confErr),
            const SizedBox(height: 22),
            ElanButton(
              label: busy ? 'Please wait...' : 'Reset Password',
              onPressed: busy ? null : reset,
            ),
          ],
        ],
      ),
    );

    // Login se: bina sidebar, simple centered page
    if (widget.standalone) {
      return Scaffold(
        backgroundColor: Appcolors.beige,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        InkWell(
                          onTap: () => context.go('/login'),
                          child: const Icon(Icons.arrow_back,
                              color: Appcolors.maroon),
                        ),
                        const SizedBox(width: 10),
                        const Text('Forgot Password',
                            style: TextStyle(
                                fontFamily: 'Gelasio', fontSize: 23)),
                      ],
                    ),
                    const Divider(color: Colors.white),
                    const SizedBox(height: 14),
                    form,
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Settings se: sidebar ke saath
    return ElanPageShell(
      title: 'Forgot Password',
      sidebarIndex: 6,
      showBack: true,
      child: form,
    );
  }
}

// =====================================================================
// 3) TWO-FACTOR AUTHENTICATION
//    Setup: phone number -> OTP verify -> backup codes
//    Already on hai to: status + disable (password ke saath)
// =====================================================================
class TwoFactorPg extends StatefulWidget {
  const TwoFactorPg({super.key});

  @override
  State<TwoFactorPg> createState() => _TwoFactorPgState();
}

class _TwoFactorPgState extends State<TwoFactorPg> {
  int step = 0; // 0 phone, 1 otp, 2 backup codes
  final phoneC = TextEditingController();
  final otpC = TextEditingController();
  final passC = TextEditingController();
  String? phoneErr, otpErr, passErr;
  List<String> codes = [];

  @override
  void dispose() {
    phoneC.dispose();
    otpC.dispose();
    passC.dispose();
    super.dispose();
  }

  List<String> _generateCodes() {
    final r = Random.secure();
    return List.generate(8, (_) {
      String part() => List.generate(4, (_) => r.nextInt(10)).join();
      return '${part()}-${part()}';
    });
  }

  void sendOtp() {
    if (!RegExp(r'^[0-9]{10}$').hasMatch(phoneC.text.trim())) {
      setState(() => phoneErr = '10 digit mobile number daalo');
      return;
    }
    // TODO: backend se SMS OTP bhejo
    setState(() {
      phoneErr = null;
      step = 1;
    });
    showMsg(context, 'OTP sent  (demo code: ${AccountStore.demoOtp})');
  }

  void verifyOtp() {
    if (otpC.text.trim() != AccountStore.demoOtp) {
      setState(() => otpErr = 'Galat code');
      return;
    }
    setState(() {
      otpErr = null;
      codes = _generateCodes();
      step = 2;
    });
  }

  void finishSetup() {
    AccountStore.instance.enableTwoFactor('+91 ${phoneC.text.trim()}', codes);
    showMsg(context, 'Two-Factor Authentication is ON');
    goBackToSettings(context);
  }

  void disable() {
    if (!AccountStore.instance.verifyPassword(passC.text)) {
      setState(() => passErr = 'Wrong password');
      return;
    }
    AccountStore.instance.disableTwoFactor();
    setState(() {
      passErr = null;
      passC.clear();
      step = 0;
    });
    showMsg(context, 'Two-Factor Authentication is OFF');
  }

  Widget _codesBox(List<String> list) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kSectionColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Wrap(
          spacing: 22,
          runSpacing: 8,
          children: [
            for (final c in list)
              Text(c,
                  style: const TextStyle(
                      fontFamily: 'Gelasio',
                      fontSize: 15,
                      letterSpacing: 1.2)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final store = AccountStore.instance;

    Widget content;

    if (store.twoFactorEnabled && step != 2) {
      // ---- Already ON ----
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: kSectionColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_user, color: Color(0xFF2E9E4F)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                      '2FA is ON for ${store.twoFactorPhone ?? 'your number'}',
                      style: _body),
                ),
              ],
            ),
          ),
          _gap,
          const Text('Backup codes', style: _body),
          const SizedBox(height: 8),
          _codesBox(store.backupCodes),
          const SizedBox(height: 22),
          const Text('Turn off 2FA (password zaroori hai)', style: _body),
          const SizedBox(height: 8),
          SizedBox(
            width: 380,
            child: PasswordField(
                controller: passC, label: 'Password', error: passErr),
          ),
          const SizedBox(height: 14),
          ElanButton(label: 'Turn Off 2FA', onPressed: disable),
        ],
      );
    } else if (step == 0) {
      // ---- Setup step 1 ----
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Login ke time password ke saath ek code bhi poocha jayega. Account zyada safe rahega.',
            style: _body,
          ),
          _gap,
          const Text('Aapko chahiye:', style: _body),
          const SizedBox(height: 6),
          const Text('•  Ek active mobile number (SMS aa sake)', style: _body),
          const Text('•  Backup codes ko safe jagah save karna', style: _body),
          _gap,
          SizedBox(
            width: 380,
            child: TextField(
              controller: phoneC,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              decoration: elanInput('Mobile number', error: phoneErr),
            ),
          ),
          const SizedBox(height: 10),
          ElanButton(label: 'Send OTP', onPressed: sendOtp),
        ],
      );
    } else if (step == 1) {
      // ---- Setup step 2 ----
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('6-digit code +91 ${phoneC.text.trim()} pe bheja gaya hai.',
              style: _body),
          _gap,
          SizedBox(
            width: 380,
            child: TextField(
              controller: otpC,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: elanInput('Enter code', error: otpErr),
            ),
          ),
          Row(
            children: [
              ElanButton(label: 'Verify', onPressed: verifyOtp),
              TextButton(
                onPressed: sendOtp,
                child: const Text('Resend',
                    style: TextStyle(
                        fontFamily: 'Gelasio',
                        color: Appcolors.maroon,
                        decoration: TextDecoration.underline)),
              ),
            ],
          ),
        ],
      );
    } else {
      // ---- Setup step 3: backup codes ----
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Yeh backup codes save kar lo.', style: _body),
          const SizedBox(height: 4),
          const Text(
            'Phone na mile to inme se koi ek code login ke liye use ho sakta hai. Har code sirf ek baar chalega.',
            style: TextStyle(
                fontFamily: 'Gelasio', fontSize: 11, fontStyle: FontStyle.italic),
          ),
          _gap,
          _codesBox(codes),
          const SizedBox(height: 22),
          ElanButton(label: "I've saved them", onPressed: finishSetup),
        ],
      );
    }

    return ElanPageShell(
      title: 'Two-Factor Authentication',
      sidebarIndex: 6,
      showBack: true,
      child: content,
    );
  }
}

// =====================================================================
// 4) MANAGE DATA
// =====================================================================
class ManageDataPg extends StatefulWidget {
  const ManageDataPg({super.key});

  @override
  State<ManageDataPg> createState() => _ManageDataPgState();
}

class _ManageDataPgState extends State<ManageDataPg> {
  bool confirmClear = false; // inline confirm (popup nahi)

  @override
  Widget build(BuildContext context) {
    final a = AccountStore.instance;

    return ElanPageShell(
      title: 'Manage Data',
      sidebarIndex: 6,
      showBack: true,
      child: AnimatedBuilder(
        animation: a,
        builder: (context, _) => Column(
          children: [
            SettingsSection(
              title: 'Your data',
              children: [
                SettingsToggleTile(
                  label: 'Use my data for personalised styling',
                  value: a.personalisation,
                  onChanged: (v) => a.update(() => a.personalisation = v),
                ),
                SettingsToggleTile(
                  label: 'Share anonymous usage analytics',
                  value: a.analytics,
                  onChanged: (v) => a.update(() => a.analytics = v),
                ),
                SettingsTile(
                  label: 'Download my data',
                  trailing: const Icon(Icons.download,
                      size: 18, color: Appcolors.maroon),
                  onTap: () {
                    // TODO: backend se data export
                    showMsg(context,
                        'Request received. Data export aapke email pe aayega.');
                  },
                ),
              ],
            ),
            SettingsSection(
              title: 'Clear data',
              children: [
                if (!confirmClear)
                  SettingsTile(
                    label: 'Clear all saved looks',
                    trailing: const Icon(Icons.delete_outline,
                        size: 18, color: Appcolors.maroon),
                    onTap: () => setState(() => confirmClear = true),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Appcolors.maroon,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text('Saare saved looks hata dein?',
                              style: TextStyle(
                                  fontFamily: 'Gelasio',
                                  fontSize: 13,
                                  color: Colors.white)),
                        ),
                        TextButton(
                          onPressed: () {
                            SavedLooksStore.instance.clear();
                            setState(() => confirmClear = false);
                            showMsg(context, 'Saved looks cleared');
                          },
                          child: const Text('Yes',
                              style: TextStyle(color: Colors.white)),
                        ),
                        TextButton(
                          onPressed: () =>
                              setState(() => confirmClear = false),
                          child: const Text('Keep',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// 5) FAQs
// =====================================================================
class FaqsPg extends StatelessWidget {
  const FaqsPg({super.key});

  static const List<List<String>> faqs = [
    [
      'How does Élan pick my outfits?',
      'Élan looks at your wardrobe, your colour palette, your body shape and your weekly schedule, then matches pieces using basic fashion rules.'
    ],
    [
      'How do I add clothes to my wardrobe?',
      'Go to Wardrobe, tap "+ Add Item", upload a photo and choose a category.'
    ],
    [
      'How do I save a look?',
      'In Planner, tap the heart button under an outfit. It appears in Saved Looks.'
    ],
    [
      'Can I change my schedule after generating outfits?',
      'Yes. Tap "change Schedule" in Planner and generate again.'
    ],
    [
      'How do I reset my password?',
      'Settings → Privacy & Security → Change Password, or use "Forgot password?" if you do not remember the old one.'
    ],
  ];

  @override
  Widget build(BuildContext context) {
    return ElanPageShell(
      title: 'FAQs',
      sidebarIndex: 6,
      showBack: true,
      child: Column(
        children: [
          for (final f in faqs)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: kRowColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  iconColor: Appcolors.maroon,
                  collapsedIconColor: Appcolors.maroon,
                  title: Text(f[0], style: kRowText),
                  childrenPadding:
                      const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  expandedAlignment: Alignment.centerLeft,
                  children: [Text(f[1], style: _body)],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// =====================================================================
// 6) CONTACT SUPPORT
// =====================================================================
class ContactSupportPg extends StatefulWidget {
  const ContactSupportPg({super.key});

  @override
  State<ContactSupportPg> createState() => _ContactSupportPgState();
}

class _ContactSupportPgState extends State<ContactSupportPg> {
  final subjectC = TextEditingController();
  final msgC = TextEditingController();
  String? err;

  @override
  void dispose() {
    subjectC.dispose();
    msgC.dispose();
    super.dispose();
  }

  void send() {
    if (subjectC.text.trim().isEmpty || msgC.text.trim().isEmpty) {
      setState(() => err = 'Subject aur message dono bharo');
      return;
    }
    // TODO: backend / email service
    showMsg(context, 'Message sent. Hum 48 hours mai reply karenge.');
    goBackToSettings(context);
  }

  @override
  Widget build(BuildContext context) {
    return ElanPageShell(
      title: 'Contact Support',
      sidebarIndex: 6,
      showBack: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reply jayega: ${AccountStore.instance.email}', style: _body),
            _gap,
            TextField(controller: subjectC, decoration: elanInput('Subject')),
            _gap,
            TextField(
              controller: msgC,
              maxLines: 6,
              decoration: elanInput('How can we help?', error: err),
            ),
            const SizedBox(height: 18),
            ElanButton(label: 'Send', onPressed: send),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// 7) REPORT PROBLEM
// =====================================================================
class ReportProblemPg extends StatefulWidget {
  const ReportProblemPg({super.key});

  @override
  State<ReportProblemPg> createState() => _ReportProblemPgState();
}

class _ReportProblemPgState extends State<ReportProblemPg> {
  static const cats = [
    'Wardrobe',
    'Try-On',
    'Planner / Outfits',
    'Saved Looks',
    'Login / Account',
    'Other',
  ];
  String cat = cats.first;
  final descC = TextEditingController();
  String? err;

  @override
  void dispose() {
    descC.dispose();
    super.dispose();
  }

  void send() {
    if (descC.text.trim().length < 10) {
      setState(() => err = 'Thoda detail mai batao (10+ characters)');
      return;
    }
    // TODO: backend
    showMsg(context, 'Thanks! Problem report ho gayi.');
    goBackToSettings(context);
  }

  @override
  Widget build(BuildContext context) {
    return ElanPageShell(
      title: 'Report Problem',
      sidebarIndex: 6,
      showBack: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              value: cat,
              decoration: elanInput('Where did it happen?'),
              dropdownColor: kFieldColor,
              items: [
                for (final c in cats)
                  DropdownMenuItem(
                      value: c, child: Text(c, style: _body)),
              ],
              onChanged: (v) => setState(() => cat = v ?? cat),
            ),
            _gap,
            TextField(
              controller: descC,
              maxLines: 6,
              decoration: elanInput('What went wrong?', error: err),
            ),
            const SizedBox(height: 18),
            ElanButton(label: 'Submit', onPressed: send),
          ],
        ),
      ),
    );
  }
}