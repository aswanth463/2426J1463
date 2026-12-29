import 'package:material_ui/material_ui.dart';

import '../widgets/icon_tile.dart';

/// Individual document entry listed inside a document category.
class CategoryDocumentItem {
  const CategoryDocumentItem({
    required this.id,
    required this.title,
    required this.categoryTitle,
    required this.subtitle,
    required this.issuingAuthority,
    required this.summary,
    required this.formatHint,
    required this.checklistTips,
    required this.icon,
    required this.tone,
    this.linkedServiceId,
  });

  final String id;
  final String title;
  final String categoryTitle;
  final String subtitle;
  final String issuingAuthority;
  final String summary;
  final String formatHint;
  final List<String> checklistTips;
  final IconData icon;
  final AppTone tone;

  /// Optional ID referencing an entry in `GovernmentServiceCatalog`.
  /// When present, opening this document navigates to the verified service
  /// detail page with official government links.
  final String? linkedServiceId;
}

/// Logical grouping of documents with icon, description, and nested items.
class DocumentCategoryItem {
  const DocumentCategoryItem({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.tone,
    required this.documents,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final AppTone tone;
  final List<CategoryDocumentItem> documents;
}
