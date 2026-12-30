import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'input_sanitizer.dart';

/// Offline-first local persistence for Filevia's [UserProfile].
class ProfileStorageService {
  const ProfileStorageService();

  static const String storageKey = 'filevia_user_profile_v1';

  Future<UserProfile> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) {
      return const UserProfile();
    }

    final decoded = InputSanitizer.tryDecodeJsonMap(raw);
    if (decoded == null) return const UserProfile();
    return UserProfile.fromJson(decoded);
  }

  Future<void> save(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(profile.toJson()));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(storageKey);
  }
}
