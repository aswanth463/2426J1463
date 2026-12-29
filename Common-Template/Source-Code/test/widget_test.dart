import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:filevia/app.dart';
import 'package:filevia/constants/constants.dart';
import 'package:filevia/providers/providers.dart';
import 'package:filevia/services/services.dart';

void main() {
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

  testWidgets('Home search and category tiles navigate to filtered Explore',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1024, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final navProvider = NavigationProvider();
    addTearDown(navProvider.dispose);

    await tester.pumpWidget(FileviaApp(navigationProvider: navProvider));
    await tester.pumpAndSettle();

    // Tap Tax & PAN category tile on Home -> jumps to Explore filtered to Tax
    await tester.ensureVisible(find.text('Tax & PAN').first);
    await tester.tap(find.text('Tax & PAN').first);
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.explore);
    expect(find.text('PAN'), findsOneWidget);

    // Go back Home and submit a search query for driving
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('Home')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'driving');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.explore);
    expect(find.text('Driving Licence'), findsOneWidget);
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
    expect(find.text('Residency Certificate.pdf'), findsWidgets);
    expect(tester.takeException(), isNull);

    // History
    await tester.tap(find.descendant(of: navBar, matching: find.text('History')));
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.history);
    expect(find.text('Activity History'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Profile
    await tester.tap(find.descendant(of: navBar, matching: find.text('Profile')));
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.profile);
    expect(find.text('Local Profile'), findsOneWidget);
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
