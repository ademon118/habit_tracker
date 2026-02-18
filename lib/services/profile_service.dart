import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

/// Persists and loads user profile (display name, profile image path).
class ProfileService {
  static const String _keyName = 'profile_display_name';
  static const String _keyImagePath = 'profile_image_path';
  /// Default display name shown on first app entry.
  static const String defaultName = 'User';
  static const String _profileFileName = 'profile_photo.jpg';

  static SharedPreferences? _prefs;

  static Future<SharedPreferences> get _prefsAsync async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  static Future<String> getDisplayName() async {
    final prefs = await _prefsAsync;
    return prefs.getString(_keyName) ?? defaultName;
  }

  static Future<void> setDisplayName(String name) async {
    final prefs = await _prefsAsync;
    await prefs.setString(_keyName, name.trim().isEmpty ? defaultName : name.trim());
  }

  /// Path to saved profile image file, or null if none (show default avatar).
  static Future<String?> getProfileImagePath() async {
    final prefs = await _prefsAsync;
    final path = prefs.getString(_keyImagePath);
    if (path == null) return null;
    if (File(path).existsSync()) return path;
    await prefs.remove(_keyImagePath);
    return null;
  }

  /// Saves the image file from [sourcePath] to app documents and stores the path.
  /// Call this after picking an image from gallery or camera.
  static Future<String?> saveProfileImage(String sourcePath) async {
    final file = File(sourcePath);
    if (!await file.exists()) return null;
    final dir = await getApplicationDocumentsDirectory();
    final destPath = '${dir.path}/$_profileFileName';
    final dest = File(destPath);
    await file.copy(destPath);
    final prefs = await _prefsAsync;
    await prefs.setString(_keyImagePath, destPath);
    return destPath;
  }

  static Future<void> clearProfileImage() async {
    final path = await getProfileImagePath();
    if (path != null) {
      try {
        await File(path).delete();
      } catch (_) {}
    }
    final prefs = await _prefsAsync;
    await prefs.remove(_keyImagePath);
  }
}
