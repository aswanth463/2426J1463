import 'package:material_ui/material_ui.dart';

import '../widgets/icon_tile.dart';

/// Verified official government portal reference link.
class OfficialLink {
  const OfficialLink({
    required this.label,
    required this.url,
    required this.domain,
    this.isPrimary = false,
  });

  final String label;
  final String url;
  final String domain;
  final bool isPrimary;
}

/// Metadata and reference guidance for a government document service.
class GovernmentService {
  const GovernmentService({
    required this.id,
    required this.title,
    required this.category,
    required this.issuingAuthority,
    required this.shortDescription,
    required this.summary,
    required this.validityInfo,
    required this.processingNote,
    required this.keyUses,
    required this.requiredDocuments,
    required this.officialLinks,
    required this.icon,
    required this.tone,
  });

  final String id;
  final String title;
  final String category;
  final String issuingAuthority;
  final String shortDescription;
  final String summary;
  final String validityInfo;
  final String processingNote;
  final List<String> keyUses;
  final List<String> requiredDocuments;
  final List<OfficialLink> officialLinks;
  final IconData icon;
  final AppTone tone;
}
