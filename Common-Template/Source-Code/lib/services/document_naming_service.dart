import '../models/models.dart';

/// Pure, offline filename generator and sanitizer for Filevia's main
/// Document Naming Helper.
class DocumentNamingService {
  const DocumentNamingService._();

  static const int maxRecommendedLength = 80;

  static const List<String> documentNamePresets = [
    'Aadhaar',
    'PAN',
    'Passport',
    'Driving Licence',
    '10th Marksheet',
    'Income Certificate',
    'Utility Bill',
  ];

  static const List<String> documentTypeOptions = [
    'ID Proof',
    'Address Proof',
    'Certificate',
    'Academic',
    'Financial',
    'Application',
    'Receipt',
    'Other',
  ];

  static const List<String> purposePresets = [
    'KYC',
    'Scholarship',
    'Job Application',
    'Visa',
    'Bank Loan',
    'Renewal',
    'Admission',
  ];

  static final RegExp _trailingExtension = RegExp(
    r'\.(pdf|jpe?g|png|docx?|webp|txt)$',
    caseSensitive: false,
  );

  static final RegExp _illegalChars = RegExp(r'[<>:"/\\|?*\x00-\x1F]+');
  static final RegExp _punctuation = RegExp(r'[^a-zA-Z0-9\s_-]+');
  static final RegExp _multiSpace = RegExp(r'[\s_-]+');
  static final RegExp _digitsOnly = RegExp(r'^\d{4}$');

  /// Validates the optional issue year string; returns an error message or `null`.
  static String? validateYear(String rawYear) {
    final trimmed = rawYear.trim();
    if (trimmed.isEmpty) return null;
    if (!_digitsOnly.hasMatch(trimmed)) {
      return 'Enter a 4-digit year (e.g. 2026).';
    }
    final parsed = int.parse(trimmed);
    if (parsed < 1900 || parsed > 2100) {
      return 'Year must be between 1900 and 2100.';
    }
    return null;
  }

  /// Generates a clean, filesystem-safe filename and suggested folder path.
  static GeneratedFileName generate(DocumentNamingRequest request) {
    final ext = request.fileExtension.extension;
    final cleanDoc = _cleanWords(request.documentName, stripExtension: true);
    final cleanPerson = _cleanWords(request.personName);
    final cleanType = _cleanWords(request.documentType);
    final cleanPurpose = _cleanWords(request.purpose);
    final yearError = validateYear(request.issueYear);
    final cleanYear =
        yearError == null ? request.issueYear.trim() : '';

    final orderedParts = switch (request.style) {
      NamingStyle.organized => <List<String>>[
          if (cleanYear.isNotEmpty) [cleanYear],
          if (cleanDoc.isNotEmpty) cleanDoc,
          if (cleanPerson.isNotEmpty) cleanPerson,
          if (cleanType.isNotEmpty) cleanType,
          if (cleanPurpose.isNotEmpty) cleanPurpose,
        ],
      NamingStyle.snakeCase || NamingStyle.kebabCase || NamingStyle.compact =>
        <List<String>>[
          if (cleanDoc.isNotEmpty) cleanDoc,
          if (cleanPerson.isNotEmpty) cleanPerson,
          if (cleanType.isNotEmpty) cleanType,
          if (cleanYear.isNotEmpty) [cleanYear],
          if (cleanPurpose.isNotEmpty) cleanPurpose,
        ],
    };

    final rawBase = orderedParts.isEmpty
        ? _fallbackBase(request.style)
        : _formatParts(orderedParts, request.style);

    final fileName = '$rawBase.$ext';
    final folderPath = _suggestFolder(
      documentType: request.documentType,
      year: cleanYear,
    );

    final isLengthSafe = fileName.length <= maxRecommendedLength;
    String? warning;
    if (!request.hasAnyInput) {
      warning = 'Enter details below to replace the sample filename.';
    } else if (yearError != null) {
      warning = 'Issue year ignored until it is a valid 4-digit year.';
    } else if (!isLengthSafe) {
      warning =
          'Filename is ${fileName.length} chars (over $maxRecommendedLength). Consider shortening fields.';
    }

    return GeneratedFileName(
      fileName: fileName,
      folderPath: folderPath,
      style: request.style,
      isLengthSafe: isLengthSafe,
      warningMessage: warning,
    );
  }

  /// Generates previews across every supported [NamingStyle].
  static List<GeneratedFileName> generateAllStyles(
    DocumentNamingRequest request,
  ) {
    return [
      for (final style in NamingStyle.values)
        generate(request.copyWith(style: style)),
    ];
  }

  static String _fallbackBase(NamingStyle style) {
    return switch (style) {
      NamingStyle.organized => 'Document_Filevia',
      NamingStyle.snakeCase => 'document_filevia',
      NamingStyle.kebabCase => 'document-filevia',
      NamingStyle.compact => 'DocumentFilevia',
    };
  }

  static List<String> _cleanWords(String input, {bool stripExtension = false}) {
    var value = input.trim();
    if (value.isEmpty) return const [];
    if (stripExtension) {
      value = value.replaceAll(_trailingExtension, '');
    }
    value = value
        .replaceAll(_illegalChars, ' ')
        .replaceAll(_punctuation, ' ')
        .replaceAll(_multiSpace, ' ')
        .trim();
    if (value.isEmpty) return const [];
    return value.split(' ').where((w) => w.isNotEmpty).toList();
  }

  static String _formatParts(List<List<String>> groups, NamingStyle style) {
    return switch (style) {
      NamingStyle.organized => groups
          .map((words) => words.map(_toTitleToken).join('_'))
          .join('_'),
      NamingStyle.snakeCase => groups
          .map((words) => words.map((w) => w.toLowerCase()).join('_'))
          .join('_'),
      NamingStyle.kebabCase => groups
          .map((words) => words.map((w) => w.toLowerCase()).join('-'))
          .join('-'),
      NamingStyle.compact => groups
          .map((words) => words.map(_toTitleToken).join())
          .join('_'),
    };
  }

  /// Preserves short all-caps acronyms (e.g. PAN, KYC, ID, SSLC) and digits;
  /// capitalizes normal words cleanly.
  static String _toTitleToken(String word) {
    if (word.isEmpty) return word;
    if (RegExp(r'^\d+$').hasMatch(word)) return word;
    if (word.length <= 4 && word == word.toUpperCase()) return word;
    return '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
  }

  static String _suggestFolder({
    required String documentType,
    required String year,
  }) {
    final typeFolder = switch (documentType.trim().toLowerCase()) {
      'id proof' => 'Identity',
      'address proof' => 'Address_Proof',
      'certificate' => 'Certificates',
      'academic' => 'Education',
      'financial' => 'Financial',
      'application' => 'Applications',
      'receipt' => 'Receipts',
      _ => 'General',
    };
    if (year.isNotEmpty) {
      return 'Filevia/$typeFolder/$year/';
    }
    return 'Filevia/$typeFolder/';
  }
}
