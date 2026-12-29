import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import 'icon_tile.dart';

/// Accessible pill badge communicating verification or workflow status.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = AppTone.info,
    this.icon,
  });

  final String label;
  final AppTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = resolveToneColors(context, tone);
    final labelStyle = Theme.of(context).textTheme.labelMedium;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: colors.foreground),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: labelStyle?.copyWith(color: colors.foreground),
            ),
          ),
        ],
      ),
    );
  }
}
