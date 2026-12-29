import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import 'icon_tile.dart';
import 'status_badge.dart';
import 'surface_card.dart';

/// Reusable rounded card row for popular and recently viewed documents.
class DocumentListTile extends StatelessWidget {
  const DocumentListTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.tone = AppTone.primary,
    this.badgeLabel,
    this.badgeTone,
    this.trailingMeta,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final AppTone tone;
  final String? badgeLabel;
  final AppTone? badgeTone;
  final String? trailingMeta;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return SurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      child: Row(
        children: [
          IconTile(icon: icon, tone: tone, size: 44, iconSize: AppConstants.iconMd),
          const SizedBox(width: AppConstants.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (badgeLabel != null || trailingMeta != null) ...[
                  const SizedBox(height: AppConstants.spacingSm),
                  Wrap(
                    spacing: AppConstants.spacingSm,
                    runSpacing: AppConstants.spacingXs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (badgeLabel != null)
                        StatusBadge(
                          label: badgeLabel!,
                          tone: badgeTone ?? tone,
                        ),
                      if (trailingMeta != null)
                        Text(trailingMeta!, style: textTheme.labelSmall),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppConstants.spacingSm),
          Icon(
            Icons.chevron_right_rounded,
            size: AppConstants.iconMd,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
