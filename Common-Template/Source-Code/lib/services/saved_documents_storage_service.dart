import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

/// Offline-first local persistence for Filevia's Saved Documents bookmarks.
class SavedDocumentsStorageService {
  const SavedDocumentsStorageService();

  static const String storageKey = 'filevia_saved_entries_v1';

  /// Starter bookmarks shown only on first launch before the user saves anything.
  static List<SavedEntry> starterEntries() {
    final now = DateTime.now();
    return [
      SavedEntry(
        id: 'seed-aadhaar',
        targetId: 'aadhaar',
        title: 'Aadhaar',
        subtitle: 'UIDAI official guidance & portal links',
        type: SavedEntryType.guidance,
        folder: 'Identity',
        savedAt: now,
      ),
      SavedEntry(
        id: 'seed-pan',
        targetId: 'pan',
        title: 'PAN',
        subtitle: 'Income Tax Department e-Filing & PAN links',
        type: SavedEntryType.guidance,
        folder: 'Tax',
        savedAt: now.subtract(const Duration(days: 1)),
      ),
      SavedEntry(
        id: 'seed-cat-identity',
        targetId: 'identity',
        title: 'Identity',
        subtitle: 'Category with 4 core photo ID records',
        type: SavedEntryType.category,
        folder: 'General',
        savedAt: now.subtract(const Duration(days: 2)),
      ),
    ];
  }

  Future<List<SavedEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) {
      final starters = starterEntries();
      await save(starters);
      return starters;
    }

    final decoded = jsonDecode(raw);
    if (decoded is! List) return starterEntries();

    return [
      for (final item in decoded)
        if (item is Map<String, dynamic>) SavedEntry.fromJson(item),
    ];
  }

  Future<void> save(List<SavedEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode([for (final entry in entries) entry.toJson()]);
    await prefs.setString(storageKey, encoded);
  }
}
