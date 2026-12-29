import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:filevia/app.dart';
import 'package:filevia/constants/constants.dart';
import 'package:filevia/providers/providers.dart';

void main() {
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
    expect(find.text('Passport Renewal Guide'), findsOneWidget);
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

    // Tap Tax & Filings category tile on Home -> jumps to Explore filtered to Tax
    await tester.ensureVisible(find.text('Tax & Filings').first);
    await tester.tap(find.text('Tax & Filings').first);
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.explore);
    expect(find.text('Tax & Filings'), findsOneWidget);

    // Go back Home and submit a search query
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'passport');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.explore);
    expect(find.text('Citizen ID Records'), findsOneWidget);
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

    // Home
    expect(navProvider.currentDestination, AppDestination.home);
    expect(find.text('Welcome to Filevia'), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(tester.takeException(), isNull);

    final navBar = find.byType(NavigationBar);

    // Explore
    await tester.tap(find.descendant(of: navBar, matching: find.text('Explore')));
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.explore);
    expect(find.text('Explore Services'), findsOneWidget);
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
