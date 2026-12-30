import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../services/services.dart';
import 'checklist_provider.dart';
import 'settings_provider.dart';

class NotificationProvider extends ChangeNotifier {
  NotificationProvider({
    required this.settingsProvider,
    required this.checklistProvider,
    NotificationService? notificationService,
    this.storageService = const ReminderStorageService(),
  })  : _service = notificationService ?? const LocalNotificationService() {
    settingsProvider.addListener(_handleDependencyChange);
    checklistProvider.addListener(_handleDependencyChange);
  }

  final SettingsProvider settingsProvider;
  final ChecklistProvider checklistProvider;
  final NotificationService _service;
  final ReminderStorageService storageService;

  List<DocumentReminder> _reminders = [];
  Set<int> _scheduledIds = {};
  bool _isLoaded = false;
  bool _isDisposed = false;
  bool _syncInProgress = false;
  bool _syncQueued = false;
  bool _permissionGranted = false;
  bool _exactAlarmsAllowed = true;
  int _idCounter = 0;

  List<DocumentReminder> get reminders {
    final sorted = [..._reminders]..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    return List.unmodifiable(sorted);
  }

  List<DocumentChecklist> get incompleteChecklists => List.unmodifiable(
        checklistProvider.checklists.where((checklist) => !checklist.isComplete),
      );

  int get upcomingReminderCount => _reminders
      .where((reminder) => reminder.isEnabled && !reminder.isOverdue)
      .length;

  int get pendingCount {
    final settings = settingsProvider.settings;
    var count = 0;
    if (settings.notificationsEnabled) {
      if (settings.checklistRemindersEnabled) {
        count += incompleteChecklists.length;
      }
      count += _reminders.where((reminder) {
        if (!reminder.isEnabled || reminder.isOverdue) return false;
        if (reminder.kind == ReminderKind.renewal &&
            !settings.renewalAlertsEnabled) {
          return false;
        }
        if (reminder.kind == ReminderKind.task &&
            !settings.taskRemindersEnabled) {
          return false;
        }
        return true;
      }).length;
    }
    return count;
  }

  bool get isLoaded => _isLoaded;
  bool get permissionGranted => _permissionGranted;
  bool get exactAlarmsAllowed => _exactAlarmsAllowed;
  int get scheduledCount => _scheduledIds.length;

  bool get notificationsActive =>
      settingsProvider.settings.notificationsEnabled && _permissionGranted;

  DocumentReminder? findById(String id) {
    for (final reminder in _reminders) {
      if (reminder.id == id) return reminder;
    }
    return null;
  }

  @override
  void dispose() {
    _isDisposed = true;
    settingsProvider.removeListener(_handleDependencyChange);
    checklistProvider.removeListener(_handleDependencyChange);
    super.dispose();
  }

  void _safeNotify() {
    if (!_isDisposed) notifyListeners();
  }

  void _handleDependencyChange() {
    if (!_isDisposed) {
      syncSchedules();
    }
  }

  Future<void> load() async {
    try {
      _reminders = await storageService.load();
    } catch (_) {
      _reminders = [];
    }
    await _service.initialize();
    _permissionGranted = await _service.hasPermission();
    _exactAlarmsAllowed = await _service.canScheduleExactAlarms();
    _isLoaded = true;
    _safeNotify();
    await syncSchedules();
  }

  Future<bool> requestPermission() async {
    _permissionGranted = await _service.requestPermission();
    if (_permissionGranted) {
      _exactAlarmsAllowed = await _service.requestExactAlarms();
    }
    _safeNotify();
    await syncSchedules();
    return _permissionGranted;
  }

  Future<void> requestExactAlarms() async {
    _exactAlarmsAllowed = await _service.requestExactAlarms();
    _safeNotify();
    await syncSchedules();
  }

  Future<void> refreshPermission() async {
    _permissionGranted = await _service.hasPermission();
    _exactAlarmsAllowed = await _service.canScheduleExactAlarms();
    _safeNotify();
    await syncSchedules();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await settingsProvider.setNotificationsEnabled(enabled);
    if (enabled && !_permissionGranted) {
      await requestPermission();
    } else {
      await syncSchedules();
    }
  }

  String _nextId() {
    _idCounter++;
    return 'rem-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  Future<DocumentReminder?> addReminder({
    required String title,
    String notes = '',
    required DateTime dueAt,
    ReminderKind kind = ReminderKind.document,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty || trimmedTitle.length > 80) return null;
    if (!dueAt.isAfter(DateTime.now())) return null;

    final now = DateTime.now();
    final reminder = DocumentReminder(
      id: _nextId(),
      title: trimmedTitle,
      notes: notes.trim(),
      dueAt: dueAt,
      kind: kind,
      createdAt: now,
      updatedAt: now,
    );
    _reminders = [..._reminders, reminder];
    await _persist();
    return reminder;
  }

  Future<bool> updateReminder(
    String id, {
    required String title,
    String notes = '',
    required DateTime dueAt,
    ReminderKind kind = ReminderKind.document,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty || trimmedTitle.length > 80) return false;
    if (!dueAt.isAfter(DateTime.now())) return false;
    if (findById(id) == null) return false;

    _reminders = [
      for (final reminder in _reminders)
        if (reminder.id == id)
          reminder.copyWith(
            title: trimmedTitle,
            notes: notes.trim(),
            dueAt: dueAt,
            kind: kind,
            updatedAt: DateTime.now(),
          )
        else
          reminder,
    ];
    await _persist();
    return true;
  }

  Future<void> deleteReminder(String id) async {
    final reminder = findById(id);
    if (reminder == null) return;
    await _service.cancel(reminder.notificationId);
    _scheduledIds.remove(reminder.notificationId);
    _reminders = _reminders.where((r) => r.id != id).toList();
    await _persist();
  }

  Future<void> setReminderEnabled(String id, bool enabled) async {
    if (findById(id) == null) return;
    _reminders = [
      for (final reminder in _reminders)
        if (reminder.id == id)
          reminder.copyWith(isEnabled: enabled, updatedAt: DateTime.now())
        else
          reminder,
    ];
    await _persist();
  }

  Future<void> sendTestNotification([DocumentChecklist? checklist]) async {
    final l10n = AppLocalizations(settingsProvider.settings.language);
    final title = checklist != null
        ? l10n.text('notif_checklist_title')
        : l10n.text('notif_test_title');
    final body = checklist != null
        ? l10n
            .text('notif_checklist_body')
            .replaceAll('{title}', checklist.title)
            .replaceAll(
              '{count}',
              '${checklist.totalCount - checklist.completedCount}',
            )
        : l10n.text('notif_test_body');
    await _service.show(
      id: checklist != null
          ? notificationIdFor('checklist:${checklist.id}')
          : 910001,
      title: title,
      body: body,
      payload: checklist != null ? 'checklist:${checklist.id}' : 'test',
    );
  }

  String _titleKeyFor(ReminderKind kind) => switch (kind) {
        ReminderKind.document => 'notif_document_title',
        ReminderKind.renewal => 'notif_renewal_title',
        ReminderKind.task => 'notif_task_title',
      };

  Future<void> syncSchedules() async {
    if (_syncInProgress) {
      _syncQueued = true;
      return;
    }
    _syncInProgress = true;
    try {
      do {
        _syncQueued = false;
        await _performSync();
      } while (_syncQueued && !_isDisposed);
    } finally {
      _syncInProgress = false;
    }
  }

  Future<void> _performSync() async {
    await _service.cancelAll();
    _scheduledIds = {};

    final settings = settingsProvider.settings;
    if (!settings.notificationsEnabled || !_permissionGranted) {
      _safeNotify();
      return;
    }

    final l10n = AppLocalizations(settings.language);
    final now = DateTime.now();

    if (settings.checklistRemindersEnabled) {
      final nextMorning = DateTime(now.year, now.month, now.day + 1, 9, 0);
      for (final checklist in incompleteChecklists) {
        final id = notificationIdFor('checklist:${checklist.id}');
        final title = l10n.text('notif_checklist_title');
        final body = l10n
            .text('notif_checklist_body')
            .replaceAll('{title}', checklist.title)
            .replaceAll(
              '{count}',
              '${checklist.totalCount - checklist.completedCount}',
            );
        await _service.schedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: nextMorning,
          payload: 'checklist:${checklist.id}',
        );
        _scheduledIds.add(id);
      }
    }

    for (final reminder in _reminders) {
      if (!reminder.isEnabled || !reminder.dueAt.isAfter(now)) continue;
      if (reminder.kind == ReminderKind.renewal &&
          !settings.renewalAlertsEnabled) {
        continue;
      }
      if (reminder.kind == ReminderKind.task &&
          !settings.taskRemindersEnabled) {
        continue;
      }
      final notes = reminder.notes.trim();
      final body = notes.isEmpty ? reminder.title : '${reminder.title} — $notes';
      await _service.schedule(
        id: reminder.notificationId,
        title: l10n.text(_titleKeyFor(reminder.kind)),
        body: body,
        scheduledDate: reminder.dueAt,
        payload: 'reminder:${reminder.id}',
      );
      _scheduledIds.add(reminder.notificationId);
    }

    _safeNotify();
  }

  Future<void> _persist() async {
    _safeNotify();
    try {
      await storageService.save(_reminders);
    } catch (_) {}
    await syncSchedules();
  }
}
