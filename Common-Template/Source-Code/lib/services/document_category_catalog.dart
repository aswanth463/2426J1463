import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../widgets/icon_tile.dart';

/// Structured catalog organizing Filevia documents into five core categories:
/// Identity, Education, Financial, Address Proof, and Government Certificates.
class DocumentCategoryCatalog {
  const DocumentCategoryCatalog._();

  static const List<DocumentCategoryItem> categories = [
    DocumentCategoryItem(
      id: 'identity',
      title: 'Identity',
      description:
          'Primary photo identity records used for verification, travel, and civic services.',
      icon: Icons.badge_outlined,
      tone: AppTone.primary,
      documents: [
        CategoryDocumentItem(
          id: 'id-aadhaar',
          title: 'Aadhaar',
          categoryTitle: 'Identity',
          subtitle: '12-digit biometric identity card',
          issuingAuthority: 'UIDAI',
          summary:
              'Official resident identity document with verified UIDAI self-service portal links.',
          formatHint: 'PDF (e-Aadhaar) or encrypted copy',
          checklistTips: [
            'Keep registered mobile number updated for OTP services.',
            'Use masked Aadhaar when sharing for routine verification.',
          ],
          icon: Icons.fingerprint_rounded,
          tone: AppTone.primary,
          linkedServiceId: 'aadhaar',
        ),
        CategoryDocumentItem(
          id: 'id-passport',
          title: 'Passport',
          categoryTitle: 'Identity',
          subtitle: 'International travel & citizenship ID',
          issuingAuthority: 'Ministry of External Affairs',
          summary:
              'Official travel document issued through Passport Seva for citizens.',
          formatHint: 'PDF or high-res scan of front & address pages',
          checklistTips: [
            'Track renewal date at least 6 months before international travel.',
            'Store scanned copies of visa stamps if needed.',
          ],
          icon: Icons.menu_book_outlined,
          tone: AppTone.info,
          linkedServiceId: 'passport',
        ),
        CategoryDocumentItem(
          id: 'id-voter',
          title: 'Voter ID',
          categoryTitle: 'Identity',
          subtitle: 'Electors Photo Identity Card (EPIC)',
          issuingAuthority: 'Election Commission of India',
          summary:
              'Official photo identity card for registered Indian voters.',
          formatHint: 'PDF (e-EPIC) or clear photo',
          checklistTips: [
            'Verify constituency details before major elections.',
            'Keep address synchronized after relocation.',
          ],
          icon: Icons.how_to_vote_outlined,
          tone: AppTone.secondary,
          linkedServiceId: 'voter-id',
        ),
        CategoryDocumentItem(
          id: 'id-dl',
          title: 'Driving Licence',
          categoryTitle: 'Identity',
          subtitle: 'Authorized vehicle operation permit',
          issuingAuthority: 'MoRTH / Parivahan Sewa',
          summary:
              'National photo identity and driving authorization card issued by state RTOs.',
          formatHint: 'PDF or front/back card scan',
          checklistTips: [
            'Check vehicle class endorsements and renewal date.',
            'Carry a digital copy alongside original when required.',
          ],
          icon: Icons.directions_car_outlined,
          tone: AppTone.warning,
          linkedServiceId: 'driving-licence',
        ),
      ],
    ),
    DocumentCategoryItem(
      id: 'education',
      title: 'Education',
      description:
          'Academic marksheets, degrees, transcripts, and transfer documents for admissions and jobs.',
      icon: Icons.school_outlined,
      tone: AppTone.info,
      documents: [
        CategoryDocumentItem(
          id: 'edu-sslc',
          title: '10th / SSLC Marksheet',
          categoryTitle: 'Education',
          subtitle: 'Secondary school board certificate',
          issuingAuthority: 'State / Central Education Board',
          summary:
              'Secondary school marksheet commonly required as official proof of date of birth and foundational education.',
          formatHint: 'PDF or 300 DPI color scan',
          checklistTips: [
            'Ensure roll number, board seal, and date of birth are clearly legible.',
            'Keep both provisional and final board certificates labeled by year.',
          ],
          icon: Icons.assignment_turned_in_outlined,
          tone: AppTone.info,
        ),
        CategoryDocumentItem(
          id: 'edu-hsc',
          title: '12th / Higher Secondary Marksheet',
          categoryTitle: 'Education',
          subtitle: 'Senior secondary exam certificate',
          issuingAuthority: 'State / Central Education Board',
          summary:
              'Higher secondary board record frequently requested for college admissions and competitive exams.',
          formatHint: 'PDF or 300 DPI color scan',
          checklistTips: [
            'Verify subject-wise marks and candidate name match your ID proof.',
            'Save passing certificate alongside the marksheet.',
          ],
          icon: Icons.description_outlined,
          tone: AppTone.primary,
        ),
        CategoryDocumentItem(
          id: 'edu-degree',
          title: 'Degree Certificate & Transcript',
          categoryTitle: 'Education',
          subtitle: 'University graduation credentials',
          issuingAuthority: 'Recognized University / Institute',
          summary:
              'Official convocation degree certificate and semester transcripts supporting employment and higher studies.',
          formatHint: 'Multi-page PDF with clear seals',
          checklistTips: [
            'Bundle consolidated marksheets in chronological order.',
            'Name the file with degree, institution, and graduation year.',
          ],
          icon: Icons.workspace_premium_outlined,
          tone: AppTone.success,
        ),
        CategoryDocumentItem(
          id: 'edu-tc',
          title: 'Transfer / Migration Certificate',
          categoryTitle: 'Education',
          subtitle: 'Institution exit & eligibility proof',
          issuingAuthority: 'School / University Administration',
          summary:
              'Required when moving between schools, boards, or universities to confirm formal clearance.',
          formatHint: 'PDF scan including signature & stamp',
          checklistTips: [
            'Retain a digital backup before submitting an original copy.',
            'Check registration number and date of issue.',
          ],
          icon: Icons.swap_horiz_rounded,
          tone: AppTone.secondary,
        ),
      ],
    ),
    DocumentCategoryItem(
      id: 'financial',
      title: 'Financial',
      description:
          'Tax identifiers, banking statements, income records, and policy documents.',
      icon: Icons.account_balance_wallet_outlined,
      tone: AppTone.success,
      documents: [
        CategoryDocumentItem(
          id: 'fin-pan',
          title: 'PAN',
          categoryTitle: 'Financial',
          subtitle: 'Permanent Account Number for taxes',
          issuingAuthority: 'Income Tax Department',
          summary:
              '10-character tax identifier required for filings, banking, and high-value transactions.',
          formatHint: 'PDF (e-PAN) or clear card scan',
          checklistTips: [
            'Keep Aadhaar-PAN linking status up to date.',
            'Store password-protected copies carefully offline.',
          ],
          icon: Icons.credit_card_outlined,
          tone: AppTone.success,
          linkedServiceId: 'pan',
        ),
        CategoryDocumentItem(
          id: 'fin-bank',
          title: 'Bank Account Statement',
          categoryTitle: 'Financial',
          subtitle: 'Periodic account transaction record',
          issuingAuthority: 'Your Bank / Financial Institution',
          summary:
              'Official statement issued by your bank for loans, visas, scholarships, and address or income verification.',
          formatHint: 'Official bank-generated PDF',
          checklistTips: [
            'Verify account holder name, IFSC, and statement date range.',
            'Avoid sharing unredacted account numbers when not required.',
          ],
          icon: Icons.account_balance_outlined,
          tone: AppTone.primary,
        ),
        CategoryDocumentItem(
          id: 'fin-salary',
          title: 'Salary Slip / Income Proof',
          categoryTitle: 'Financial',
          subtitle: 'Monthly earnings & Form 16 summary',
          issuingAuthority: 'Employer / Payroll Department',
          summary:
              'Recent payslips and annual tax summaries used for loans, rentals, and income certification.',
          formatHint: 'PDF grouped by financial year',
          checklistTips: [
            'Retain the latest 3 to 6 months for quick verification requests.',
            'Pair with Form 16 for annual tax filing convenience.',
          ],
          icon: Icons.payments_outlined,
          tone: AppTone.info,
        ),
        CategoryDocumentItem(
          id: 'fin-insurance',
          title: 'Insurance Policy Document',
          categoryTitle: 'Financial',
          subtitle: 'Health, life, or vehicle coverage',
          issuingAuthority: 'Licensed Insurance Provider',
          summary:
              'Policy schedule detailing coverage limits, renewal dates, nominees, and claim contacts.',
          formatHint: 'PDF with policy number clearly visible',
          checklistTips: [
            'Note renewal due dates and emergency claim helpline numbers.',
            'Ensure nominee details match official identity records.',
          ],
          icon: Icons.shield_outlined,
          tone: AppTone.warning,
        ),
      ],
    ),
    DocumentCategoryItem(
      id: 'address-proof',
      title: 'Address Proof',
      description:
          'Verified residence documents for banking, KYC, utilities, and government applications.',
      icon: Icons.home_work_outlined,
      tone: AppTone.secondary,
      documents: [
        CategoryDocumentItem(
          id: 'addr-ration',
          title: 'Ration Card',
          categoryTitle: 'Address Proof',
          subtitle: 'NFSA household & residence record',
          issuingAuthority: 'NFSA / State Food Depts.',
          summary:
              'Accepted household and address record linked with food security entitlements.',
          formatHint: 'PDF or scanned family page',
          checklistTips: [
            'Keep family member details and KYC updated.',
            'Check ONORC portability status if relocating across states.',
          ],
          icon: Icons.shopping_basket_outlined,
          tone: AppTone.error,
          linkedServiceId: 'ration-card',
        ),
        CategoryDocumentItem(
          id: 'addr-utility',
          title: 'Utility Bill',
          categoryTitle: 'Address Proof',
          subtitle: 'Electricity, water, or piped gas bill',
          issuingAuthority: 'Municipal / Utility Provider',
          summary:
              'Recent utility bill issued within the last 3 months confirming current residential address.',
          formatHint: 'Original PDF bill (latest 3 months)',
          checklistTips: [
            'Confirm billing name and full street address are visible.',
            'Save paid receipt alongside the generated bill.',
          ],
          icon: Icons.bolt_outlined,
          tone: AppTone.warning,
        ),
        CategoryDocumentItem(
          id: 'addr-lease',
          title: 'Rental / Lease Agreement',
          categoryTitle: 'Address Proof',
          subtitle: 'Executed tenancy agreement copy',
          issuingAuthority: 'Landlord & Tenant (Registered / Notarized)',
          summary:
              'Signed residential lease confirming occupancy period and street address for KYC and local services.',
          formatHint: 'Multi-page PDF scan with signatures',
          checklistTips: [
            'Verify validity dates and landlord/tenant signatures are legible.',
            'Include stamp paper page in the same PDF bundle.',
          ],
          icon: Icons.key_outlined,
          tone: AppTone.secondary,
        ),
        CategoryDocumentItem(
          id: 'addr-proptax',
          title: 'Property Tax Receipt',
          categoryTitle: 'Address Proof',
          subtitle: 'Municipal ownership & tax payment proof',
          issuingAuthority: 'Local Municipal Corporation',
          summary:
              'Official receipt confirming property tax settlement and registered residential address.',
          formatHint: 'PDF receipt showing assessment number',
          checklistTips: [
            'Store receipts annually under property assessment folders.',
            'Verify owner name matches the deed or title record.',
          ],
          icon: Icons.domain_outlined,
          tone: AppTone.primary,
        ),
      ],
    ),
    DocumentCategoryItem(
      id: 'government-certificates',
      title: 'Government Certificates',
      description:
          'Official revenue and civil registry certificates issued by state and local authorities.',
      icon: Icons.workspace_premium_outlined,
      tone: AppTone.warning,
      documents: [
        CategoryDocumentItem(
          id: 'cert-income',
          title: 'Income Certificate',
          categoryTitle: 'Government Certificates',
          subtitle: 'Annual household income certification',
          issuingAuthority: 'State Revenue / e-District',
          summary:
              'Official certificate verifying annual family income for scholarships and welfare schemes.',
          formatHint: 'Digitally signed PDF from e-District',
          checklistTips: [
            'Check financial year validity before submitting applications.',
            'Keep certificate number handy for online verification.',
          ],
          icon: Icons.receipt_long_outlined,
          tone: AppTone.success,
          linkedServiceId: 'income-certificate',
        ),
        CategoryDocumentItem(
          id: 'cert-community',
          title: 'Community Certificate',
          categoryTitle: 'Government Certificates',
          subtitle: 'Official caste / community proof',
          issuingAuthority: 'State Revenue / e-District',
          summary:
              'Issued by state authorities to verify community classification for education and public services.',
          formatHint: 'Digitally signed PDF from e-District',
          checklistTips: [
            'Confirm applicant name matches school and identity records.',
            'Check renewal rules where non-creamy layer applies.',
          ],
          icon: Icons.groups_outlined,
          tone: AppTone.info,
          linkedServiceId: 'community-certificate',
        ),
        CategoryDocumentItem(
          id: 'cert-birth',
          title: 'Birth Certificate',
          categoryTitle: 'Government Certificates',
          subtitle: 'Civil registry proof of birth',
          issuingAuthority: 'Municipal / Panchayat Registrar',
          summary:
              'Permanent civil record certifying date, place of birth, and parentage for passports and admissions.',
          formatHint: 'Digitally signed PDF or clear scan',
          checklistTips: [
            'Verify spelling of child and parent names immediately upon issue.',
            'Keep registration number recorded for reissue requests.',
          ],
          icon: Icons.child_care_outlined,
          tone: AppTone.primary,
        ),
        CategoryDocumentItem(
          id: 'cert-domicile',
          title: 'Residency / Domicile Certificate',
          categoryTitle: 'Government Certificates',
          subtitle: 'State residence verification',
          issuingAuthority: 'State Revenue / e-District',
          summary:
              'Confirms long-term residence in a state for local quotas, scholarships, and state employment.',
          formatHint: 'Digitally signed PDF from state portal',
          checklistTips: [
            'Review state-specific duration-of-stay criteria before renewal.',
            'Store alongside supporting address proof records.',
          ],
          icon: Icons.location_city_outlined,
          tone: AppTone.secondary,
        ),
      ],
    ),
  ];

  static int get totalDocuments =>
      categories.fold(0, (sum, cat) => sum + cat.documents.length);

  static List<DocumentCategoryItem> filter({
    String categoryId = 'all',
    String query = '',
  }) {
    final normalized = query.trim().toLowerCase();
    final selectedCategories = categoryId == 'all'
        ? categories
        : categories.where((c) => c.id == categoryId).toList();

    if (normalized.isEmpty) return selectedCategories;

    final result = <DocumentCategoryItem>[];
    for (final category in selectedCategories) {
      final matchesCategory =
          category.title.toLowerCase().contains(normalized) ||
              category.description.toLowerCase().contains(normalized);
      final docs = matchesCategory
          ? category.documents
          : category.documents.where((doc) {
              return doc.title.toLowerCase().contains(normalized) ||
                  doc.subtitle.toLowerCase().contains(normalized) ||
                  doc.issuingAuthority.toLowerCase().contains(normalized);
            }).toList();

      if (docs.isNotEmpty) {
        result.add(
          DocumentCategoryItem(
            id: category.id,
            title: category.title,
            description: category.description,
            icon: category.icon,
            tone: category.tone,
            documents: docs,
          ),
        );
      }
    }
    return result;
  }
}
