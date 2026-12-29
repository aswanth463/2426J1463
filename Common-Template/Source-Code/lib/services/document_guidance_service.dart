import '../models/models.dart';
import 'document_naming_service.dart';

/// Builds structured [DocumentGuidance] for both verified government portal
/// services and general categorized document guides.
class DocumentGuidanceService {
  const DocumentGuidanceService._();

  static const Map<String, ({String purpose, List<String> steps, List<String> formats, String formatNote, String samplePurpose})>
      _serviceOverrides = {
    'aadhaar': (
      purpose:
          'Serve as a verifiable 12-digit biometric identity and address number for Indian residents across public and financial services.',
      steps: [
        'Confirm your mobile number is linked with Aadhaar to receive OTPs.',
        'Download e-Aadhaar from myAadhaar or scan both sides of the physical card.',
        'Ensure your photo, full name, date of birth, and address are sharp and unobstructed.',
        'Consider saving a masked Aadhaar copy for routine verification requests.',
      ],
      formats: ['PDF (e-Aadhaar)', 'JPG / JPEG', 'PNG'],
      formatNote:
          'Common portal format guidance. Check exact file-size caps on the portal where you upload.',
      samplePurpose: 'KYC',
    ),
    'pan': (
      purpose:
          'Provide a permanent 10-character tax identifier for income tax filing, banking KYC, and high-value financial transactions.',
      steps: [
        'Verify your full name and date of birth match your Aadhaar or passport records.',
        'Download Instant e-PAN or scan the front of your physical PAN card in bright lighting.',
        'Check Aadhaar-PAN linking status on the official Income Tax e-Filing portal.',
        'Keep the file stored securely offline and avoid unencrypted public sharing.',
      ],
      formats: ['PDF (e-PAN)', 'JPG / JPEG', 'PNG'],
      formatNote:
          'Typical accepted upload formats for tax and banking portals; verify portal-specific size limits.',
      samplePurpose: 'Tax Filing',
    ),
    'passport': (
      purpose:
          'Act as an official Government of India international travel document and verified proof of citizenship, identity, and address.',
      steps: [
        'Check passport expiry date (many countries require 6+ months remaining validity).',
        'Scan the front bio-data page and the last address/family details page together.',
        'Verify passport number, MRZ lines, and photo are completely clear with no glare.',
        'Book appointments and verify current fee/document rules directly on Passport Seva.',
      ],
      formats: ['PDF (combined pages)', 'JPG / JPEG', 'PNG'],
      formatNote:
          'Common travel and visa submission formats; verify embassy or Passport Seva limits before uploading.',
      samplePurpose: 'Visa',
    ),
    'voter-id': (
      purpose:
          'Verify electoral roll registration (EPIC) for voting and serve as an accepted photo identity proof.',
      steps: [
        'Check your voter details and polling station on the ECI Voter Services Portal.',
        'Download digital e-EPIC PDF or scan both sides of your physical card.',
        'Confirm EPIC number, name, and address match your current residence.',
        'Submit correction forms online if you have relocated constituencies.',
      ],
      formats: ['PDF (e-EPIC)', 'JPG / JPEG', 'PNG'],
      formatNote:
          'General digital storage and portal guidance; confirm exact upload requirements per service.',
      samplePurpose: 'Verification',
    ),
    'driving-licence': (
      purpose:
          'Authorize operation of specific motor vehicle classes across India and serve as official photo identification.',
      steps: [
        'Check licence validity period and authorized vehicle classes (e.g., MCWG, LMV).',
        'Scan both front and back sides of your licence card without cropping edges.',
        'For renewal or duplicates, verify required Form 1A medical details on Sarathi Parivahan.',
        'Keep a readable digital copy organized with your vehicle registration documents.',
      ],
      formats: ['PDF (front & back)', 'JPG / JPEG', 'PNG'],
      formatNote:
          'Typical RTO and verification portal formats; confirm state RTO size limits on Sarathi.',
      samplePurpose: 'Renewal',
    ),
    'ration-card': (
      purpose:
          'Document household membership for subsidized food grain entitlements under NFSA and serve as accepted address proof.',
      steps: [
        'Review listed family members and verify KYC completion status with your state portal.',
        'Scan the cover page and member details page clearly in full color.',
        'Use the central NFSA portal to jump to your specific State/UT Food & Civil Supplies site.',
        'Keep household updates recorded whenever family details or address change.',
      ],
      formats: ['PDF (multi-page)', 'JPG / JPEG', 'PNG'],
      formatNote:
          'General format guidance; check your State Food & Civil Supplies portal for exact specs.',
      samplePurpose: 'Address Proof',
    ),
    'income-certificate': (
      purpose:
          'Certify a household\'s annual income from all sources for scholarships, fee concessions, and welfare scheme eligibility.',
      steps: [
        'Confirm whether the certificate falls within the required financial year validity window.',
        'Gather supporting proofs (salary slips, ITR, or self-declaration) before applying.',
        'Download the digitally signed PDF issued by your state e-District / ServicePlus portal.',
        'Keep the certificate reference number visible for quick online verification.',
      ],
      formats: ['PDF (digitally signed)', 'JPG / JPEG', 'PNG'],
      formatNote:
          'Prefer the original digitally signed PDF from e-District; check receiving portal upload rules.',
      samplePurpose: 'Scholarship',
    ),
    'community-certificate': (
      purpose:
          'Formally certify an applicant\'s community/caste category for education admissions, scholarships, and public employment.',
      steps: [
        'Verify applicant name, parent\'s name, and community spelling match school and ID records.',
        'Gather lineage/supporting certificates requested by your state revenue office.',
        'Download the digitally signed PDF from your state e-District or ServicePlus portal.',
        'Check whether non-creamy layer renewals apply for your target application.',
      ],
      formats: ['PDF (digitally signed)', 'JPG / JPEG', 'PNG'],
      formatNote:
          'Prefer the digitally signed e-District PDF; verify exact portal requirements before submission.',
      samplePurpose: 'Admission',
    ),
  };

  /// Constructs complete guidance for one of the 8 verified government services.
  static DocumentGuidance fromGovernmentService(GovernmentService service) {
    final override = _serviceOverrides[service.id];
    final typeLabel = _mapCategoryToNamingType(service.category);
    final preset = DocumentNamingRequest(
      documentName: service.title,
      personName: 'Arjun Kumar',
      documentType: typeLabel,
      issueYear: '2026',
      purpose: override?.samplePurpose ?? 'Official',
      style: NamingStyle.organized,
      fileExtension: FileExtensionOption.pdf,
    );

    return DocumentGuidance(
      id: service.id,
      title: service.title,
      category: service.category,
      issuingAuthority: service.issuingAuthority,
      purpose: override?.purpose ?? service.summary,
      isOfficialSourceVerified: true,
      requiredInformation: service.requiredDocuments,
      preparationSteps: override?.steps ??
          [
            service.processingNote,
            'Verify all names and dates match your primary identity documents.',
            'Save a clean, glare-free PDF or image copy before uploading.',
          ],
      namingExamples: [
        DocumentNamingService.generate(preset).fileName,
        DocumentNamingService.generate(
          preset.copyWith(style: NamingStyle.snakeCase),
        ).fileName,
        DocumentNamingService.generate(
          preset.copyWith(
            style: NamingStyle.kebabCase,
            fileExtension: FileExtensionOption.jpg,
          ),
        ).fileName,
      ],
      acceptedFormats: override?.formats ?? const ['PDF', 'JPG / JPEG', 'PNG'],
      formatNote: override?.formatNote ??
          'Commonly accepted digital formats; always confirm exact portal specifications.',
      officialLinks: service.officialLinks,
      icon: service.icon,
      tone: service.tone,
      namingPreset: preset.copyWith(personName: ''),
    );
  }

  /// Constructs complete guidance for a general document category entry
  /// without fabricating official government URLs.
  static DocumentGuidance fromCategoryDocument(CategoryDocumentItem doc) {
    final typeLabel = _mapCategoryToNamingType(doc.categoryTitle);
    final preset = DocumentNamingRequest(
      documentName: doc.title,
      personName: 'Arjun Kumar',
      documentType: typeLabel,
      issueYear: '2026',
      purpose: 'Application',
      style: NamingStyle.organized,
      fileExtension: FileExtensionOption.pdf,
    );

    return DocumentGuidance(
      id: doc.id,
      title: doc.title,
      category: doc.categoryTitle,
      issuingAuthority: doc.issuingAuthority,
      purpose: doc.summary,
      isOfficialSourceVerified: false,
      requiredInformation: [
        'Issuing authority name, seal, or digital signature',
        'Full applicant name and reference/certificate number',
        'Date of issue and validity period (if applicable)',
        ...doc.checklistTips,
      ],
      preparationSteps: [
        'Obtain the original or digitally issued copy directly from ${doc.issuingAuthority}.',
        'Scan flat in good lighting at 300 DPI or download the original PDF directly.',
        'Check that borders, seals, signatures, and serial numbers are fully legible.',
        'Rename the file consistently using the Document Naming Helper before storing or sharing.',
      ],
      namingExamples: [
        DocumentNamingService.generate(preset).fileName,
        DocumentNamingService.generate(
          preset.copyWith(style: NamingStyle.snakeCase),
        ).fileName,
        DocumentNamingService.generate(
          preset.copyWith(
            style: NamingStyle.compact,
            fileExtension: FileExtensionOption.jpg,
          ),
        ).fileName,
      ],
      acceptedFormats: [
        doc.formatHint,
        'PDF (recommended)',
        'JPG / JPEG',
        'PNG',
      ],
      formatNote:
          'Recommended general storage guidance. Verify exact file format and size limits with the requesting organization.',
      officialLinks: const [],
      icon: doc.icon,
      tone: doc.tone,
      namingPreset: preset.copyWith(personName: ''),
    );
  }

  static String _mapCategoryToNamingType(String category) {
    return switch (category.trim().toLowerCase()) {
      'identity' => 'ID Proof',
      'address proof' => 'Address Proof',
      'education' => 'Academic',
      'financial' || 'tax' => 'Financial',
      'certificates' || 'government certificates' => 'Certificate',
      'transport' => 'ID Proof',
      'welfare' => 'Address Proof',
      _ => 'Other',
    };
  }
}
