import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:filevia/app.dart';
import 'package:filevia/constants/constants.dart';
import 'package:filevia/models/models.dart';
import 'package:filevia/providers/providers.dart';
import 'package:filevia/screens/screens.dart';
import 'package:filevia/services/services.dart';

class FakeNotificationService implements NotificationService {
  final List<Map<String, Object?>> shown = [];
  final Map<int, Map<String, Object?>> scheduled = {};
  final List<int> cancelled = [];
  int cancelAllCount = 0;
  bool initialized = false;
  bool permission = false;
  bool exactAlarms = true;

  @override
  Future<bool> initialize() async {
    initialized = true;
    return true;
  }

  @override
  Future<bool> requestPermission() async {
    permission = true;
    return true;
  }

  @override
  Future<bool> hasPermission() async => permission;

  @override
  Future<bool> canScheduleExactAlarms() async => exactAlarms;

  @override
  Future<bool> requestExactAlarms() async {
    exactAlarms = true;
    return true;
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    shown.add({
      'id': id,
      'title': title,
      'body': body,
      'payload': payload,
    });
  }

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    scheduled[id] = {
      'id': id,
      'title': title,
      'body': body,
      'scheduledDate': scheduledDate,
      'payload': payload,
    };
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    scheduled.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCount++;
    scheduled.clear();
  }

  void resetPermission({bool granted = true, bool exact = true}) {
    permission = granted;
    exactAlarms = exact;
  }
}

void main() {
  const futureDue = Duration(days: 2);

  Future<NotificationProvider> makeProvider({
    required SettingsProvider settingsProvider,
    required ChecklistProvider checklistProvider,
    required FakeNotificationService service,
    ReminderStorageService? storageService,
  }) async {
    await settingsProvider.load();
    await checklistProvider.loadChecklists();
    final provider = NotificationProvider(
      settingsProvider: settingsProvider,
      checklistProvider: checklistProvider,
      notificationService: service,
      storageService: storageService ?? const ReminderStorageService(),
    );
    await provider.load();
    return provider;
  }

  test('Notification localization keys are complete in EN, TA, and HI', () {
    const en = AppLocalizations(AppLanguage.english);
    const ta = AppLocalizations(AppLanguage.tamil);
    const hi = AppLocalizations(AppLanguage.hindi);
    const keys = [
      'title_notifications',
      'tooltip_notifications',
      'settings_manage_notifications',
      'settings_manage_notifications_sub',
      'notif_master_toggle',
      'notif_master_sub',
      'notif_task_toggle',
      'notif_task_sub',
      'notif_status_granted',
      'notif_status_denied',
      'notif_status_disabled',
      'notif_status_exact_allowed',
      'notif_status_exact_inexact',
      'notif_scheduled_count',
      'notif_enable_action',
      'notif_exact_action',
      'notif_permission_toast',
      'notif_permission_denied_toast',
      'notif_test_action',
      'notif_test_toast',
      'notif_checklists_section',
      'notif_checklists_sub',
      'notif_checklist_toggle',
      'notif_checklist_empty',
      'notif_checklist_items',
      'notif_due_tomorrow',
      'notif_checklist_reminder_test',
      'notif_checklist_title',
      'notif_checklist_body',
      'notif_reminders_section',
      'notif_reminders_sub',
      'notif_add_reminder',
      'notif_edit_reminder',
      'notif_delete_reminder',
      'notif_no_reminders',
      'notif_no_reminders_sub',
      'notif_filter_all',
      'notif_kind_document',
      'notif_kind_renewal',
      'notif_kind_task',
      'notif_due_label',
      'notif_disabled_label',
      'notif_overdue',
      'notif_saved_toast',
      'notif_updated_toast',
      'notif_deleted_toast',
      'notif_test_title',
      'notif_test_body',
      'notif_document_title',
      'notif_renewal_title',
      'notif_task_title',
      'notif_field_title',
      'notif_field_notes',
      'notif_field_kind',
      'notif_field_date',
      'notif_field_time',
      'notif_preset_passport',
      'notif_preset_licence',
      'notif_preset_kyc',
      'btn_undo',
    ];

    for (final key in keys) {
      expect(en.text(key), isNot(key), reason: 'Missing EN key $key');
      expect(ta.text(key), isNot(key), reason: 'Missing TA key $key');
      expect(hi.text(key), isNot(key), reason: 'Missing HI key $key');
      expect(ta.text(key), isNotEmpty, reason: 'Empty TA key $key');
      expect(hi.text(key), isNotEmpty, reason: 'Empty HI key $key');
    }

    for (final key in [
      'notif_checklist_body',
      'notif_checklist_items',
      'notif_scheduled_count',
    ]) {
      for (final l10n in [en, ta, hi]) {
        expect(l10n.text(key), contains('{'));
      }
    }
  });

  test('notificationIdFor is stable and distinct across keys', () {
    expect(notificationIdFor('checklist:1'), notificationIdFor('checklist:1'));
    expect(notificationIdFor('checklist:1'), isNot(notificationIdFor('checklist:2')));
    expect(notificationIdFor('reminder:a'), isNot(notificationIdFor('checklist:a')));
    expect(notificationIdFor('checklist:1'), greaterThan(0));
  });

  test('NotificationProvider schedules checklist and reminder alerts respecting settings',
      () async {
    SharedPreferences.setMockInitialValues({});
    final service = FakeNotificationService();
    final settingsProvider = SettingsProvider();
    final checklistProvider = ChecklistProvider();
    addTearDown(settingsProvider.dispose);
    addTearDown(checklistProvider.dispose);

    final provider = await makeProvider(
      settingsProvider: settingsProvider,
      checklistProvider: checklistProvider,
      service: service,
    );
    addTearDown(provider.dispose);

    expect(service.initialized, isTrue);
    expect(provider.permissionGranted, isFalse);
    expect(service.scheduled, isEmpty);

    await checklistProvider.createChecklist(
      title: 'Passport Renewal',
      initialDocumentTitles: const ['Photo', 'Form'],
    );
    await provider.requestPermission();
    expect(provider.permissionGranted, isTrue);
    final checklistCount = provider.incompleteChecklists.length;
    expect(provider.scheduledCount, checklistCount);
    final createdChecklist = checklistProvider.checklists
        .firstWhere((item) => item.title == 'Passport Renewal');
    final checklistId = notificationIdFor('checklist:${createdChecklist.id}');
    expect(service.scheduled.containsKey(checklistId), isTrue);
    expect(service.scheduled[checklistId]!['body'], contains('Passport Renewal'));
    expect(service.scheduled[checklistId]!['body'], contains('2'));

    final document = await provider.addReminder(
      title: 'Renew ID',
      notes: 'Bring receipt',
      dueAt: DateTime.now().add(futureDue),
      kind: ReminderKind.document,
    );
    final renewal = await provider.addReminder(
      title: 'Vehicle insurance',
      dueAt: DateTime.now().add(futureDue),
      kind: ReminderKind.renewal,
    );
    final task = await provider.addReminder(
      title: 'Call bank',
      dueAt: DateTime.now().add(futureDue),
      kind: ReminderKind.task,
    );
    expect(document, isNotNull);
    expect(renewal, isNotNull);
    expect(task, isNotNull);
    expect(provider.scheduledCount, checklistCount + 3);
    expect(service.scheduled.containsKey(document!.notificationId), isTrue);
    expect(service.scheduled[document.notificationId]!['body'],
        contains('Bring receipt'));
    expect(service.scheduled.containsKey(renewal!.notificationId), isTrue);
    expect(service.scheduled.containsKey(task!.notificationId), isTrue);
    expect(provider.pendingCount, checklistCount + 3);

    await settingsProvider.setRenewalAlerts(false);
    expect(service.scheduled.containsKey(renewal.notificationId), isFalse);
    expect(provider.pendingCount, checklistCount + 2);

    await settingsProvider.setTaskReminders(false);
    expect(service.scheduled.containsKey(task.notificationId), isFalse);
    expect(provider.pendingCount, checklistCount + 1);

    await settingsProvider.setChecklistReminders(false);
    expect(service.scheduled.containsKey(checklistId), isFalse);
    expect(provider.pendingCount, 1);

    await provider.setNotificationsEnabled(false);
    expect(service.scheduled, isEmpty);
    expect(provider.pendingCount, 0);

    await provider.setNotificationsEnabled(true);
    expect(service.scheduled.containsKey(document.notificationId), isTrue);
  });

  test('NotificationProvider validates, edits, disables, deletes, and persists reminders',
      () async {
    SharedPreferences.setMockInitialValues({});
    final service = FakeNotificationService()
      ..resetPermission();
    final settingsProvider = SettingsProvider();
    final checklistProvider = ChecklistProvider();
    addTearDown(settingsProvider.dispose);
    addTearDown(checklistProvider.dispose);

    final provider = await makeProvider(
      settingsProvider: settingsProvider,
      checklistProvider: checklistProvider,
      service: service,
    );
    addTearDown(provider.dispose);

    expect(await provider.addReminder(
      title: '   ',
      dueAt: DateTime.now().add(futureDue),
    ), isNull);
    expect(await provider.addReminder(
      title: 'Past',
      dueAt: DateTime.now().subtract(const Duration(days: 1)),
    ), isNull);
    expect(await provider.addReminder(
      title: 'x' * 81,
      dueAt: DateTime.now().add(futureDue),
    ), isNull);

    final reminder = await provider.addReminder(
      title: '  Aadhaar update  ',
      notes: '  Online  ',
      dueAt: DateTime.now().add(futureDue),
    );
    expect(reminder!.title, 'Aadhaar update');
    expect(reminder.notes, 'Online');
    expect(provider.findById(reminder.id), isNotNull);
    expect(service.scheduled.containsKey(reminder.notificationId), isTrue);

    final newDue = DateTime.now().add(const Duration(days: 5));
    expect(await provider.updateReminder(
      reminder.id,
      title: 'Aadhaar renewal',
      notes: 'Visit center',
      dueAt: newDue,
      kind: ReminderKind.renewal,
    ), isTrue);
    final updated = provider.findById(reminder.id)!;
    expect(updated.title, 'Aadhaar renewal');
    expect(updated.kind, ReminderKind.renewal);
    expect(updated.dueAt, newDue);
    expect(service.scheduled[updated.notificationId]!['scheduledDate'], newDue);

    await provider.setReminderEnabled(reminder.id, false);
    expect(provider.findById(reminder.id)!.isEnabled, isFalse);
    expect(service.scheduled.containsKey(reminder.notificationId), isFalse);
    await provider.setReminderEnabled(reminder.id, true);
    expect(service.scheduled.containsKey(reminder.notificationId), isTrue);

    final nextSettings = SettingsProvider();
    final nextChecklists = ChecklistProvider();
    final nextService = FakeNotificationService()..resetPermission();
    addTearDown(nextSettings.dispose);
    addTearDown(nextChecklists.dispose);
    final restarted = await makeProvider(
      settingsProvider: nextSettings,
      checklistProvider: nextChecklists,
      service: nextService,
    );
    addTearDown(restarted.dispose);

    expect(restarted.reminders, hasLength(1));
    expect(restarted.reminders.first.title, 'Aadhaar renewal');
    expect(restarted.reminders.first.notificationId, updated.notificationId);
    expect(nextService.scheduled.containsKey(updated.notificationId), isTrue);

    await provider.deleteReminder(reminder.id);
    expect(provider.findById(reminder.id), isNull);
    expect(service.cancelled, contains(updated.notificationId));
    expect(service.scheduled.containsKey(updated.notificationId), isFalse);
  });

  test('sendTestNotification uses localized checklist and reminder text', () async {
    SharedPreferences.setMockInitialValues({});
    final service = FakeNotificationService()..resetPermission();
    final settingsProvider = SettingsProvider();
    final checklistProvider = ChecklistProvider();
    addTearDown(settingsProvider.dispose);
    addTearDown(checklistProvider.dispose);

    final provider = await makeProvider(
      settingsProvider: settingsProvider,
      checklistProvider: checklistProvider,
      service: service,
    );
    addTearDown(provider.dispose);

    await provider.sendTestNotification();
    expect(service.shown.last['title'], AppLocalizations(AppLanguage.english).text('notif_test_title'));
    expect(service.shown.last['payload'], 'test');

    await settingsProvider.setLanguage(AppLanguage.tamil);
    await provider.sendTestNotification();
    expect(service.shown.last['title'], AppLocalizations(AppLanguage.tamil).text('notif_test_title'));

    final checklist = await checklistProvider.createChecklist(
      title: 'Voter ID',
      initialDocumentTitles: const ['Form', 'Photo'],
    );
    await provider.sendTestNotification(checklist);
    expect(service.shown.last['title'], AppLocalizations(AppLanguage.tamil).text('notif_checklist_title'));
    expect(service.shown.last['body'], contains('Voter ID'));
    expect(service.shown.last['body'], contains('2'));
    expect(service.shown.last['payload'], 'checklist:${checklist.id}');
  });

  testWidgets('NotificationsScreen renders status, toggles, and manages reminders',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = FakeNotificationService()..resetPermission();
    final settingsProvider = SettingsProvider();
    final checklistProvider = ChecklistProvider();
    addTearDown(settingsProvider.dispose);
    addTearDown(checklistProvider.dispose);

    final provider = await makeProvider(
      settingsProvider: settingsProvider,
      checklistProvider: checklistProvider,
      service: service,
    );
    addTearDown(provider.dispose);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('ta'), Locale('hi')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        home: AppLocalizationsScope(
          language: AppLanguage.english,
          child: NotificationsScreen(notificationProvider: provider),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsWidgets);
    expect(find.text('Device notifications allowed'), findsOneWidget);
    expect(find.text('No reminders yet'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Add Reminder'),
      ),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField).first, 'Passport renewal');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Passport renewal'), findsOneWidget);
    expect(provider.reminders, hasLength(1));
    expect(service.scheduled,
        hasLength(provider.incompleteChecklists.length + provider.reminders.length));

    await tester.ensureVisible(find.byTooltip('Delete reminder'));
    await tester.tap(find.byTooltip('Delete reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();

    expect(provider.reminders, isEmpty);
    expect(find.text('Undo'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(provider.reminders, hasLength(1));
    expect(find.text('Passport renewal'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Main shell bell and Settings expose functional notifications links',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final notificationProvider = NotificationProvider(
      settingsProvider: SettingsProvider(),
      checklistProvider: ChecklistProvider(),
      notificationService: FakeNotificationService()..resetPermission(),
    );
    addTearDown(notificationProvider.dispose);
    addTearDown(notificationProvider.settingsProvider.dispose);
    addTearDown(notificationProvider.checklistProvider.dispose);
    await notificationProvider.load();

    await tester.pumpWidget(FileviaApp(notificationProvider: notificationProvider));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Notifications'), findsOneWidget);
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsWidgets);
    expect(find.text('Device notifications allowed'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Manage Reminders & Permissions'));
    expect(find.text('Manage Reminders & Permissions'), findsOneWidget);
    await tester.tap(find.text('Manage Reminders & Permissions'));
    await tester.pumpAndSettle();
    expect(find.text('Device notifications allowed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
