import 'dart:convert';

/// Centralized input sanitization, validation, and crash-safe JSON helpers
/// for Filevia's offline-first local storage and forms.
class InputSanitizer {
  const InputSanitizer._();

  static final RegExp _controlChars = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]');
  static final RegExp _multiSpace = RegExp(r'\s+');
  static final RegExp _unsafeFolderChars = RegExp(r'[<>:"/\\|?*]+');

  /// Strips control characters, collapses excessive whitespace, and clamps
  /// length to [maxLength].
  static String cleanText(String? raw, {int maxLength = 120}) {
    if (raw == null || raw.isEmpty) return '';
    final stripped =
        raw.replaceAll(_controlChars, '').replaceAll(_multiSpace, ' ').trim();
    if (stripped.length <= maxLength) return stripped;
    return stripped.substring(0, maxLength).trim();
  }

  /// Sanitizes a folder name so it cannot contain path separators or
  /// illegal filesystem characters.
  static String cleanFolder(String? raw, {String fallback = 'General'}) {
    final cleaned = cleanText(raw, maxLength: 40)
        .replaceAll(_unsafeFolderChars, '')
        .trim();
    return cleaned.isEmpty ? fallback : cleaned;
  }

  /// Validates a required title field (e.g. checklist or bookmark name).
  static String? validateTitle(
    String? raw, {
    String fieldName = 'Title',
    int minLength = 2,
    int maxLength = 80,
  }) {
    final value = cleanText(raw, maxLength: maxLength + 1);
    if (value.isEmpty) {
      return '$fieldName is required.';
    }
    if (value.length < minLength) {
      return '$fieldName must be at least $minLength characters.';
    }
    if (value.length > maxLength) {
      return '$fieldName must be $maxLength characters or fewer.';
    }
    return null;
  }

  /// Validates an optional note/description field.
  static String? validateOptionalNote(String? raw, {int maxLength = 200}) {
    final value = cleanText(raw, maxLength: maxLength + 1);
    if (value.length > maxLength) {
      return 'Note must be $maxLength characters or fewer.';
    }
    return null;
  }

  /// Crash-safe JSON list decoder: returns `null` if [raw] is empty or
  /// malformed instead of throwing [FormatException].
  static List<Map<String, dynamic>>? tryDecodeJsonList(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return [
        for (final item in decoded)
          if (item is Map<String, dynamic>) item,
      ];
    } catch (_) {
      return null;
    }
  }

  /// Crash-safe JSON map decoder: returns `null` if [raw] is empty or
  /// malformed instead of throwing [FormatException].
  static Map<String, dynamic>? tryDecodeJsonMap(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }
}
