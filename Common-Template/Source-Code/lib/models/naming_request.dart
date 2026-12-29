/// Supported filename formatting conventions for Filevia's Naming Helper.
enum NamingStyle {
  organized(
    label: 'Organized',
    example: '2026_Aadhaar_Arjun_Kumar_ID_Proof_KYC.pdf',
    description: 'Year-first underscore format that sorts chronologically.',
  ),
  snakeCase(
    label: 'snake_case',
    example: 'aadhaar_arjun_kumar_id_proof_2026_kyc.pdf',
    description: 'Lowercase words separated by underscores for strict portals.',
  ),
  kebabCase(
    label: 'kebab-case',
    example: 'aadhaar-arjun-kumar-id-proof-2026-kyc.pdf',
    description: 'Lowercase hyphen-separated format ideal for web uploads.',
  ),
  compact(
    label: 'Compact',
    example: 'Aadhaar_ArjunKumar_IDProof_2026_KYC.pdf',
    description: 'Short PascalCase segments with minimal length.',
  );

  const NamingStyle({
    required this.label,
    required this.example,
    required this.description,
  });

  final String label;
  final String example;
  final String description;
}

/// Common output file extensions supported by the Naming Helper.
enum FileExtensionOption {
  pdf('pdf', 'PDF'),
  jpg('jpg', 'JPG'),
  png('png', 'PNG'),
  docx('docx', 'DOCX');

  const FileExtensionOption(this.extension, this.label);

  final String extension;
  final String label;
}

/// User inputs for generating a clean, organized document filename.
class DocumentNamingRequest {
  const DocumentNamingRequest({
    this.documentName = '',
    this.personName = '',
    this.documentType = '',
    this.issueYear = '',
    this.purpose = '',
    this.style = NamingStyle.organized,
    this.fileExtension = FileExtensionOption.pdf,
  });

  final String documentName;
  final String personName;
  final String documentType;
  final String issueYear;
  final String purpose;
  final NamingStyle style;
  final FileExtensionOption fileExtension;

  bool get hasAnyInput =>
      documentName.trim().isNotEmpty ||
      personName.trim().isNotEmpty ||
      documentType.trim().isNotEmpty ||
      issueYear.trim().isNotEmpty ||
      purpose.trim().isNotEmpty;

  DocumentNamingRequest copyWith({
    String? documentName,
    String? personName,
    String? documentType,
    String? issueYear,
    String? purpose,
    NamingStyle? style,
    FileExtensionOption? fileExtension,
  }) {
    return DocumentNamingRequest(
      documentName: documentName ?? this.documentName,
      personName: personName ?? this.personName,
      documentType: documentType ?? this.documentType,
      issueYear: issueYear ?? this.issueYear,
      purpose: purpose ?? this.purpose,
      style: style ?? this.style,
      fileExtension: fileExtension ?? this.fileExtension,
    );
  }
}

/// Result produced by `DocumentNamingService`.
class GeneratedFileName {
  const GeneratedFileName({
    required this.fileName,
    required this.folderPath,
    required this.style,
    required this.isLengthSafe,
    this.warningMessage,
  });

  final String fileName;
  final String folderPath;
  final NamingStyle style;
  final bool isLengthSafe;
  final String? warningMessage;

  String get fullPath => '$folderPath$fileName';

  int get characterCount => fileName.length;
}
