import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:filevia/app.dart';
import 'package:filevia/constants/constants.dart';
import 'package:filevia/providers/providers.dart';

void main() {
  testWidgets('FileviaApp renders design system home screen on mobile',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FileviaApp());
    await tester.pumpAndSettle();

    expect(find.text('Filevia'), findsOneWidget);
    expect(find.text('Core Services'), findsOneWidget);
    expect(find.text('Design Foundations'), findsOneWidget);
    expect(find.text('Document Vault'), findsOneWidget);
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

  test('AppBreakpoints resolves columns across viewport classes', () {
    expect(AppBreakpoints.gridColumns(390), 1);
    expect(AppBreakpoints.gridColumns(768), 2);
    expect(AppBreakpoints.gridColumns(1280), 3);
  });
}
