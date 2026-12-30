import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:filevia/app.dart';
import 'package:filevia/providers/providers.dart';
import 'package:filevia/services/services.dart';

void main() {
  test('InputSanitizer strips control chars, clamps length, and validates', () {
    expect(
      InputSanitizer.cleanText('  Hello\x00\x07   World  '),
      'Hello World',
    );
    expect(
      InputSanitizer.cleanText('abcdefghij', maxLength: 5),
      'abcde',
    );
    expect(
      InputSanitizer.cleanFolder('Tax/2026:<>?*'),
      'Tax2026',
    );
    expect(InputSanitizer.cleanFolder('///'), 'General');

    expect(InputSanitizer.validateTitle('', fieldName: 'Name'), isNotNull);
    expect(InputSanitizer.validateTitle('A', fieldName: 'Name'), isNotNull);
    expect(InputSanitizer.validateTitle('Aadhaar', fieldName: 'Name'), isNull);
    expect(InputSanitizer.validateOptionalNote('Valid note'), isNull);
  });

  test('Storage services recover gracefully from corrupted JSON', () async {
    SharedPreferences.setMockInitialValues({
      ChecklistStorageService.storageKey: '{corrupted-json',
      SavedDocumentsStorageService.storageKey: 'not-a-list',
      HistoryStorageService.storageKey: '{{{',
      ProfileStorageService.storageKey: '[1, 2, 3]',
      SettingsStorageService.storageKey: 'bad',
      GuidanceStorageService.storageKey: 'corrupt',
    });

    final checklists = await const ChecklistStorageService().load();
    expect(checklists, isNotEmpty);

    final saved = await const SavedDocumentsStorageService().load();
    expect(saved, isNotEmpty);

    final history = await const HistoryStorageService().load();
    expect(history, isEmpty);

    final profile = await const ProfileStorageService().load();
    expect(profile.isConfigured, isFalse);

    final settings = await const SettingsStorageService().load();
    expect(settings.offlineOnlyMode, isTrue);

    expect(await const GuidanceStorageService().cachedCount(), 0);
  });

  test('PrivacyStorageService.clearAllLocalData wipes all Filevia keys',
      () async {
    SharedPreferences.setMockInitialValues({
      for (final key in PrivacyStorageService.allStorageKeys) key: 'value',
      'unrelated_other_key': 'keep_me',
    });

    final removed = await PrivacyStorageService.clearAllLocalData();
    expect(removed, PrivacyStorageService.allStorageKeys.length);

    final prefs = await SharedPreferences.getInstance();
    for (final key in PrivacyStorageService.allStorageKeys) {
      expect(prefs.containsKey(key), isFalse);
    }
    expect(prefs.getString('unrelated_other_key'), 'keep_me');
  });

  testWidgets('SettingsScreen Clear All Local Data wipes local data cleanly',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      HistoryStorageService.storageKey: '[]',
      ProfileStorageService.storageKey: '{"name":"Test"}',
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final settingsProvider = SettingsProvider();
    final historyProvider = HistoryProvider();
    addTearDown(settingsProvider.dispose);
    addTearDown(historyProvider.dispose);
    await settingsProvider.load();
    await historyProvider.load();

    await tester.pumpWidget(
      FileviaApp(
        settingsProvider: settingsProvider,
        historyProvider: historyProvider,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Clear All Local Data'));
    await tester.tap(find.text('Clear All Local Data'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Clear All Data'));
    await tester.pumpAndSettle();

    expect(find.text('All local Filevia data cleared'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
