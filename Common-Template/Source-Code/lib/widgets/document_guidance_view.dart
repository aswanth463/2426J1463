import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../screens/document_naming_helper_screen.dart';
import '../screens/pdf_preview_screen.dart';
import '../services/pdf_report_service.dart';
import 'icon_tile.dart';
import 'responsive_container.dart';
import 'section_header.dart';
import 'status_badge.dart';
import 'surface_card.dart';

/// Shared detailed guidance layout used by both verified government services
/// and general document category entries. Explicitly distinguishes verified
/// official facts from illustrative examples.
class DocumentGuidanceView extends StatelessWidget {
  const DocumentGuidanceView({
    super.key,
    required this.guidance,
  });

  final DocumentGuidance guidance;

  Future<void> _copyText(
    BuildContext context,
    String value,
    String feedback,
  ) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(feedback)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingLg),
        child: ResponsiveContainer(
          maxWidth: 920,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Card
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconTile(
                          icon: guidance.icon,
                          tone: guidance.tone,
                          size: 56,
                          iconSize: AppConstants.iconLg,
                        ),
                        const SizedBox(width: AppConstants.spacingMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                guidance.title,
                                style: textTheme.headlineSmall,
                              ),
                              const SizedBox(height: AppConstants.spacingXs),
                              Text(
                                guidance.issuingAuthority,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spacingMd),
                    Wrap(
                      spacing: AppConstants.spacingSm,
                      runSpacing: AppConstants.spacingXs,
                      children: [
                        StatusBadge(
                          label: guidance.category,
                          tone: guidance.tone,
                        ),
                        StatusBadge(
                          label: guidance.isOfficialSourceVerified
                              ? 'Verified Official Source'
                              : 'General Guidance',
                          tone: guidance.isOfficialSourceVerified
                              ? AppTone.success
                              : AppTone.info,
                          icon: guidance.isOfficialSourceVerified
                              ? Icons.verified_outlined
                              : Icons.info_outline_rounded,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spacingMd),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => PdfPreviewScreen(
                              title: '${guidance.title} PDF',
                              fileName: '${guidance.title}_Guidance_Report.pdf',
                              buildPdf: () =>
                                  PdfReportService.buildGuidancePdf(guidance),
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                      label: const Text('Export PDF Report'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              // Transparency Legend
              SurfaceCard(
                color: theme.colorScheme.surfaceContainerLow,
                padding: const EdgeInsets.all(AppConstants.spacingMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How to read these labels',
                      style: textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    const Wrap(
                      spacing: AppConstants.spacingSm,
                      runSpacing: AppConstants.spacingXs,
                      children: [
                        StatusBadge(
                          label: 'Verified Info',
                          tone: AppTone.success,
                          icon: Icons.verified_outlined,
                        ),
                        StatusBadge(
                          label: 'Example Only',
                          tone: AppTone.warning,
                          icon: Icons.lightbulb_outline_rounded,
                        ),
                        StatusBadge(
                          label: 'General Guidance',
                          tone: AppTone.info,
                          icon: Icons.info_outline_rounded,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spacingXs),
                    Text(
                      'Official portal URLs and issuing authorities are marked Verified Info. Sample filenames use a placeholder name ("Arjun Kumar") and are clearly marked Example Only.',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              // Document Purpose
              SectionHeader(
                title: 'Document Purpose',
                trailing: StatusBadge(
                  label: guidance.isOfficialSourceVerified
                      ? 'Verified Info'
                      : 'General Guidance',
                  tone: guidance.isOfficialSourceVerified
                      ? AppTone.success
                      : AppTone.info,
                ),
              ),
              const SizedBox(height: AppConstants.spacingSm),
              SurfaceCard(
                child: Text(guidance.purpose, style: textTheme.bodyLarge),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              // Required Information
              const SectionHeader(
                title: 'Required Information',
                subtitle: 'Details and proofs to keep ready before applying or uploading.',
              ),
              const SizedBox(height: AppConstants.spacingSm),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final item in guidance.requiredInformation)
                      _BulletRow(
                        icon: Icons.check_circle_outline_rounded,
                        text: item,
                        iconColor: theme.colorScheme.primary,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              // Preparation Steps
              const SectionHeader(
                title: 'Preparation Steps',
                subtitle: 'Follow these steps to prepare a clear, ready-to-use copy.',
                trailing: StatusBadge(
                  label: 'General Guidance',
                  tone: AppTone.info,
                ),
              ),
              const SizedBox(height: AppConstants.spacingSm),
              SurfaceCard(
                child: Column(
                  children: [
                    for (var i = 0; i < guidance.preparationSteps.length; i++) ...[
                      if (i > 0) const Divider(height: AppConstants.spacingMd),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusPill,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${i + 1}',
                              style: textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppConstants.spacingMd),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                guidance.preparationSteps[i],
                                style: textTheme.bodyMedium,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              // Naming Examples
              const SectionHeader(
                title: 'Naming Examples',
                subtitle:
                    'Illustrative filenames using placeholder data — customize with your own details.',
                trailing: StatusBadge(
                  label: 'Example Only',
                  tone: AppTone.warning,
                  icon: Icons.lightbulb_outline_rounded,
                ),
              ),
              const SizedBox(height: AppConstants.spacingSm),
              SurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < guidance.namingExamples.length; i++) ...[
                      if (i > 0) const Divider(),
                      ListTile(
                        leading: const IconTile(
                          icon: Icons.drive_file_rename_outline_rounded,
                          tone: AppTone.warning,
                          size: 38,
                          iconSize: 18,
                        ),
                        title: Text(
                          guidance.namingExamples[i],
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        subtitle: Text(
                          'Example ${i + 1} (placeholder name)',
                          style: textTheme.labelSmall,
                        ),
                        trailing: IconButton(
                          tooltip: 'Copy example ${i + 1}',
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          onPressed: () => _copyText(
                            context,
                            guidance.namingExamples[i],
                            'Copied example filename',
                          ),
                        ),
                      ),
                    ],
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.all(AppConstants.spacingMd),
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => DocumentNamingHelperScreen(
                                initialRequest: guidance.namingPreset,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.drive_file_rename_outline_rounded,
                          size: 18,
                        ),
                        label: const Text('Try in Naming Helper'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              // Accepted Formats
              const SectionHeader(
                title: 'Accepted Formats',
                subtitle: 'Typical formats for digital storage and portal uploads.',
                trailing: StatusBadge(
                  label: 'General Guidance',
                  tone: AppTone.info,
                ),
              ),
              const SizedBox(height: AppConstants.spacingSm),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppConstants.spacingSm,
                      runSpacing: AppConstants.spacingSm,
                      children: [
                        for (final format in guidance.acceptedFormats)
                          StatusBadge(
                            label: format,
                            tone: AppTone.secondary,
                            icon: Icons.insert_drive_file_outlined,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    Text(guidance.formatNote, style: textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              // Official Application Links
              SectionHeader(
                title: 'Official Application Links',
                subtitle: guidance.isOfficialSourceVerified
                    ? 'Verified official portals. Always confirm the .gov.in domain before entering details.'
                    : 'No single central portal applies to this document type.',
                trailing: StatusBadge(
                  label: guidance.isOfficialSourceVerified
                      ? 'Verified Info'
                      : 'Not Listed',
                  tone: guidance.isOfficialSourceVerified
                      ? AppTone.success
                      : AppTone.secondary,
                ),
              ),
              const SizedBox(height: AppConstants.spacingSm),
              if (guidance.officialLinks.isNotEmpty) ...[
                SurfaceCard(
                  color: theme.colorScheme.surfaceContainerLow,
                  padding: const EdgeInsets.all(AppConstants.spacingMd),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const IconTile(
                        icon: Icons.wifi_off_rounded,
                        tone: AppTone.warning,
                        size: 38,
                        iconSize: 18,
                      ),
                      const SizedBox(width: AppConstants.spacingMd),
                      Expanded(
                        child: Text(
                          'Online-only portals: An internet connection is required to open external .gov.in websites. You can still copy verified links offline.',
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingSm),
                Column(
                  children: [
                    for (var i = 0; i < guidance.officialLinks.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppConstants.spacingSm),
                      _OfficialLinkCard(
                        link: guidance.officialLinks[i],
                        onCopy: () => _copyText(
                          context,
                          guidance.officialLinks[i].url,
                          'Copied ${guidance.officialLinks[i].domain} — internet connection required to open this official portal.',
                        ),
                      ),
                    ],
                  ],
                ),
              ] else
                SurfaceCard(
                  color: theme.colorScheme.surfaceContainerLow,
                  padding: const EdgeInsets.all(AppConstants.spacingMd),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const IconTile(
                        icon: Icons.account_balance_outlined,
                        tone: AppTone.info,
                        size: 40,
                        iconSize: 18,
                      ),
                      const SizedBox(width: AppConstants.spacingMd),
                      Expanded(
                        child: Text(
                          'Issued directly by ${guidance.issuingAuthority}. Filevia does not list unverified third-party links for this record.',
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BulletRow extends StatelessWidget {
  const _BulletRow({
    required this.icon,
    required this.text,
    required this.iconColor,
  });

  final IconData icon;
  final String text;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: AppConstants.spacingSm),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _OfficialLinkCard extends StatelessWidget {
  const _OfficialLinkCard({
    required this.link,
    required this.onCopy,
  });

  final OfficialLink link;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SurfaceCard(
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const IconTile(
                icon: Icons.public_rounded,
                tone: AppTone.success,
                size: 42,
                iconSize: 20,
              ),
              const SizedBox(width: AppConstants.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(link.label, style: textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(
                      link.url,
                      style: textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Wrap(
            spacing: AppConstants.spacingSm,
            runSpacing: AppConstants.spacingSm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusBadge(
                label: link.isPrimary ? 'Official Portal' : 'Verified Info',
                tone: AppTone.success,
                icon: Icons.verified_outlined,
              ),
              OutlinedButton.icon(
                onPressed: onCopy,
                icon: const Icon(Icons.copy_rounded, size: 16),
                label: const Text('Copy link'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
