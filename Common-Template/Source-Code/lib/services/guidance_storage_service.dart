import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'document_category_catalog.dart';
import 'document_guidance_service.dart';
import 'government_service_catalog.dart';
import 'input_sanitizer.dart';

/// Offline-first local cache for Filevia's document guidance summaries,
/// required information, preparation steps, and official portal references.
class GuidanceStorageService {
  const GuidanceStorageService();

  static const String storageKey = 'filevia_guidance_cache_v1';

  /// Serializes all 8 verified government services and 12 category guides
  /// into local `SharedPreferences` storage so guidance is always available
  /// offline.
  Future<int> warmCache() async {
    final prefs = await SharedPreferences.getInstance();
    final entries = <Map<String, dynamic>>[];

    for (final service in GovernmentServiceCatalog.services) {
      final g = DocumentGuidanceService.fromGovernmentService(service);
      entries.add(_toJson(g));
    }

    for (final category in DocumentCategoryCatalog.categories) {
      for (final doc in category.documents) {
        if (doc.linkedServiceId != null) continue;
        final g = DocumentGuidanceService.fromCategoryDocument(doc);
        entries.add(_toJson(g));
      }
    }

    await prefs.setString(storageKey, jsonEncode(entries));
    return entries.length;
  }

  /// Returns the number of locally cached guidance entries, or `0` if empty.
  Future<int> cachedCount() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return 0;
    final decoded = InputSanitizer.tryDecodeJsonList(raw);
    return decoded?.length ?? 0;
  }

  /// Reads a cached guidance summary by [id] if present locally.
  Future<Map<String, dynamic>?> getCachedById(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return null;
    final decoded = InputSanitizer.tryDecodeJsonList(raw);
    if (decoded == null) return null;
    for (final item in decoded) {
      if (item['id'] == id) return item;
    }
    return null;
  }

  Map<String, dynamic> _toJson(DocumentGuidance g) => {
        'id': g.id,
        'title': g.title,
        'category': g.category,
        'issuingAuthority': g.issuingAuthority,
        'purpose': g.purpose,
        'isOfficialSourceVerified': g.isOfficialSourceVerified,
        'requiredInformation': g.requiredInformation,
        'preparationSteps': g.preparationSteps,
        'acceptedFormats': g.acceptedFormats,
        'officialLinks': [
          for (final link in g.officialLinks)
            {
              'label': link.label,
              'url': link.url,
              'domain': link.domain,
              'isPrimary': link.isPrimary,
            },
        ],
      };
}
