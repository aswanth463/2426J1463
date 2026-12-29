import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import 'icon_tile.dart';
import 'surface_card.dart';

/// Compact rounded action tile used for dashboard quick-access shortcuts.
class QuickActionButton extends StatelessWidget {
  const QuickActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.tone = AppTone.primary,
    this.caption,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final AppTone tone;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconTile(
            icon: icon,
            tone: tone,
            size: 46,
            iconSize: AppConstants.iconMd,
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Text(
            label,
            style: textTheme.labelLarge,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (caption != null) ...[
            const SizedBox(height: 2),
            Text(
              caption!,
              style: textTheme.bodySmall,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
