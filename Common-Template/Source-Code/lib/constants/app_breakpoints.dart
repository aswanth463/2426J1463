import 'package:material_ui/material_ui.dart';

import 'app_constants.dart';

/// Window size classes for responsive Filevia layouts.
enum AppScreenSize {
  compact,
  medium,
  expanded,
}

/// Responsive breakpoint thresholds and helpers.
abstract final class AppBreakpoints {
  static const double mediumMin = 600;
  static const double expandedMin = 1024;

  static AppScreenSize fromWidth(double width) {
    if (width >= expandedMin) return AppScreenSize.expanded;
    if (width >= mediumMin) return AppScreenSize.medium;
    return AppScreenSize.compact;
  }

  static int gridColumns(double width) {
    return switch (fromWidth(width)) {
      AppScreenSize.expanded => 3,
      AppScreenSize.medium => 2,
      AppScreenSize.compact => 1,
    };
  }

  static double horizontalPadding(double width) {
    return switch (fromWidth(width)) {
      AppScreenSize.expanded => AppConstants.spacingXl,
      AppScreenSize.medium => AppConstants.spacingLg,
      AppScreenSize.compact => AppConstants.spacingMd,
    };
  }
}

/// Convenience extensions for responsive layout checks via [BuildContext].
extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  AppScreenSize get screenSize => AppBreakpoints.fromWidth(screenWidth);

  bool get isCompact => screenSize == AppScreenSize.compact;

  bool get isMedium => screenSize == AppScreenSize.medium;

  bool get isExpanded => screenSize == AppScreenSize.expanded;

  int get responsiveColumns => AppBreakpoints.gridColumns(screenWidth);

  double get contentPadding => AppBreakpoints.horizontalPadding(screenWidth);
}
