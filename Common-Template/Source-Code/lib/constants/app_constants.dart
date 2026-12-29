/// Application-wide layout, spacing, radius, and asset constants for Filevia.
abstract final class AppConstants {
  static const String appName = 'Filevia';
  static const String appTagline = 'Unified Digital Document Services';
  static const String appVersion = '1.0.0';

  // Layout spacing scale (4px baseline grid)
  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 16;
  static const double spacingLg = 24;
  static const double spacingXl = 32;
  static const double spacingXxl = 48;

  // Responsive layout constraints
  static const double maxContentWidth = 1200;
  static const double buttonHeight = 48;

  // Corner radii
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 20;
  static const double radiusPill = 999;

  // Icon sizes
  static const double iconSm = 18;
  static const double iconMd = 22;
  static const double iconLg = 28;
  static const double iconXl = 40;

  // Bundled asset paths
  static const String imagesDir = 'assets/images/';
  static const String iconsDir = 'assets/icons/';
  static const String fontsDir = 'assets/fonts/';
}
