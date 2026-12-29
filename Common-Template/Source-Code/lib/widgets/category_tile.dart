import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import 'icon_tile.dart';
import 'surface_card.dart';

/// Rounded card tile representing a government service category.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.countLabel,
    required this.onTap,
    this.tone = AppTone.primary,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String countLabel;
  final VoidCallback onTap;
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return SurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(
                icon: icon,
                tone: tone,
                size: 42,
                iconSize: AppConstants.iconSm,
              ),
              const Spacer(),
              Icon(
                Icons.arrow_outward_rounded,
                size: AppConstants.iconSm,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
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
          const SizedBox(height: AppConstants.spacingSm),
          Text(
            countLabel,
            style: textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
