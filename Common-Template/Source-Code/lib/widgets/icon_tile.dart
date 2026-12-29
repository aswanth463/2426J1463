import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';

/// Semantic tone variants for [IconTile] and [StatusBadge].
enum AppTone {
  primary,
  secondary,
  success,
  warning,
  error,
  info,
}

/// Resolves theme-aware foreground and container colors for an [AppTone].
({Color foreground, Color background}) resolveToneColors(
  BuildContext context,
  AppTone tone,
) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final scheme = theme.colorScheme;

  return switch (tone) {
    AppTone.primary => (
        foreground: scheme.primary,
        background: scheme.primaryContainer,
      ),
    AppTone.secondary => (
        foreground: scheme.secondary,
        background: isDark
            ? AppColors.darkSurfaceTint
            : AppColors.lightSurfaceTint,
      ),
    AppTone.success => (
        foreground: isDark ? AppColors.successDark : AppColors.success,
        background: isDark
            ? AppColors.successContainerDark
            : AppColors.successContainer,
      ),
    AppTone.warning => (
        foreground: isDark ? AppColors.warningDark : AppColors.warning,
        background: isDark
            ? AppColors.warningContainerDark
            : AppColors.warningContainer,
      ),
    AppTone.error => (
        foreground: isDark ? AppColors.errorDark : AppColors.error,
        background: isDark
            ? AppColors.errorContainerDark
            : AppColors.errorContainer,
      ),
    AppTone.info => (
        foreground: isDark ? AppColors.infoDark : AppColors.info,
        background: isDark
            ? AppColors.infoContainerDark
            : AppColors.infoContainer,
      ),
  };
}

/// Attractive rounded-square icon container for cards, lists, and headers.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    this.tone = AppTone.primary,
    this.size = 48,
    this.iconSize = AppConstants.iconMd,
  });

  final IconData icon;
  final AppTone tone;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = resolveToneColors(context, tone);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: iconSize,
        color: colors.foreground,
      ),
    );
  }
}
