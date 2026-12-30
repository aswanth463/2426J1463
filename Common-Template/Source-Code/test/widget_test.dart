import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:filevia/app.dart';
import 'package:filevia/constants/constants.dart';
import 'package:filevia/models/models.dart';
import 'package:filevia/providers/providers.dart';
import 'package:filevia/services/services.dart';

void main() {
  test('AppLocalizations translates navigation, buttons, and messages in EN, TA, HI',
      () {
    const en = AppLocalizations(AppLanguage.english);
    const ta = AppLocalizations(AppLanguage.tamil);
    const hi = AppLocalizations(AppLanguage.hindi);

    expect(en.text('nav_home'), 'Home');
    expect(ta.text('nav_home'), 'முகப்பு');
    expect(hi.text('nav_home'), 'होम');

    expect(en.text('title_settings'), 'Settings');
    expect(ta.text('title_settings'), 'அமைப்புகள்');
    expect(hi.text('title_settings'), 'सेटिंग्स');

    expect(ta.text('msg_settings_reset'), isNot(en.text('msg_settings_reset')));
    expect(hi.text('msg_settings_reset'), isNot(en.text('msg_settings_reset')));
  });

  testWidgets('Changing language in Settings translates navigation and UI live',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final settingsProvider = SettingsProvider();
    addTearDown(settingsProvider.dispose);
    await settingsProvider.load();

    await tester.pumpWidget(FileviaApp(settingsProvider: settingsProvider));
    await tester.pumpAndSettle();

    // English initially
    expect(find.text('Welcome to Filevia'), findsOneWidget);
    expect(find.text('Explore'), findsWidgets);

    // Open Settings and switch to Tamil
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Tamil (தமிழ்)'));
    await tester.tap(find.text('Tamil (தமிழ்)'));
    await tester.pumpAndSettle();

    expect(find.text('அமைப்புகள்'), findsOneWidget);
    expect(find.text('Filevia-க்கு வரவேற்கிறோம்'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Switch to Hindi
    await tester.ensureVisible(find.text('Hindi (हिन्दी)'));
    await tester.tap(find.text('Hindi (हिन्दी)'));
    await tester.pumpAndSettle();
    expect(find.text('सेटिंग्स'), findsOneWidget);

    // Navigate back to Home -> navigation bar & welcome banner are in Hindi
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Filevia में आपका स्वागत है'), findsOneWidget);
    expect(find.text('होम'), findsOneWidget);
    expect(find.text('खोजें'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  test('SettingsProvider persists theme, language, font, notifications, and privacy',
      () async {
    SharedPreferences.setMockInitialValues({});

    final provider1 = SettingsProvider();
    addTearDown(provider1.dispose);
    await provider1.load();
    expect(provider1.settings.themeMode, ThemeMode.system);
    expect(provider1.settings.language, AppLanguage.english);
    expect(provider1.settings.fontSize, FontSizeOption.medium);

    await provider1.setThemeMode(ThemeMode.dark);
    await provider1.setLanguage(AppLanguage.tamil);
    await provider1.setFontSize(FontSizeOption.large);
    await provider1.setChecklistReminders(false);
    await provider1.setUpdateNotices(true);
    await provider1.setSaveActivityHistory(false);
    await provider1.setMaskSensitiveExamples(true);

    final provider2 = SettingsProvider();
    addTearDown(provider2.dispose);
    await provider2.load();
    expect(provider2.settings.themeMode, ThemeMode.dark);
    expect(provider2.settings.language, AppLanguage.tamil);
    expect(provider2.settings.fontSize, FontSizeOption.large);
    expect(provider2.settings.checklistRemindersEnabled, isFalse);
    expect(provider2.settings.updateNoticesEnabled, isTrue);
    expect(provider2.settings.saveActivityHistory, isFalse);
    expect(provider2.settings.maskSensitiveExamples, isTrue);

    await provider2.resetToDefaults();
    expect(provider2.settings.themeMode, ThemeMode.system);
    expect(provider2.settings.language, AppLanguage.english);
  });

  testWidgets('SettingsScreen updates theme, language, font scale, and privacy',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final settingsProvider = SettingsProvider();
    final themeProvider = ThemeProvider();
    final historyProvider = HistoryProvider();
    addTearDown(settingsProvider.dispose);
    addTearDown(themeProvider.dispose);
    addTearDown(historyProvider.dispose);
    await settingsProvider.load();
    await historyProvider.load();

    await tester.pumpWidget(
      FileviaApp(
        settingsProvider: settingsProvider,
        themeProvider: themeProvider,
        historyProvider: historyProvider,
      ),
    );
    await tester.pumpAndSettle();

    // Open Settings from AppBar gear icon
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Appearance & Text Size'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Notification Preferences'), findsOneWidget);
    expect(find.text('Privacy & Data'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Switch theme to Dark
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(themeProvider.themeMode, ThemeMode.dark);
    expect(settingsProvider.settings.themeMode, ThemeMode.dark);

    // Switch font size to Large (1.12x)
    await tester.tap(find.text('Large'));
    await tester.pumpAndSettle();
    expect(settingsProvider.settings.fontSize, FontSizeOption.large);
    expect(find.text('Large (112%)'), findsOneWidget);

    // Switch language to Hindi
    await tester.ensureVisible(find.text('Hindi (हिन्दी)'));
    await tester.tap(find.text('Hindi (हिन्दी)'));
    await tester.pumpAndSettle();
    expect(settingsProvider.settings.language, AppLanguage.hindi);
    expect(find.text('सक्रिय भाषा: Hindi'), findsOneWidget);

    // Return to English for the remaining settings assertions
    await tester.ensureVisible(find.text('English'));
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    // Toggle Record Activity History off -> disables HistoryProvider tracking
    await tester.ensureVisible(find.text('Record Activity History'));
    await tester.tap(find.text('Record Activity History'));
    await tester.pumpAndSettle();
    expect(settingsProvider.settings.saveActivityHistory, isFalse);
    expect(historyProvider.trackingEnabled, isFalse);
    await historyProvider.recordSearch('should-not-record');
    expect(historyProvider.entries, isEmpty);
    expect(tester.takeException(), isNull);
  });

  test('ProfileProvider validates inputs and persists profile locally',
      () async {
    SharedPreferences.setMockInitialValues({});

    // Validation rules
    expect(ProfileProvider.validateName(''), isNotNull);
    expect(ProfileProvider.validateName('A'), isNotNull);
    expect(ProfileProvider.validateName('Arjun Kumar'), isNull);
    expect(ProfileProvider.validateEmail(''), isNotNull);
    expect(ProfileProvider.validateEmail('invalid-email'), isNotNull);
    expect(ProfileProvider.validateEmail('arjun@example.com'), isNull);

    final provider1 = ProfileProvider();
    addTearDown(provider1.dispose);
    await provider1.load();
    expect(provider1.profile.isConfigured, isFalse);

    await provider1.updateProfile(
      name: 'Arjun Kumar',
      email: 'arjun@example.com',
      role: 'Professional',
      region: 'Kerala',
    );

    final provider2 = ProfileProvider();
    addTearDown(provider2.dispose);
    await provider2.load();
    expect(provider2.profile.isConfigured, isTrue);
    expect(provider2.profile.name, 'Arjun Kumar');
    expect(provider2.profile.email, 'arjun@example.com');
    expect(provider2.profile.role, 'Professional');
    expect(provider2.profile.region, 'Kerala');
    expect(provider2.profile.initials, 'AK');

    await provider2.resetProfile();
    expect(provider2.profile.isConfigured, isFalse);
  });

  testWidgets('ProfileScreen validates edit form, persists profile, and shows stats',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final profileProvider = ProfileProvider();
    final savedProvider = SavedDocumentsProvider();
    final historyProvider = HistoryProvider();
    addTearDown(profileProvider.dispose);
    addTearDown(savedProvider.dispose);
    addTearDown(historyProvider.dispose);
    await profileProvider.load();
    await savedProvider.load();
    await historyProvider.load();
    await historyProvider.recordSearch('passport');

    final navProvider = NavigationProvider(
      initialDestination: AppDestination.profile,
    );
    addTearDown(navProvider.dispose);

    await tester.pumpWidget(
      FileviaApp(
        navigationProvider: navProvider,
        profileProvider: profileProvider,
        savedProvider: savedProvider,
        historyProvider: historyProvider,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Filevia User'), findsOneWidget);
    expect(find.text('Application Usage Statistics'), findsOneWidget);
    expect(find.text('Saved Activity Summary'), findsOneWidget);
    expect(find.text('passport'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Open Edit Profile dialog and test validation on invalid email
    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Meera Nair');
    await tester.enterText(find.byType(TextFormField).at(1), 'bad-email');
    await tester.tap(find.widgetWithText(FilledButton, 'Save Profile'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid email address (e.g. name@example.com).'),
      findsOneWidget,
    );

    // Fix email and save
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'meera@example.com',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Meera Nair'), findsOneWidget);
    expect(find.text('meera@example.com'), findsOneWidget);
    expect(find.text('MN'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('PdfReportService generates valid PDF bytes for guidance and naming',
      () async {
    final aadhaar = GovernmentServiceCatalog.findById('aadhaar')!;
    final guidance = DocumentGuidanceService.fromGovernmentService(aadhaar);
    final guidanceBytes = await PdfReportService.buildGuidancePdf(guidance);
    expect(guidanceBytes, isNotEmpty);
    expect(String.fromCharCodes(guidanceBytes.take(5)), '%PDF-');

    final guideDoc = DocumentCategoryCatalog.categories
        .firstWhere((c) => c.id == 'education')
        .documents
        .first;
    final guidePdfBytes = await PdfReportService.buildGuidancePdf(
      DocumentGuidanceService.fromCategoryDocument(guideDoc),
    );
    expect(guidePdfBytes, isNotEmpty);
    expect(String.fromCharCodes(guidePdfBytes.take(5)), '%PDF-');

    const req = DocumentNamingRequest(
      documentName: 'Aadhaar',
      personName: 'Arjun Kumar',
      documentType: 'ID Proof',
      issueYear: '2026',
      purpose: 'KYC',
    );
    final primary = DocumentNamingService.generate(req);
    final alts = DocumentNamingService.generateAllStyles(req);
    final namingBytes = await PdfReportService.buildNamingReportPdf(
      request: req,
      primaryResult: primary,
      alternatives: alts,
    );
    expect(namingBytes, isNotEmpty);
    expect(String.fromCharCodes(namingBytes.take(5)), '%PDF-');

    expect(
      PdfReportService.safePdfFileName('Aadhaar: Guidance/2026'),
      'Aadhaar_Guidance2026.pdf',
    );
  });

  test('HistoryProvider persists all 4 activity types locally', () async {
    SharedPreferences.setMockInitialValues({});

    final provider1 = HistoryProvider();
    addTearDown(provider1.dispose);
    await provider1.load();
    expect(provider1.entries, isEmpty);

    await provider1.recordViewedDocument(
      title: 'Aadhaar',
      detail: 'Identity • UIDAI',
      targetId: 'aadhaar',
      targetKind: 'service',
    );
    await provider1.recordSearch('passport');
    await provider1.recordGeneratedFilename(
      fileName: '2026_Aadhaar_ID_Proof_KYC.pdf',
      styleLabel: 'Organized',
    );
    await provider1.recordCompletedChecklist(
      checklistId: 'chk-1',
      title: 'Bank & KYC Verification',
      itemCount: 3,
    );

    final provider2 = HistoryProvider();
    addTearDown(provider2.dispose);
    await provider2.load();
    expect(provider2.entries.length, 4);
    expect(provider2.filter(type: ActivityType.search).single.title, 'passport');
    expect(
      provider2.filter(type: ActivityType.generatedFilename).single.title,
      '2026_Aadhaar_ID_Proof_KYC.pdf',
    );

    // Individual delete + clear all
    await provider2.deleteById(provider2.entries.first.id);
    expect(provider2.entries.length, 3);
    await provider2.clearAll();
    expect(provider2.entries, isEmpty);
  });

  testWidgets('HistoryScreen filters, deletes individually, and clears all',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final historyProvider = HistoryProvider();
    addTearDown(historyProvider.dispose);
    await historyProvider.load();
    await historyProvider.recordSearch('uidai');
    await historyProvider.recordGeneratedFilename(
      fileName: '2026_PAN_Tax.pdf',
      styleLabel: 'Organized',
    );

    final navProvider = NavigationProvider(
      initialDestination: AppDestination.history,
    );
    addTearDown(navProvider.dispose);

    await tester.pumpWidget(
      FileviaApp(
        navigationProvider: navProvider,
        historyProvider: historyProvider,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('History'), findsWidgets);
    expect(find.text('2026_PAN_Tax.pdf'), findsOneWidget);
    expect(find.text('uidai'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Delete single entry -> Undo snackbar appears
    await tester.tap(find.byTooltip('Delete entry').first);
    await tester.pumpAndSettle();
    expect(find.text('2026_PAN_Tax.pdf'), findsNothing);
    expect(find.text('Undo'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Clear all history via confirmation dialog
    await tester.tap(find.text('Clear All'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Clear History'));
    await tester.pumpAndSettle();
    expect(find.text('No activity recorded yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('SavedDocumentsProvider persists bookmarks and folder moves locally',
      () async {
    SharedPreferences.setMockInitialValues({});

    final provider1 = SavedDocumentsProvider();
    addTearDown(provider1.dispose);
    await provider1.load();
    expect(provider1.entries.length, 3);
    expect(provider1.isSaved('aadhaar', SavedEntryType.guidance), isTrue);

    final added = await provider1.addCustomDocument(
      title: 'Passport Copy',
      subtitle: 'Front and back scan',
      folder: 'Travel',
    );
    expect(provider1.folders, contains('Travel'));

    await provider1.moveToFolder(added.id, 'Identity');
    await provider1.toggleSave(
      targetId: 'education',
      title: 'Education',
      subtitle: 'Category with 4 documents',
      type: SavedEntryType.category,
      folder: 'Education',
    );

    final provider2 = SavedDocumentsProvider();
    addTearDown(provider2.dispose);
    await provider2.load();
    expect(provider2.isSaved('education', SavedEntryType.category), isTrue);
    final moved = provider2.entries.firstWhere((e) => e.id == added.id);
    expect(moved.folder, 'Identity');

    await provider2.removeById(added.id);
    expect(provider2.entries.any((e) => e.id == added.id), isFalse);
  });

  testWidgets('SavedDocumentsScreen supports save, organize, filter, and remove',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final savedProvider = SavedDocumentsProvider();
    addTearDown(savedProvider.dispose);
    await savedProvider.load();

    final navProvider = NavigationProvider(
      initialDestination: AppDestination.saved,
    );
    addTearDown(navProvider.dispose);

    await tester.pumpWidget(
      FileviaApp(
        navigationProvider: navProvider,
        savedProvider: savedProvider,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saved Documents'), findsWidgets);
    expect(find.text('Aadhaar'), findsOneWidget);
    expect(find.text('PAN'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Save a custom document into a new folder
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Lease Agreement');
    await tester.enterText(find.byType(TextField).last, 'Housing');
    await tester.tap(find.widgetWithText(FilledButton, 'Save').last);
    await tester.pumpAndSettle();
    expect(find.text('Lease Agreement'), findsOneWidget);
    expect(savedProvider.folders, contains('Housing'));
    expect(tester.takeException(), isNull);

    // Remove the newly saved document with Undo snackbar
    await tester.tap(find.byTooltip('Remove bookmark').first);
    await tester.pumpAndSettle();
    expect(find.text('Lease Agreement'), findsNothing);
    expect(find.text('Undo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('ChecklistProvider persists checklists and progress locally', () async {
    SharedPreferences.setMockInitialValues({});

    final provider1 = ChecklistProvider();
    addTearDown(provider1.dispose);
    await provider1.loadChecklists();
    expect(provider1.totalChecklists, 2);

    final created = await provider1.createChecklist(
      title: 'Passport Renewal',
      purpose: 'Appointment prep',
      initialDocumentTitles: ['Passport', 'Aadhaar'],
    );
    expect(created.totalCount, 2);
    expect(created.completedCount, 0);

    await provider1.toggleItem(created.id, created.items.first.id);
    await provider1.addItem(created.id, title: 'PAN', note: 'Optional backup');

    // Fresh provider instance reads persisted state back from SharedPreferences
    final provider2 = ChecklistProvider();
    addTearDown(provider2.dispose);
    await provider2.loadChecklists();
    final reloaded = provider2.findById(created.id);
    expect(reloaded, isNotNull);
    expect(reloaded!.title, 'Passport Renewal');
    expect(reloaded.totalCount, 3);
    expect(reloaded.completedCount, 1);
    expect(reloaded.items.last.title, 'PAN');
  });

  testWidgets('ChecklistsScreen creates, checks off, and edits documents',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final checklistProvider = ChecklistProvider();
    addTearDown(checklistProvider.dispose);
    await checklistProvider.loadChecklists();

    await tester.pumpWidget(
      FileviaApp(checklistProvider: checklistProvider),
    );
    await tester.pumpAndSettle();

    // Open Checklists from Home Quick Actions
    await tester.ensureVisible(find.text('Checklists'));
    await tester.tap(find.text('Checklists'));
    await tester.pumpAndSettle();

    expect(find.text('Document Checklists'), findsOneWidget);
    expect(find.text('Overall Progress'), findsOneWidget);
    expect(find.text('Bank & KYC Verification'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Open starter checklist and toggle an unchecked item
    await tester.tap(find.text('Bank & KYC Verification'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 3 documents ready'), findsOneWidget);

    await tester.tap(find.text('PAN'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 3 documents ready'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Add a new document via FAB dialog
    await tester.tap(find.text('Add Document'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Passport');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
    expect(find.text('Passport'), findsOneWidget);
    expect(find.text('2 of 4 documents ready'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('DocumentComparisonScreen compares 2+ documents side-by-side',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FileviaApp());
    await tester.pumpAndSettle();

    // Open Compare Documents from Home card
    await tester.ensureVisible(find.text('Compare Documents'));
    await tester.tap(find.text('Compare Documents'));
    await tester.pumpAndSettle();

    expect(find.text('Select Documents to Compare'), findsOneWidget);
    expect(find.text('2 selected'), findsOneWidget);
    expect(find.text('Comparison Table'), findsOneWidget);
    expect(find.text('Purpose'), findsOneWidget);
    expect(find.text('Required Documents'), findsOneWidget);
    expect(find.text('Accepted Formats'), findsOneWidget);
    expect(find.text('Common Usage'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Add Passport as a 3rd comparison column
    await tester.tap(find.widgetWithText(FilterChip, 'Passport'));
    await tester.pumpAndSettle();
    expect(find.text('3 selected'), findsOneWidget);
    expect(find.text('passportindia.gov.in'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Deselect down to 1 -> prompts user to pick at least 2
    await tester.tap(find.widgetWithText(FilterChip, 'Aadhaar'));
    await tester.tap(find.widgetWithText(FilterChip, 'PAN'));
    await tester.pumpAndSettle();
    expect(find.text('1 selected'), findsOneWidget);
    expect(find.text('Select at least 2 documents'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('DocumentGuidanceService distinguishes verified services from guides', () {
    for (final service in GovernmentServiceCatalog.services) {
      final g = DocumentGuidanceService.fromGovernmentService(service);
      expect(g.isOfficialSourceVerified, isTrue);
      expect(g.purpose, isNotEmpty);
      expect(g.requiredInformation, isNotEmpty);
      expect(g.preparationSteps, isNotEmpty);
      expect(g.namingExamples.length, 3);
      expect(g.acceptedFormats, isNotEmpty);
      expect(g.officialLinks, isNotEmpty);
    }

    final guideDoc = DocumentCategoryCatalog.categories
        .firstWhere((c) => c.id == 'education')
        .documents
        .first;
    final guide = DocumentGuidanceService.fromCategoryDocument(guideDoc);
    expect(guide.isOfficialSourceVerified, isFalse);
    expect(guide.officialLinks, isEmpty);
    expect(guide.namingExamples.length, 3);
    expect(guide.preparationSteps, isNotEmpty);
  });

  testWidgets('Guidance screen separates verified info from examples and opens Naming Helper',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final navProvider = NavigationProvider(
      initialDestination: AppDestination.explore,
    );
    addTearDown(navProvider.dispose);

    await tester.pumpWidget(FileviaApp(navigationProvider: navProvider));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Aadhaar').first);
    await tester.pumpAndSettle();

    expect(find.text('Verified Official Source'), findsOneWidget);
    expect(find.text('Example Only'), findsWidgets);
    expect(find.text('Document Purpose'), findsOneWidget);
    expect(find.text('Required Information'), findsOneWidget);
    expect(find.text('Preparation Steps'), findsOneWidget);
    expect(find.text('Naming Examples'), findsOneWidget);
    expect(find.text('Accepted Formats'), findsOneWidget);
    expect(find.text('Official Application Links'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Tap Try in Naming Helper -> opens prefilled helper screen
    await tester.ensureVisible(find.text('Try in Naming Helper'));
    await tester.tap(find.text('Try in Naming Helper'));
    await tester.pumpAndSettle();
    expect(find.text('Document Naming Helper'), findsOneWidget);
    expect(find.text('2026_Aadhaar_ID_Proof_KYC.pdf'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  test('DocumentNamingService generates clean filenames across all 4 styles', () {
    const req = DocumentNamingRequest(
      documentName: 'Aadhaar: Card?.pdf',
      personName: 'Arjun  Kumar',
      documentType: 'ID Proof',
      issueYear: '2026',
      purpose: 'KYC / Bank',
      style: NamingStyle.organized,
      fileExtension: FileExtensionOption.pdf,
    );

    final organized = DocumentNamingService.generate(req);
    expect(organized.fileName, '2026_Aadhaar_Card_Arjun_Kumar_ID_Proof_KYC_Bank.pdf');
    expect(organized.folderPath, 'Filevia/Identity/2026/');
    expect(organized.isLengthSafe, isTrue);

    final snake = DocumentNamingService.generate(
      req.copyWith(style: NamingStyle.snakeCase),
    );
    expect(snake.fileName, 'aadhaar_card_arjun_kumar_id_proof_2026_kyc_bank.pdf');

    final kebab = DocumentNamingService.generate(
      req.copyWith(style: NamingStyle.kebabCase, fileExtension: FileExtensionOption.jpg),
    );
    expect(kebab.fileName, 'aadhaar-card-arjun-kumar-id-proof-2026-kyc-bank.jpg');

    final compact = DocumentNamingService.generate(
      req.copyWith(style: NamingStyle.compact),
    );
    expect(compact.fileName, 'AadhaarCard_ArjunKumar_IDProof_2026_KYCBank.pdf');

    // Year validation
    expect(DocumentNamingService.validateYear('2026'), isNull);
    expect(DocumentNamingService.validateYear('26'), isNotNull);
    expect(DocumentNamingService.validateYear('1850'), isNotNull);
  });

  testWidgets('DocumentNamingHelperScreen updates live preview and copies cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FileviaApp());
    await tester.pumpAndSettle();

    // Open from Home featured card
    await tester.ensureVisible(find.text('Document Naming Helper'));
    await tester.tap(find.text('Document Naming Helper'));
    await tester.pumpAndSettle();

    expect(find.text('Generated Filename Preview'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Fill example using toolbar button
    await tester.tap(find.byTooltip('Fill example'));
    await tester.pumpAndSettle();
    expect(
      find.text('2026_Aadhaar_Arjun_Kumar_ID_Proof_KYC.pdf'),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);

    // Switch naming format to kebab-case
    await tester.ensureVisible(find.text('kebab-case'));
    await tester.tap(find.text('kebab-case'));
    await tester.pumpAndSettle();
    expect(
      find.text('aadhaar-arjun-kumar-id-proof-2026-kyc.pdf'),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);

    String? copiedText;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copiedText = (call.arguments as Map<dynamic, dynamic>)['text'] as String?;
      }
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    // Copy filename button copies payload and triggers snackbar confirmation
    await tester.ensureVisible(find.text('Copy Filename'));
    await tester.tap(find.text('Copy Filename'));
    await tester.pumpAndSettle();
    expect(copiedText, 'aadhaar-arjun-kumar-id-proof-2026-kyc.pdf');
    expect(find.byType(SnackBar), findsOneWidget);
  });

  test('DocumentSearchService searches by name, category, and keywords', () {
    // By name
    expect(
      DocumentSearchService.search(query: 'Aadhaar').first.title,
      'Aadhaar',
    );
    // By keyword
    final uidai = DocumentSearchService.search(query: 'uidai');
    expect(uidai.first.title, 'Aadhaar');
    final marksheet = DocumentSearchService.search(query: 'marksheet');
    expect(marksheet.length, greaterThanOrEqualTo(2));
    // By category filter
    final financial = DocumentSearchService.search(category: 'Financial');
    expect(financial.every((r) => r.category == 'Financial'), isTrue);
    // No results
    expect(DocumentSearchService.search(query: 'zzzznotadoc'), isEmpty);
    // Suggestions
    expect(DocumentSearchService.suggestionsFor('pass'), contains('Passport'));
    expect(
      DocumentSearchService.suggestionsFor(''),
      isNotEmpty,
    );
  });

  testWidgets('SearchScreen supports suggestions, recent searches, clear, and no-results',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final searchProvider = SearchProvider();
    addTearDown(searchProvider.dispose);

    await tester.pumpWidget(FileviaApp(searchProvider: searchProvider));
    await tester.pumpAndSettle();

    // Open SearchScreen from AppBar search icon
    await tester.tap(find.byTooltip('Search documents'));
    await tester.pumpAndSettle();

    expect(find.text('Search Documents'), findsOneWidget);
    expect(find.text('Search Suggestions'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Search by keyword 'uidai' -> finds Aadhaar
    await tester.enterText(find.byType(TextField), 'uidai');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Search Results'), findsOneWidget);
    expect(find.text('Aadhaar'), findsWidgets);
    expect(searchProvider.recentSearches, contains('uidai'));

    // Search with no matches -> shows no-results screen
    await tester.enterText(find.byType(TextField), 'xyznonexistent');
    await tester.pumpAndSettle();
    expect(find.text('No results found'), findsOneWidget);
    expect(find.text('Clear Search & Filters'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Clear button resets back to default view showing recent searches
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Recent Searches'), findsOneWidget);
    expect(find.text('uidai'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('DocumentCategoryCatalog organizes all 5 categories with valid links', () {
    final titles =
        DocumentCategoryCatalog.categories.map((c) => c.title).toList();
    expect(titles, [
      'Identity',
      'Education',
      'Financial',
      'Address Proof',
      'Government Certificates',
    ]);
    expect(DocumentCategoryCatalog.totalDocuments, 20);

    for (final category in DocumentCategoryCatalog.categories) {
      expect(category.description, isNotEmpty);
      expect(category.documents, isNotEmpty);
      for (final doc in category.documents) {
        if (doc.linkedServiceId != null) {
          expect(
            GovernmentServiceCatalog.findById(doc.linkedServiceId!),
            isNotNull,
          );
        }
      }
    }
  });

  testWidgets('DocumentCategoriesScreen renders 5 categories and navigates to detail views',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final navProvider = NavigationProvider();
    addTearDown(navProvider.dispose);

    await tester.pumpWidget(FileviaApp(navigationProvider: navProvider));
    await tester.pumpAndSettle();

    // Open Document Categories from Home -> See all
    await tester.ensureVisible(find.text('See all'));
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();

    expect(find.text('Document Categories'), findsOneWidget);
    expect(find.text('Identity'), findsWidgets);
    expect(find.text('Education'), findsWidgets);
    expect(find.text('Financial'), findsWidgets);
    expect(find.text('Address Proof'), findsWidgets);
    expect(find.text('Government Certificates'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Tap linked document (Aadhaar) -> opens verified GovernmentServiceDetailScreen
    await tester.ensureVisible(find.text('Aadhaar'));
    await tester.tap(find.text('Aadhaar'));
    await tester.pumpAndSettle();
    expect(find.text('https://uidai.gov.in'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Go back and tap non-linked document (10th / SSLC Marksheet) -> opens CategoryDocumentDetailScreen
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('10th / SSLC Marksheet'));
    await tester.tap(find.text('10th / SSLC Marksheet'));
    await tester.pumpAndSettle();
    expect(find.text('General Guidance'), findsWidgets);
    expect(find.text('Preparation Steps'), findsOneWidget);
    expect(find.text('Naming Examples'), findsOneWidget);
    expect(find.text('Accepted Formats'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('GovernmentServiceCatalog contains all 8 required services with HTTPS links', () {
    final titles = GovernmentServiceCatalog.services.map((s) => s.title).toSet();
    expect(titles, {
      'Aadhaar',
      'PAN',
      'Passport',
      'Voter ID',
      'Driving Licence',
      'Ration Card',
      'Income Certificate',
      'Community Certificate',
    });

    for (final service in GovernmentServiceCatalog.services) {
      expect(service.officialLinks, isNotEmpty);
      expect(service.requiredDocuments, isNotEmpty);
      expect(service.keyUses, isNotEmpty);
      for (final link in service.officialLinks) {
        expect(link.url, startsWith('https://'));
        expect(link.domain, isNotEmpty);
      }
    }

    expect(
      GovernmentServiceCatalog.filter(category: 'Certificates')
          .map((s) => s.title)
          .toList(),
      ['Income Certificate', 'Community Certificate'],
    );
    expect(
      GovernmentServiceCatalog.filter(query: 'ration card').single.title,
      'Ration Card',
    );
  });

  testWidgets('Home dashboard renders all sections cleanly on mobile',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final navProvider = NavigationProvider();
    addTearDown(navProvider.dispose);

    await tester.pumpWidget(FileviaApp(navigationProvider: navProvider));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Filevia'), findsOneWidget);
    expect(find.byType(TextField), findsWidgets);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Government Service Categories'), findsOneWidget);
    expect(find.text('Popular Documents'), findsOneWidget);
    expect(find.text('Recently Viewed'), findsOneWidget);
    expect(find.text('Aadhaar'), findsWidgets);
    expect(find.text('Residency Certificate.pdf'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home dashboard renders responsively on desktop without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FileviaApp());
    await tester.pumpAndSettle();

    expect(find.text('Citizen Document Portal'), findsOneWidget);
    expect(find.text('Government Service Categories'), findsOneWidget);
    expect(find.text('Popular Documents'), findsOneWidget);
    expect(find.text('Recently Viewed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home search submits to SearchScreen and category tiles filter Explore',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1024, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final navProvider = NavigationProvider();
    final searchProvider = SearchProvider();
    addTearDown(navProvider.dispose);
    addTearDown(searchProvider.dispose);

    await tester.pumpWidget(
      FileviaApp(
        navigationProvider: navProvider,
        searchProvider: searchProvider,
      ),
    );
    await tester.pumpAndSettle();

    // Tap Tax & PAN category tile on Home -> jumps to Explore filtered to Tax
    await tester.ensureVisible(find.text('Tax & PAN').first);
    await tester.tap(find.text('Tax & PAN').first);
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.explore);
    expect(find.text('PAN'), findsOneWidget);

    // Go back Home and submit a search query for driving -> opens SearchScreen
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('Home')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'driving');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Search Documents'), findsOneWidget);
    expect(find.text('Driving Licence'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Opening a government service shows verified official links',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final navProvider = NavigationProvider(
      initialDestination: AppDestination.explore,
    );
    addTearDown(navProvider.dispose);

    await tester.pumpWidget(FileviaApp(navigationProvider: navProvider));
    await tester.pumpAndSettle();

    expect(find.text('Government Services'), findsOneWidget);
    await tester.tap(find.text('Aadhaar').first);
    await tester.pumpAndSettle();

    expect(
      find.text('Unique Identification Authority of India (UIDAI)'),
      findsOneWidget,
    );
    expect(find.text('https://uidai.gov.in'), findsOneWidget);
    expect(find.text('https://myaadhaar.uidai.gov.in'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Bottom navigation switches across all 5 destinations on mobile',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final navProvider = NavigationProvider();
    addTearDown(navProvider.dispose);

    await tester.pumpWidget(FileviaApp(navigationProvider: navProvider));
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);

    // Home
    expect(navProvider.currentDestination, AppDestination.home);
    expect(find.text('Welcome to Filevia'), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(tester.takeException(), isNull);

    // Explore (Government Services)
    await tester.tap(find.descendant(of: navBar, matching: find.text('Explore')));
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.explore);
    expect(find.text('Government Services'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Saved Documents
    await tester.tap(find.descendant(of: navBar, matching: find.text('Saved')));
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.saved);
    expect(find.text('Saved Documents'), findsWidgets);
    expect(find.text('Aadhaar'), findsWidgets);
    expect(tester.takeException(), isNull);

    // History
    await tester.tap(find.descendant(of: navBar, matching: find.text('History')));
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.history);
    expect(find.text('History'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Profile
    await tester.tap(find.descendant(of: navBar, matching: find.text('Profile')));
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.profile);
    expect(find.text('Application Usage Statistics'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home and Profile quick actions navigate to target tabs',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1024, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final navProvider = NavigationProvider();
    addTearDown(navProvider.dispose);

    await tester.pumpWidget(FileviaApp(navigationProvider: navProvider));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved Vault'));
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.saved);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(ListTile, 'History'));
    await tester.tap(find.widgetWithText(ListTile, 'History'));
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.history);
  });

  testWidgets('Theme toggle switches between light and dark navy themes',
      (WidgetTester tester) async {
    final themeProvider = ThemeProvider(initialMode: ThemeMode.light);
    addTearDown(themeProvider.dispose);

    await tester.pumpWidget(FileviaApp(themeProvider: themeProvider));

    expect(themeProvider.themeMode, ThemeMode.light);
    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();

    expect(themeProvider.themeMode, ThemeMode.dark);
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
  });

  test('NavigationProvider ignores out-of-range indices and stores filters', () {
    final navProvider = NavigationProvider();
    addTearDown(navProvider.dispose);

    navProvider.selectIndex(-1);
    expect(navProvider.currentIndex, 0);
    navProvider.selectIndex(99);
    expect(navProvider.currentIndex, 0);
    navProvider.selectDestination(AppDestination.saved);
    expect(navProvider.currentDestination, AppDestination.saved);

    navProvider.openExplore(query: '  tax  ', category: 'Tax');
    expect(navProvider.currentDestination, AppDestination.explore);
    expect(navProvider.pendingExploreQuery, 'tax');
    expect(navProvider.pendingExploreCategory, 'Tax');
  });

  test('AppBreakpoints resolves columns across viewport classes', () {
    expect(AppBreakpoints.gridColumns(390), 1);
    expect(AppBreakpoints.gridColumns(768), 2);
    expect(AppBreakpoints.gridColumns(1280), 3);
  });
}
