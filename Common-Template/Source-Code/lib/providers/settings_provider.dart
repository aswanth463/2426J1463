import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/services.dart';

/// Manages application settings (theme, language, font size, notifications,
/// and privacy) with automatic local `SharedPreferences` persistence.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider({
    this._storageService = const SettingsStorageService(),
  });

  final SettingsStorageService _storageService;

  AppSettings _settings = const AppSettings();
  bool _isLoaded = false;
  bool _isDisposed = false;

  AppSettings get settings => _settings;

  bool get isLoaded => _isLoaded;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _safeNotify() {
    if (!_isDisposed) notifyListeners();
  }

  Future<void> load() async {
    try {
      _settings = await _storageService.load();
    } catch (_) {
      _settings = const AppSettings();
    }
    _isLoaded = true;
    _safeNotify();
  }

  Future<void> _update(AppSettings next) async {
    _settings = next;
    _safeNotify();
    try {
      await _storageService.save(_settings);
    } catch (_) {
      // Keep UI responsive even if storage is unavailable.
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_settings.themeMode == mode) return;
    await _update(_settings.copyWith(themeMode: mode));
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (_settings.language == language) return;
    await _update(_settings.copyWith(language: language));
  }

  Future<void> setFontSize(FontSizeOption fontSize) async {
    if (_settings.fontSize == fontSize) return;
    await _update(_settings.copyWith(fontSize: fontSize));
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    if (_settings.notificationsEnabled == enabled) return;
    await _update(_settings.copyWith(notificationsEnabled: enabled));
  }

  Future<void> setChecklistReminders(bool enabled) async {
    if (_settings.checklistRemindersEnabled == enabled) return;
    await _update(_settings.copyWith(checklistRemindersEnabled: enabled));
  }

  Future<void> setRenewalAlerts(bool enabled) async {
    if (_settings.renewalAlertsEnabled == enabled) return;
    await _update(_settings.copyWith(renewalAlertsEnabled: enabled));
  }

  Future<void> setTaskReminders(bool enabled) async {
    if (_settings.taskRemindersEnabled == enabled) return;
    await _update(_settings.copyWith(taskRemindersEnabled: enabled));
  }

  Future<void> setUpdateNotices(bool enabled) async {
    if (_settings.updateNoticesEnabled == enabled) return;
    await _update(_settings.copyWith(updateNoticesEnabled: enabled));
  }

  Future<void> setSaveActivityHistory(bool enabled) async {
    if (_settings.saveActivityHistory == enabled) return;
    await _update(_settings.copyWith(saveActivityHistory: enabled));
  }

  Future<void> setMaskSensitiveExamples(bool enabled) async {
    if (_settings.maskSensitiveExamples == enabled) return;
    await _update(_settings.copyWith(maskSensitiveExamples: enabled));
  }

  Future<void> setOfflineOnlyMode(bool enabled) async {
    if (_settings.offlineOnlyMode == enabled) return;
    await _update(_settings.copyWith(offlineOnlyMode: enabled));
  }

  Future<void> resetToDefaults() async {
    _settings = const AppSettings();
    _safeNotify();
    try {
      await _storageService.clear();
    } catch (_) {
      // Ignore storage errors on reset.
    }
  }
}
