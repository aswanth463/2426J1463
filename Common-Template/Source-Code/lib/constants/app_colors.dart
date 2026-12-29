import 'package:material_ui/material_ui.dart';

/// Government-services inspired color tokens for Filevia.
///
/// Built around an authoritative navy blue primary, crisp white cards,
/// soft cool-light backgrounds, and accessible semantic status hues.
abstract final class AppColors {
  // Brand — Navy & Civic Slate
  static const Color navy = Color(0xFF0F2942);
  static const Color navyMedium = Color(0xFF1A3E63);
  static const Color navyLight = Color(0xFF255380);
  static const Color civicBlue = Color(0xFF2E6B8A);
  static const Color accentGold = Color(0xFFC98A1C);

  // Dark-mode brand counterparts (WCAG AA contrast on deep navy surfaces)
  static const Color darkPrimary = Color(0xFF7AB3E8);
  static const Color darkPrimaryContainer = Color(0xFF1B3B5C);
  static const Color darkSecondary = Color(0xFF67B8D4);
  static const Color darkAccentGold = Color(0xFFE3A93A);

  // Light theme surfaces & neutrals
  static const Color lightBackground = Color(0xFFF4F6FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceTint = Color(0xFFEBF0F6);
  static const Color lightBorder = Color(0xFFD7E0EB);
  static const Color lightTextPrimary = Color(0xFF102437);
  static const Color lightTextSecondary = Color(0xFF4B6075);
  static const Color lightTextMuted = Color(0xFF6B7E91);

  // Dark theme surfaces & neutrals
  static const Color darkBackground = Color(0xFF0A1624);
  static const Color darkSurface = Color(0xFF112236);
  static const Color darkSurfaceTint = Color(0xFF18304A);
  static const Color darkBorder = Color(0xFF25415E);
  static const Color darkTextPrimary = Color(0xFFEBF2F8);
  static const Color darkTextSecondary = Color(0xFFAEC0D2);
  static const Color darkTextMuted = Color(0xFF7D93A8);

  // Semantic status colors (light foreground / soft container)
  static const Color success = Color(0xFF146C43);
  static const Color successContainer = Color(0xFFE6F4EC);
  static const Color successDark = Color(0xFF6FD39F);
  static const Color successContainerDark = Color(0xFF123626);

  static const Color warning = Color(0xFF9A5B00);
  static const Color warningContainer = Color(0xFFFDF3E1);
  static const Color warningDark = Color(0xFFF0B95B);
  static const Color warningContainerDark = Color(0xFF3E2A0B);

  static const Color error = Color(0xFFB42318);
  static const Color errorContainer = Color(0xFFFDECEB);
  static const Color errorDark = Color(0xFFF38B82);
  static const Color errorContainerDark = Color(0xFF421A17);

  static const Color info = Color(0xFF175CD3);
  static const Color infoContainer = Color(0xFFEAF2FE);
  static const Color infoDark = Color(0xFF84B4FA);
  static const Color infoContainerDark = Color(0xFF142B4D);
}
