import '../models/models.dart';
import 'document_category_catalog.dart';
import 'government_service_catalog.dart';

/// Offline search engine unifying all 20 categorized documents and the 8
/// verified government service portals with keyword matching and ranking.
class DocumentSearchService {
  const DocumentSearchService._();

  static const List<String> categories = [
    'All',
    'Identity',
    'Education',
    'Financial',
    'Address Proof',
    'Government Certificates',
  ];

  static const List<String> defaultSuggestions = [
    'Aadhaar',
    'PAN',
    'Passport',
    'Driving Licence',
    'Marksheet',
    'Utility Bill',
    'Income Certificate',
    'Ration Card',
  ];

  static const Map<String, List<String>> _keywordMap = {
    'id-aadhaar': [
      'uidai',
      'myaadhaar',
      'e-aadhaar',
      'biometric',
      'pvc',
      'identity',
      'address',
      'kyc',
    ],
    'id-passport': [
      'mea',
      'passport seva',
      'visa',
      'travel',
      'pcc',
      'citizenship',
      'renewal',
    ],
    'id-voter': [
      'epic',
      'e-epic',
      'eci',
      'election',
      'nvsp',
      'voting',
      'polling',
    ],
    'id-dl': [
      'parivahan',
      'sarathi',
      'dl',
      'rto',
      'learner',
      'vehicle',
      'motor',
      'licence',
      'license',
    ],
    'edu-sslc': [
      '10th',
      'sslc',
      'secondary',
      'board',
      'school',
      'dob',
      'marksheet',
    ],
    'edu-hsc': [
      '12th',
      'hsc',
      'higher secondary',
      'intermediate',
      'board',
      'exam',
      'marksheet',
    ],
    'edu-degree': [
      'university',
      'college',
      'graduation',
      'convocation',
      'transcript',
      'diploma',
    ],
    'edu-tc': [
      'transfer',
      'migration',
      'tc',
      'school leaving',
      'clearance',
    ],
    'fin-pan': [
      'income tax',
      'itr',
      'e-pan',
      'nsdl',
      'protean',
      'utiitsl',
      'tax',
      'linking',
    ],
    'fin-bank': [
      'bank',
      'passbook',
      'ifsc',
      'statement',
      'loan',
      'finance',
      'account',
    ],
    'fin-salary': [
      'salary',
      'payslip',
      'form 16',
      'payroll',
      'employer',
      'income',
    ],
    'fin-insurance': [
      'insurance',
      'policy',
      'health',
      'life',
      'vehicle',
      'nominee',
      'claim',
    ],
    'addr-ration': [
      'nfsa',
      'onorc',
      'food',
      'pds',
      'family',
      'subsidy',
      'ration',
    ],
    'addr-utility': [
      'electricity',
      'power',
      'water',
      'gas',
      'bill',
      'residence',
      'kyc',
    ],
    'addr-lease': [
      'rent',
      'rental',
      'lease',
      'tenancy',
      'landlord',
      'agreement',
      'stamp',
    ],
    'addr-proptax': [
      'property',
      'house tax',
      'municipal',
      'receipt',
      'assessment',
      'land',
    ],
    'cert-income': [
      'edistrict',
      'e-district',
      'serviceplus',
      'revenue',
      'scholarship',
      'annual income',
      'umang',
    ],
    'cert-community': [
      'caste',
      'community',
      'obc',
      'sc',
      'st',
      'edistrict',
      'e-district',
      'serviceplus',
      'reservation',
      'umang',
    ],
    'cert-birth': [
      'birth',
      'dob',
      'date of birth',
      'municipal',
      'panchayat',
      'registrar',
    ],
    'cert-domicile': [
      'domicile',
      'residency',
      'nativity',
      'state',
      'quota',
      'edistrict',
    ],
  };

  static List<SearchResultItem>? _cachedItems;

  static List<SearchResultItem> get allItems {
    return _cachedItems ??= [
      for (final category in DocumentCategoryCatalog.categories)
        for (final doc in category.documents)
          SearchResultItem(
            id: doc.id,
            title: doc.title,
            category: category.title,
            subtitle: doc.subtitle,
            keywords: [
              ...?_keywordMap[doc.id],
              doc.issuingAuthority.toLowerCase(),
            ],
            icon: doc.icon,
            tone: doc.tone,
            service: doc.linkedServiceId != null
                ? GovernmentServiceCatalog.findById(doc.linkedServiceId!)
                : null,
            categoryDocument: doc,
          ),
    ];
  }

  /// Searches documents by name, category, subtitle, and keywords.
  static List<SearchResultItem> search({
    String query = '',
    String category = 'All',
  }) {
    final normalized = query.trim().toLowerCase();
    final ranked = <(int, SearchResultItem)>[];

    for (final item in allItems) {
      if (category != 'All' && item.category != category) continue;
      final rank = item.matchRank(normalized);
      if (rank != null) {
        ranked.add((rank, item));
      }
    }

    ranked.sort((a, b) {
      final byRank = a.$1.compareTo(b.$1);
      if (byRank != 0) return byRank;
      return a.$2.title.compareTo(b.$2.title);
    });

    return [for (final entry in ranked) entry.$2];
  }

  /// Returns contextual autocomplete suggestions for the current input.
  static List<String> suggestionsFor(String query, {int limit = 6}) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return defaultSuggestions.take(limit).toList();
    }

    final seen = <String>{};
    final matches = <String>[];

    void addCandidate(String value) {
      final key = value.toLowerCase();
      if (seen.add(key)) {
        matches.add(value);
      }
    }

    for (final item in allItems) {
      if (item.title.toLowerCase().contains(normalized)) {
        addCandidate(item.title);
      }
    }
    for (final cat in categories.skip(1)) {
      if (cat.toLowerCase().contains(normalized)) {
        addCandidate(cat);
      }
    }
    for (final item in allItems) {
      for (final kw in item.keywords) {
        if (kw.contains(normalized) && kw.length <= 24) {
          addCandidate(kw);
        }
      }
    }

    return matches.take(limit).toList();
  }
}
