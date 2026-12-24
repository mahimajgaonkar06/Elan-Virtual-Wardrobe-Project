import 'dart:typed_data';

/// Profile page ka data yahan rehta hai, taaki tab switch karne pe
/// (Profile -> Wardrobe -> Profile) data na jaye.
class ProfileStore {
  ProfileStore._();
  static final ProfileStore instance = ProfileStore._();

  Uint8List? photoBytes;
  String gender = 'Female';
  String height = '';
  String weight = '';
  String waist = '';
  String bust = '';
  String shoulder = '';
  String hip = '';
  String bodyShape = '';
  bool showResults = false;

  /// true = is login session me Supabase se profile load ho chuka hai.
  bool loaded = false;

  /// Sirf local cache saaf karta hai (Supabase ka data safe rehta hai).
  /// Logout pe call karna, taaki agle user ko pichle ka data na dikhe.
  void clear() {
    photoBytes = null;
    gender = 'Female';
    height = '';
    weight = '';
    waist = '';
    bust = '';
    shoulder = '';
    hip = '';
    bodyShape = '';
    showResults = false;
    loaded = false;
  }
}