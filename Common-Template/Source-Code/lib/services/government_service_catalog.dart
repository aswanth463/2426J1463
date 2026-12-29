import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../widgets/icon_tile.dart';

/// Offline catalog of core Indian government document services with verified
/// official portal reference links.
class GovernmentServiceCatalog {
  const GovernmentServiceCatalog._();

  static const List<String> categories = [
    'All',
    'Identity',
    'Tax',
    'Transport',
    'Welfare',
    'Certificates',
  ];

  static const List<GovernmentService> services = [
    GovernmentService(
      id: 'aadhaar',
      title: 'Aadhaar',
      category: 'Identity',
      issuingAuthority: 'Unique Identification Authority of India (UIDAI)',
      shortDescription:
          '12-digit biometric identity number, e-Aadhaar download, and updates.',
      summary:
          'Aadhaar is India\'s verifiable 12-digit identity number issued to residents based on biometric and demographic details. Use the official UIDAI portals to download e-Aadhaar, check status, lock biometrics, or update details.',
      validityInfo: 'Lifetime validity; keep demographic details updated.',
      processingNote:
          'Online updates and e-Aadhaar downloads are available via myAadhaar with a registered mobile number.',
      keyUses: [
        'Digital e-Aadhaar download and PVC card ordering',
        'Identity and address verification for public services',
        'Biometric lock/unlock and update status tracking',
      ],
      requiredDocuments: [
        'Proof of Identity (PoI) such as Passport, PAN, or Voter ID',
        'Proof of Address (PoA) such as Utility Bill, Ration Card, or Bank Statement',
        'Proof of Date of Birth (when applicable)',
      ],
      officialLinks: [
        OfficialLink(
          label: 'UIDAI Official Portal',
          url: 'https://uidai.gov.in',
          domain: 'uidai.gov.in',
          isPrimary: true,
        ),
        OfficialLink(
          label: 'myAadhaar Self-Service Portal',
          url: 'https://myaadhaar.uidai.gov.in',
          domain: 'myaadhaar.uidai.gov.in',
        ),
      ],
      icon: Icons.fingerprint_rounded,
      tone: AppTone.primary,
    ),
    GovernmentService(
      id: 'pan',
      title: 'PAN',
      category: 'Tax',
      issuingAuthority: 'Income Tax Department, Government of India',
      shortDescription:
          'Permanent Account Number for tax filing, e-PAN, and Aadhaar linking.',
      summary:
          'PAN is a 10-character alphanumeric identifier issued by the Income Tax Department to track financial and tax transactions. Fresh applications and corrections are processed through the official Income Tax portal or authorized providers Protean and UTIITSL.',
      validityInfo: 'Lifetime validity (no periodic renewal required).',
      processingNote:
          'Instant e-PAN is available on the Income Tax e-Filing portal; reprints and corrections are handled via Protean or UTIITSL.',
      keyUses: [
        'Income tax return (ITR) filing and tax compliance',
        'Aadhaar-PAN linking and status verification',
        'High-value banking and financial documentation',
      ],
      requiredDocuments: [
        'Proof of Identity (Aadhaar, Passport, Voter ID, or Driving Licence)',
        'Proof of Address matching the application form',
        'Proof of Date of Birth and recent passport-size photograph (if physical)',
      ],
      officialLinks: [
        OfficialLink(
          label: 'Income Tax e-Filing Portal',
          url: 'https://www.incometax.gov.in',
          domain: 'incometax.gov.in',
          isPrimary: true,
        ),
        OfficialLink(
          label: 'Protean (formerly NSDL) PAN Services',
          url: 'https://onlineservices.proteantech.in/paam/endUserRegisterContact.html',
          domain: 'onlineservices.proteantech.in',
        ),
        OfficialLink(
          label: 'UTIITSL PAN Portal',
          url: 'https://www.pan.utiitsl.com',
          domain: 'pan.utiitsl.com',
        ),
      ],
      icon: Icons.credit_card_outlined,
      tone: AppTone.success,
    ),
    GovernmentService(
      id: 'passport',
      title: 'Passport',
      category: 'Identity',
      issuingAuthority: 'Ministry of External Affairs (Passport Seva)',
      shortDescription:
          'New passport applications, renewals, PCC, and status tracking.',
      summary:
          'Issued by the Ministry of External Affairs, the Indian Passport serves as an official international travel document and verified proof of citizenship, identity, and address.',
      validityInfo: 'Typically 10 years for adults and 5 years for minors.',
      processingNote:
          'Submit the form online, book an appointment at a Passport Seva Kendra (PSK), and track application status on the official portal.',
      keyUses: [
        'International travel and visa applications',
        'Police Clearance Certificate (PCC) requests',
        'Verified proof of citizenship, identity, and date of birth',
      ],
      requiredDocuments: [
        'Proof of Present Address (Aadhaar, Voter ID, Utility Bill, etc.)',
        'Proof of Date of Birth (Birth Certificate, School Certificate, or PAN)',
        'Existing passport (for renewal or reissue applications)',
      ],
      officialLinks: [
        OfficialLink(
          label: 'Passport Seva Official Portal',
          url: 'https://www.passportindia.gov.in',
          domain: 'passportindia.gov.in',
          isPrimary: true,
        ),
      ],
      icon: Icons.menu_book_outlined,
      tone: AppTone.info,
    ),
    GovernmentService(
      id: 'voter-id',
      title: 'Voter ID',
      category: 'Identity',
      issuingAuthority: 'Election Commission of India (ECI)',
      shortDescription:
          'EPIC registration, corrections, e-EPIC download, and polling lookup.',
      summary:
          'The Electors Photo Identity Card (EPIC) enables eligible Indian citizens aged 18 and above to participate in elections and also serves as an accepted photo identity document.',
      validityInfo: 'Valid while enrolled on the electoral roll.',
      processingNote:
          'Use the Voter Services Portal to register, request corrections, download e-EPIC, or locate your polling station.',
      keyUses: [
        'New voter registration and electoral roll verification',
        'Corrections in name, address, or photograph',
        'Digital e-EPIC download and polling booth lookup',
      ],
      requiredDocuments: [
        'Proof of Age / Date of Birth (for first-time registration)',
        'Proof of Ordinary Residence (address proof)',
        'Recent passport-size colour photograph',
      ],
      officialLinks: [
        OfficialLink(
          label: 'ECI Voter Services Portal',
          url: 'https://voters.eci.gov.in',
          domain: 'voters.eci.gov.in',
          isPrimary: true,
        ),
      ],
      icon: Icons.how_to_vote_outlined,
      tone: AppTone.secondary,
    ),
    GovernmentService(
      id: 'driving-licence',
      title: 'Driving Licence',
      category: 'Transport',
      issuingAuthority: 'Ministry of Road Transport and Highways (Parivahan)',
      shortDescription:
          'Learner\'s licence, driving licence applications, renewal, and duplicates.',
      summary:
          'Managed through the national Parivahan Sewa and Sarathi portals, a Driving Licence authorizes you to operate specific classes of motor vehicles across India and serves as official photo ID.',
      validityInfo:
          'Issued per statutory age-based validity rules; renewable online.',
      processingNote:
          'Select your state on Sarathi Parivahan to apply for learner\'s licence, permanent licence, renewal, or duplicate card.',
      keyUses: [
        'Learner\'s licence and permanent driving licence issuance',
        'Licence renewal, duplicate copy, and address change',
        'State-wise RTO appointment booking and status tracking',
      ],
      requiredDocuments: [
        'Proof of Age and Address (Aadhaar, Passport, etc.)',
        'Learner\'s Licence (when applying for permanent DL)',
        'Medical Certificate Form 1A (where required by age/vehicle class)',
      ],
      officialLinks: [
        OfficialLink(
          label: 'Parivahan Sewa Portal',
          url: 'https://parivahan.gov.in',
          domain: 'parivahan.gov.in',
          isPrimary: true,
        ),
        OfficialLink(
          label: 'Sarathi Driving Licence Services',
          url: 'https://sarathi.parivahan.gov.in',
          domain: 'sarathi.parivahan.gov.in',
        ),
      ],
      icon: Icons.directions_car_outlined,
      tone: AppTone.warning,
    ),
    GovernmentService(
      id: 'ration-card',
      title: 'Ration Card',
      category: 'Welfare',
      issuingAuthority: 'National Food Security Act (NFSA) / State Food Depts.',
      shortDescription:
          'Household food security entitlements, ONORC, and state portals.',
      summary:
          'Ration Cards are issued by respective State and UT Food & Civil Supplies departments under the National Food Security Act framework for subsidized food grain distribution and household identification.',
      validityInfo:
          'Periodic KYC and family member updates required by state rules.',
      processingNote:
          'Use the central NFSA portal to access Common Registration Facility links and your State/UT Food & Civil Supplies portal.',
      keyUses: [
        'Subsidized food grain entitlements at fair price shops',
        'One Nation One Ration Card (ONORC) portability checks',
        'Accepted household and address proof for state schemes',
      ],
      requiredDocuments: [
        'Proof of Residence / Address for the household',
        'Identity proof (Aadhaar) for listed family members',
        'Income details and passport-size photograph of head of family',
      ],
      officialLinks: [
        OfficialLink(
          label: 'Central NFSA Official Portal',
          url: 'https://nfsa.gov.in',
          domain: 'nfsa.gov.in',
          isPrimary: true,
        ),
        OfficialLink(
          label: 'UMANG Unified Services Portal',
          url: 'https://web.umang.gov.in',
          domain: 'web.umang.gov.in',
        ),
      ],
      icon: Icons.shopping_basket_outlined,
      tone: AppTone.error,
    ),
    GovernmentService(
      id: 'income-certificate',
      title: 'Income Certificate',
      category: 'Certificates',
      issuingAuthority: 'State Revenue Departments / e-District (ServicePlus)',
      shortDescription:
          'Official annual family income proof for scholarships and schemes.',
      summary:
          'An Income Certificate is issued by state revenue authorities through e-District or ServicePlus portals to certify a household\'s annual income from all sources.',
      validityInfo:
          'Typically valid for 1 financial year or as defined by your state.',
      processingNote:
          'Applications are decentralized by state. Access ServicePlus or search your state\'s official e-District portal to apply.',
      keyUses: [
        'Educational scholarships and fee concession applications',
        'Eligibility verification for state and central welfare schemes',
        'Subsidized housing, healthcare, and financial assistance',
      ],
      requiredDocuments: [
        'Identity and address proof (Aadhaar, Ration Card, or Voter ID)',
        'Salary slips, ITR, or self-declaration of annual income',
        'Passport-size photograph of the applicant',
      ],
      officialLinks: [
        OfficialLink(
          label: 'ServicePlus / National e-District',
          url: 'https://serviceonline.gov.in',
          domain: 'serviceonline.gov.in',
          isPrimary: true,
        ),
        OfficialLink(
          label: 'UMANG Unified Services Portal',
          url: 'https://web.umang.gov.in',
          domain: 'web.umang.gov.in',
        ),
      ],
      icon: Icons.receipt_long_outlined,
      tone: AppTone.success,
    ),
    GovernmentService(
      id: 'community-certificate',
      title: 'Community Certificate',
      category: 'Certificates',
      issuingAuthority: 'State Revenue Departments / e-District (ServicePlus)',
      shortDescription:
          'Official caste/community record for reservations and education.',
      summary:
          'A Community (Caste) Certificate formally verifies an applicant\'s community classification and is issued by the competent state revenue authority via e-District or ServicePlus portals.',
      validityInfo:
          'Issued per state guidelines; check renewal rules for non-creamy layer status.',
      processingNote:
          'Submitted and verified through your respective state\'s official e-District portal or integrated ServicePlus workflow.',
      keyUses: [
        'Higher education admissions and scholarship eligibility',
        'Public employment and competitive examination verification',
        'Access to designated government welfare programs',
      ],
      requiredDocuments: [
        'Identity and address proof (Aadhaar, Ration Card, or Voter ID)',
        'Parent\'s community certificate or supporting lineage record',
        'School transfer/study certificate and applicant photograph',
      ],
      officialLinks: [
        OfficialLink(
          label: 'ServicePlus / National e-District',
          url: 'https://serviceonline.gov.in',
          domain: 'serviceonline.gov.in',
          isPrimary: true,
        ),
        OfficialLink(
          label: 'UMANG Unified Services Portal',
          url: 'https://web.umang.gov.in',
          domain: 'web.umang.gov.in',
        ),
      ],
      icon: Icons.groups_outlined,
      tone: AppTone.info,
    ),
  ];

  static List<GovernmentService> filter({
    String category = 'All',
    String query = '',
  }) {
    final normalized = query.trim().toLowerCase();
    return services.where((service) {
      final matchesCategory =
          category == 'All' || service.category == category;
      final matchesQuery = normalized.isEmpty ||
          service.title.toLowerCase().contains(normalized) ||
          service.category.toLowerCase().contains(normalized) ||
          service.issuingAuthority.toLowerCase().contains(normalized) ||
          service.shortDescription.toLowerCase().contains(normalized) ||
          service.summary.toLowerCase().contains(normalized);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  static GovernmentService? findById(String id) {
    for (final service in services) {
      if (service.id == id) return service;
    }
    return null;
  }

  static int countByCategory(String category) {
    if (category == 'All') return services.length;
    return services.where((s) => s.category == category).length;
  }
}
