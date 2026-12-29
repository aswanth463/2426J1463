import 'package:material_ui/material_ui.dart';

import '../widgets/icon_tile.dart';
import 'document_category.dart';
import 'government_service.dart';

/// Unified searchable document item spanning both official government portals
/// and categorized guide documents.
class SearchResultItem {
  const SearchResultItem({
    required this.id,
    required this.title,
    required this.category,
    required this.subtitle,
    required this.keywords,
    required this.icon,
    required this.tone,
    this.service,
    this.categoryDocument,
  });

  final String id;
  final String title;
  final String category;
  final String subtitle;
  final List<String> keywords;
  final IconData icon;
  final AppTone tone;
  final GovernmentService? service;
  final CategoryDocumentItem? categoryDocument;

  bool get isOfficialService => service != null;

  /// Returns a relevance score (lower is better), or `null` if no match.
  int? matchRank(String normalizedQuery) {
    if (normalizedQuery.isEmpty) return 100;

    final titleLower = title.toLowerCase();
    final categoryLower = category.toLowerCase();
    final subtitleLower = subtitle.toLowerCase();

    if (titleLower == normalizedQuery) return 0;
    if (titleLower.startsWith(normalizedQuery)) return 1;
    if (titleLower.contains(normalizedQuery)) return 2;
    if (keywords.any((k) => k == normalizedQuery)) return 3;
    if (keywords.any((k) => k.startsWith(normalizedQuery))) return 4;
    if (keywords.any((k) => k.contains(normalizedQuery))) return 5;
    if (categoryLower.contains(normalizedQuery)) return 6;
    if (subtitleLower.contains(normalizedQuery)) return 7;
    return null;
  }
}
