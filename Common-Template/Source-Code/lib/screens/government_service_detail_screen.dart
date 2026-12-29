import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

/// Detailed information view for a government document service with verified
/// official portal reference links and offline copy-to-clipboard support.
class GovernmentServiceDetailScreen extends StatelessWidget {
  const GovernmentServiceDetailScreen({
    super.key,
    required this.service,
  });

  final GovernmentService service;

  Future<void> _copyLink(BuildContext context, OfficialLink link) async {
    await Clipboard.setData(ClipboardData(text: link.url));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Copied official link: ${link.domain}'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(service.title, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingLg),
          child: ResponsiveContainer(
            maxWidth: 920,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconTile(
                            icon: service.icon,
                            tone: service.tone,
                            size: 56,
                            iconSize: AppConstants.iconLg,
                          ),
                          const SizedBox(width: AppConstants.spacingMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: AppConstants.spacingSm,
                                  runSpacing: AppConstants.spacingXs,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      service.title,
                                      style: textTheme.headlineSmall,
                                    ),
                                    StatusBadge(
                                      label: service.category,
                                      tone: service.tone,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppConstants.spacingXs),
                                Text(
                                  service.issuingAuthority,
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
                      Text(service.summary, style: textTheme.bodyLarge),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLg),
                const SectionHeader(
                  title: 'Key Information',
                  subtitle: 'Validity, processing guidance, and common uses.',
                ),
                const SizedBox(height: AppConstants.spacingSm),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoRow(
                        icon: Icons.verified_outlined,
                        tone: AppTone.success,
                        label: 'Validity',
                        value: service.validityInfo,
                      ),
                      const Divider(height: AppConstants.spacingLg),
                      _InfoRow(
                        icon: Icons.info_outline_rounded,
                        tone: AppTone.info,
                        label: 'Processing Note',
                        value: service.processingNote,
                      ),
                      const Divider(height: AppConstants.spacingLg),
                      Text('Common Uses', style: textTheme.titleSmall),
                      const SizedBox(height: AppConstants.spacingSm),
                      for (final use in service.keyUses)
                        _BulletRow(
                          icon: Icons.check_circle_outline_rounded,
                          text: use,
                          iconColor: theme.colorScheme.primary,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLg),
                const SectionHeader(
                  title: 'Required Documents',
                  subtitle: 'General checklist — verify exact items on the official portal.',
                ),
                const SizedBox(height: AppConstants.spacingSm),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final doc in service.requiredDocuments)
                        _BulletRow(
                          icon: Icons.description_outlined,
                          text: doc,
                          iconColor: theme.colorScheme.secondary,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLg),
                const SectionHeader(
                  title: 'Verified Official Links',
                  subtitle:
                      'Tap Copy link to open safely in your browser. Always verify official .gov.in domains.',
                ),
                const SizedBox(height: AppConstants.spacingSm),
                Column(
                  children: [
                    for (var i = 0; i < service.officialLinks.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppConstants.spacingSm),
                      _OfficialLinkCard(
                        link: service.officialLinks[i],
                        onCopy: () => _copyLink(context, service.officialLinks[i]),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppConstants.spacingMd),
                SurfaceCard(
                  color: theme.colorScheme.surfaceContainerLow,
                  padding: const EdgeInsets.all(AppConstants.spacingMd),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.security_rounded,
                        size: AppConstants.iconSm,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: AppConstants.spacingSm),
                      Expanded(
                        child: Text(
                          'Safety tip: Filevia works offline and never asks for OTPs or passwords. Always verify you are on the official government domain before entering personal details.',
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.tone,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final AppTone tone;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconTile(icon: icon, tone: tone, size: 38, iconSize: 18),
        const SizedBox(width: AppConstants.spacingMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(value, style: textTheme.bodyMedium),
            ],
          ),
        ),
      ],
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
            alignment: WrapAlignment.spaceBetween,
            children: [
              StatusBadge(
                label: link.isPrimary ? 'Official Portal' : 'Verified',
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
