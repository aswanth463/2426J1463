import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:filevia/app.dart';
import 'package:filevia/providers/providers.dart';

void main() {
  testWidgets('FileviaApp renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const FileviaApp());

    expect(find.text('Filevia'), findsOneWidget);
    expect(find.text('Welcome to Filevia'), findsOneWidget);
  });

  testWidgets('Theme toggle updates ThemeProvider brightness',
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
}
