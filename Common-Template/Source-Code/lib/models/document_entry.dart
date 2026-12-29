import 'package:material_ui/material_ui.dart';

import '../widgets/icon_tile.dart';

/// Metadata for a government service category shown on the Home dashboard.
class ServiceCategoryItem {
  const ServiceCategoryItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tone,
    required this.documentCount,
    required this.filterKey,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final AppTone tone;
  final int documentCount;

  /// Matching chip label in `ExploreScreen`.
  final String filterKey;
}

/// Popular government document checklist entry shown on the Home dashboard.
class PopularDocumentItem {
  const PopularDocumentItem({
    required this.id,
    required this.title,
    required this.department,
    required this.category,
    required this.icon,
    required this.tone,
    required this.statusLabel,
    required this.statusTone,
  });

  final String id;
  final String title;
  final String department;
  final String category;
  final IconData icon;
  final AppTone tone;
  final String statusLabel;
  final AppTone statusTone;
}

/// Recently viewed document summary displayed on the Home dashboard.
class RecentDocumentItem {
  const RecentDocumentItem({
    required this.id,
    required this.title,
    required this.category,
    required this.viewedAtLabel,
    required this.sizeLabel,
    required this.icon,
    required this.tone,
  });

  final String id;
  final String title;
  final String category;
  final String viewedAtLabel;
  final String sizeLabel;
  final IconData icon;
  final AppTone tone;
}
