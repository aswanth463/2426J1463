import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'input_sanitizer.dart';

/// Offline-first local persistence for Filevia's user activity history.
class HistoryStorageService {
  const HistoryStorageService();

  static const String storageKey = 'filevia_activity_history_v1';

  Future<List<ActivityEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }

    final decoded = InputSanitizer.tryDecodeJsonList(raw);
    if (decoded == null) return [];

    return [for (final item in decoded) ActivityEntry.fromJson(item)];
  }

  Future<void> save(List<ActivityEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode([for (final entry in entries) entry.toJson()]);
    await prefs.setString(storageKey, encoded);
  }
}
