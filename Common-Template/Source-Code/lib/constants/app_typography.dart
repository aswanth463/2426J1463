import 'package:material_ui/material_ui.dart';

/// Consistent, high-legibility typography scale for Filevia.
///
/// Uses platform system sans-serif families so rendering remains crisp
/// and completely offline-first across Android and Web.
abstract final class AppTypography {
  static const List<String> fallbackFamilies = [
    'Segoe UI',
    'Roboto',
    'Helvetica Neue',
    'Arial',
    'sans-serif',
  ];

  static TextTheme buildTextTheme({
    required Color primaryText,
    required Color secondaryText,
  }) {
    TextStyle style({
      required double size,
      required FontWeight weight,
      required double height,
      double letterSpacing = 0,
      Color? color,
    }) {
      return TextStyle(
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacing,
        color: color ?? primaryText,
        fontFamilyFallback: fallbackFamilies,
      );
    }

    return TextTheme(
      displaySmall: style(
        size: 32,
        weight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.5,
      ),
      headlineMedium: style(
        size: 26,
        weight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.3,
      ),
      headlineSmall: style(
        size: 22,
        weight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.2,
      ),
      titleLarge: style(
        size: 18,
        weight: FontWeight.w600,
        height: 1.35,
      ),
      titleMedium: style(
        size: 16,
        weight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0.1,
      ),
      titleSmall: style(
        size: 14,
        weight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0.1,
      ),
      bodyLarge: style(
        size: 16,
        weight: FontWeight.w400,
        height: 1.5,
      ),
      bodyMedium: style(
        size: 14,
        weight: FontWeight.w400,
        height: 1.5,
        color: secondaryText,
      ),
      bodySmall: style(
        size: 12,
        weight: FontWeight.w400,
        height: 1.45,
        color: secondaryText,
      ),
      labelLarge: style(
        size: 14,
        weight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.2,
      ),
      labelMedium: style(
        size: 12,
        weight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.3,
      ),
      labelSmall: style(
        size: 11,
        weight: FontWeight.w500,
        height: 1.2,
        letterSpacing: 0.4,
        color: secondaryText,
      ),
    );
  }
}
