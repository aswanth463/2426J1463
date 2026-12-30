import 'package:shared_preferences/shared_preferences.dart';

import 'checklist_storage_service.dart';
import 'guidance_storage_service.dart';
import 'history_storage_service.dart';
import 'profile_storage_service.dart';
import 'reminder_storage_service.dart';
import 'saved_documents_storage_service.dart';
import 'settings_storage_service.dart';

/// Privacy-friendly local data manager allowing users to inspect and wipe all
/// Filevia-owned `SharedPreferences` keys on-device.
class PrivacyStorageService {
  const PrivacyStorageService._();

  static const List<String> allStorageKeys = [
    ChecklistStorageService.storageKey,
    SavedDocumentsStorageService.storageKey,
    HistoryStorageService.storageKey,
    ProfileStorageService.storageKey,
    SettingsStorageService.storageKey,
    ReminderStorageService.storageKey,
    GuidanceStorageService.storageKey,
  ];

  /// Removes all Filevia-managed local storage keys from `SharedPreferences`.
  static Future<int> clearAllLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    var removed = 0;
    for (final key in allStorageKeys) {
      if (prefs.containsKey(key)) {
        await prefs.remove(key);
        removed++;
      }
    }
    return removed;
  }
}
