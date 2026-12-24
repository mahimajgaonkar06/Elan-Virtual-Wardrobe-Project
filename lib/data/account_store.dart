import 'package:flutter/foundation.dart';
import 'package:elan/data/saved_looks_store.dart';

// Account + settings ka local (demo) store.
// NOTE: Backend nahi hai isliye password yahin check hota hai.
// Backend judne pe verifyPassword/setPassword/OTP ko API calls se replace karna.
class AccountStore extends ChangeNotifier {
  AccountStore._();
  static final AccountStore instance = AccountStore._();

  // Demo OTP (backend mai email/SMS se aayega)
  static const String demoOtp = '123456';

  // ---- Account ----
  // Login/Signup pe yeh set kar dena:
  // AccountStore.instance.email = emailC.text;
  // AccountStore.instance.setPassword(passwordC.text);
  String email = 'user@elan.com';
  String _password = 'Elan@123'; // demo default

  bool verifyPassword(String p) => p == _password;

  void setPassword(String p) {
    _password = p;
    notifyListeners();
  }

  // ---- Two-factor ----
  bool twoFactorEnabled = false;
  String? twoFactorPhone;
  List<String> backupCodes = [];

  void enableTwoFactor(String phone, List<String> codes) {
    twoFactorEnabled = true;
    twoFactorPhone = phone;
    backupCodes = codes;
    notifyListeners();
  }

  void disableTwoFactor() {
    twoFactorEnabled = false;
    twoFactorPhone = null;
    backupCodes = [];
    notifyListeners();
  }

  // ---- Notification toggles ----
  bool dailyOutfit = true;
  bool weeklyPlanner = false;
  bool stylingPopups = true;
  bool forgottenClothes = true;

  // ---- Data toggles ----
  bool personalisation = true;
  bool analytics = true;

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  // ---- Delete account ----
  void deleteAccount() {
    SavedLooksStore.instance.clear();
    // TODO: WardrobeStore ko bhi clear kar (uski clear/remove method se)
    twoFactorEnabled = false;
    twoFactorPhone = null;
    backupCodes = [];
    dailyOutfit = true;
    weeklyPlanner = false;
    stylingPopups = true;
    forgottenClothes = true;
    personalisation = true;
    analytics = true;
    notifyListeners();
  }
}