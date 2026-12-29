import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import 'icon_tile.dart';
import 'status_badge.dart';
import 'surface_card.dart';

/// Government-services style quick-access card with icon tile, title,
/// description, optional status badge, and tap navigation affordance.
class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.tone = AppTone.primary,
    this.badgeLabel,
    this.badgeTone,
    this.badgeIcon,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final AppTone tone;
  final String? badgeLabel;
  final AppTone? badgeTone;
  final IconData? badgeIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(icon: icon, tone: tone),
              const Spacer(),
              if (badgeLabel != null)
                StatusBadge(
                  label: badgeLabel!,
                  tone: badgeTone ?? tone,
                  icon: badgeIcon,
                )
              else if (onTap != null)
                Icon(
                  Icons.arrow_forward_rounded,
                  size: AppConstants.iconSm,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppConstants.spacingXs),
          Text(
            description,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
