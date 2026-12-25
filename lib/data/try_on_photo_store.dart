import 'dart:typed_data';

import 'package:elan/supabase_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TryOnPhotoStore {
  TryOnPhotoStore._();

  static final TryOnPhotoStore instance = TryOnPhotoStore._();

  static const String bucketName = 'profile-photos';

  // Each logged-in user gets a separate full-body photo.
  String get photoPath {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    return '${user.id}/full_body';
  }

  // Detect the uploaded image format.
  String _getContentType(Uint8List bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'image/jpeg';
    }

    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'image/png';
    }

    if (bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      return 'image/webp';
    }

    throw Exception('Please upload a JPG, PNG or WEBP image.');
  }

  // Upload or replace the full-body photo.
  Future<void> savePhoto(Uint8List imageBytes) async {
    final contentType = _getContentType(imageBytes);

    await supabase.storage.from(bucketName).uploadBinary(
      photoPath,
      imageBytes,
      fileOptions: FileOptions(
        upsert: true,
        contentType: contentType,
      ),
    );
  }

  // Load the saved photo when the user visits Try-On again.
  Future<Uint8List?> loadPhoto() async {
    try {
      return await supabase.storage.from(bucketName).download(photoPath);
    } on StorageException catch (e) {
      if (e.statusCode == '404' ||
          e.message.toLowerCase().contains('not found')) {
        return null;
      }

      rethrow;
    }
  }

  // Delete only the full-body photo.
  Future<void> deletePhoto() async {
    await supabase.storage.from(bucketName).remove([photoPath]);
  }
}