import 'package:material_ui/material_ui.dart';

import '../widgets/icon_tile.dart';
import 'government_service.dart';
import 'naming_request.dart';

/// Complete, structured guidance model for a Filevia document page.
///
/// Clearly separates verified official source data ([isOfficialSourceVerified],
/// [officialLinks]) from illustrative user examples ([namingExamples]).
class DocumentGuidance {
  const DocumentGuidance({
    required this.id,
    required this.title,
    required this.category,
    required this.issuingAuthority,
    required this.purpose,
    required this.isOfficialSourceVerified,
    required this.requiredInformation,
    required this.preparationSteps,
    required this.namingExamples,
    required this.acceptedFormats,
    required this.formatNote,
    required this.officialLinks,
    required this.icon,
    required this.tone,
    required this.namingPreset,
  });

  final String id;
  final String title;
  final String category;
  final String issuingAuthority;
  final String purpose;

  /// True when backed by verified official government portal links.
  final bool isOfficialSourceVerified;

  final List<String> requiredInformation;
  final List<String> preparationSteps;

  /// Illustrative example filenames — always labeled as examples in the UI.
  final List<String> namingExamples;

  final List<String> acceptedFormats;
  final String formatNote;
  final List<OfficialLink> officialLinks;
  final IconData icon;
  final AppTone tone;
  final DocumentNamingRequest namingPreset;
}
