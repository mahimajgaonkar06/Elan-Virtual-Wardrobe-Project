
import 'dart:typed_data';

/// Stores profile data locally while navigating between pages.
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

  // True when profile data has been loaded in this login session.
  bool loaded = false;

  // Clear local cache on logout. Supabase data remains safe.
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
