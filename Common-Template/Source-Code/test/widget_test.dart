import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:filevia/app.dart';
import 'package:filevia/constants/constants.dart';
import 'package:filevia/providers/providers.dart';

void main() {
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
    expect(find.text('Core Services'), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(tester.takeException(), isNull);

    // Explore
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.explore);
    expect(find.text('Explore Services'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Saved Documents
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.saved);
    expect(find.text('Saved Documents'), findsWidgets);
    expect(find.text('Residency Certificate.pdf'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // History
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.history);
    expect(find.text('Activity History'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Profile
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.profile);
    expect(find.text('Local Profile'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FileviaApp renders responsively on desktop without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FileviaApp());
    await tester.pumpAndSettle();

    expect(find.text('Unified Digital Document Services'), findsOneWidget);
    expect(find.text('Color Palette'), findsOneWidget);
    expect(find.text('Inputs & Actions'), findsOneWidget);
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

    await tester.tap(find.text('Browse Records'));
    await tester.pumpAndSettle();
    expect(navProvider.currentDestination, AppDestination.explore);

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

  test('NavigationProvider ignores out-of-range indices', () {
    final navProvider = NavigationProvider();
    addTearDown(navProvider.dispose);

    navProvider.selectIndex(-1);
    expect(navProvider.currentIndex, 0);
    navProvider.selectIndex(99);
    expect(navProvider.currentIndex, 0);
    navProvider.selectDestination(AppDestination.saved);
    expect(navProvider.currentDestination, AppDestination.saved);
  });

  test('AppBreakpoints resolves columns across viewport classes', () {
    expect(AppBreakpoints.gridColumns(390), 1);
    expect(AppBreakpoints.gridColumns(768), 2);
    expect(AppBreakpoints.gridColumns(1280), 3);
  });
}
