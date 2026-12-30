import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:filevia/app.dart';
import 'package:filevia/providers/providers.dart';
import 'package:filevia/services/services.dart';

void main() {
  test('GuidanceStorageService caches all 20 guidance entries locally',
      () async {
    SharedPreferences.setMockInitialValues({});
    const storage = GuidanceStorageService();

    expect(await storage.cachedCount(), 0);
    final count = await storage.warmCache();
    expect(count, 20);
    expect(await storage.cachedCount(), 20);

    final aadhaar = await storage.getCachedById('aadhaar');
    expect(aadhaar, isNotNull);
    expect(aadhaar!['title'], 'Aadhaar');
    expect(aadhaar['isOfficialSourceVerified'], isTrue);

    final sslc = await storage.getCachedById('edu-sslc');
    expect(sslc, isNotNull);
    expect(sslc!['isOfficialSourceVerified'], isFalse);
  });

  test('ConnectivityProvider formats offline and online-only link messages', () {
    final provider = ConnectivityProvider(
      isOnline: false,
      offlineOnlyMode: true,
    );
    addTearDown(provider.dispose);

    expect(provider.isOffline, isTrue);
    expect(
      provider.officialLinkMessage('uidai.gov.in'),
      contains('Offline-Only Mode'),
    );

    provider.setOfflineOnlyMode(false);
    expect(provider.isOffline, isTrue);
    expect(
      provider.officialLinkMessage('uidai.gov.in'),
      contains('No internet connection'),
    );

    provider.setOnline(true);
    expect(provider.isOffline, isFalse);
    expect(
      provider.officialLinkMessage('uidai.gov.in'),
      contains('external browser'),
    );
  });

  testWidgets('Guidance screen shows online-only notice for official links',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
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

    expect(
      find.textContaining('Online-only portals: An internet connection is required'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
