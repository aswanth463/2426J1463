import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

/// Offline-first local persistence for [DocumentChecklist] records using
/// `SharedPreferences` (works across Android and Web).
class ChecklistStorageService {
  const ChecklistStorageService();

  static const String storageKey = 'filevia_checklists_v1';

  /// Default starter checklists shown only on first launch when no saved data exists.
  static List<DocumentChecklist> starterChecklists() {
    final now = DateTime.now();
    return [
      DocumentChecklist(
        id: 'starter-kyc',
        title: 'Bank & KYC Verification',
        purpose: 'Standard identity and address verification packet',
        updatedAt: now,
        items: const [
          ChecklistItem(
            id: 'kyc-aadhaar',
            title: 'Aadhaar',
            note: 'Masked e-Aadhaar PDF or front/back scan',
            isCompleted: true,
          ),
          ChecklistItem(
            id: 'kyc-pan',
            title: 'PAN',
            note: 'Clear e-PAN PDF for tax identifier verification',
          ),
          ChecklistItem(
            id: 'kyc-address',
            title: 'Utility Bill',
            note: 'Latest 3 months electricity or water bill',
          ),
        ],
      ),
      DocumentChecklist(
        id: 'starter-scholarship',
        title: 'Scholarship Application',
        purpose: 'Academic records and income/community certificates',
        updatedAt: now,
        items: const [
          ChecklistItem(
            id: 'sch-marksheet',
            title: '12th / Higher Secondary Marksheet',
            note: '300 DPI color scan',
          ),
          ChecklistItem(
            id: 'sch-income',
            title: 'Income Certificate',
            note: 'Current financial year digitally signed PDF',
          ),
          ChecklistItem(
            id: 'sch-community',
            title: 'Community Certificate',
            note: 'State e-District issued PDF',
          ),
        ],
      ),
    ];
  }

  /// Loads saved checklists, or returns [starterChecklists] if none are stored yet.
  Future<List<DocumentChecklist>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) {
      final starters = starterChecklists();
      await save(starters);
      return starters;
    }

    final decoded = jsonDecode(raw);
    if (decoded is! List) return starterChecklists();

    return [
      for (final entry in decoded)
        if (entry is Map<String, dynamic>) DocumentChecklist.fromJson(entry),
    ];
  }

  /// Persists the full list of checklists locally as JSON.
  Future<void> save(List<DocumentChecklist> checklists) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode([for (final c in checklists) c.toJson()]);
    await prefs.setString(storageKey, encoded);
  }
}
