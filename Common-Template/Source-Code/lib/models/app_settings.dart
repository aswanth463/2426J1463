import 'package:material_ui/material_ui.dart';

/// Supported display languages for Filevia (English, Tamil, and Hindi).
enum AppLanguage {
  english(
    code: 'en',
    label: 'English',
    nativeLabel: 'English',
    greeting: 'Welcome to Filevia',
  ),
  tamil(
    code: 'ta',
    label: 'Tamil',
    nativeLabel: 'தமிழ்',
    greeting: 'Filevia-க்கு வரவேற்கிறோம்',
  ),
  hindi(
    code: 'hi',
    label: 'Hindi',
    nativeLabel: 'हिन्दी',
    greeting: 'Filevia में आपका स्वागत है',
  );

  const AppLanguage({
    required this.code,
    required this.label,
    required this.nativeLabel,
    required this.greeting,
  });

  final String code;
  final String label;
  final String nativeLabel;
  final String greeting;

  Locale get locale => Locale(code);

  static AppLanguage fromCode(String? code) {
    for (final lang in AppLanguage.values) {
      if (lang.code == code) return lang;
    }
    return AppLanguage.english;
  }
}

/// Text scaling options applied across the application.
enum FontSizeOption {
  small(label: 'Small', scale: 0.90),
  medium(label: 'Medium', scale: 1.00),
  large(label: 'Large', scale: 1.12),
  extraLarge(label: 'Extra Large', scale: 1.24);

  const FontSizeOption({
    required this.label,
    required this.scale,
  });

  final String label;
  final double scale;

  static FontSizeOption fromName(String? raw) {
    for (final option in FontSizeOption.values) {
      if (option.name == raw) return option;
    }
    return FontSizeOption.medium;
  }
}

/// Complete application settings persisted locally in Filevia.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.language = AppLanguage.english,
    this.fontSize = FontSizeOption.medium,
    this.notificationsEnabled = true,
    this.checklistRemindersEnabled = true,
    this.renewalAlertsEnabled = true,
    this.taskRemindersEnabled = true,
    this.updateNoticesEnabled = false,
    this.saveActivityHistory = true,
    this.maskSensitiveExamples = false,
    this.offlineOnlyMode = true,
  });

  final ThemeMode themeMode;
  final AppLanguage language;
  final FontSizeOption fontSize;
  final bool notificationsEnabled;
  final bool checklistRemindersEnabled;
  final bool renewalAlertsEnabled;
  final bool taskRemindersEnabled;
  final bool updateNoticesEnabled;
  final bool saveActivityHistory;
  final bool maskSensitiveExamples;
  final bool offlineOnlyMode;

  AppSettings copyWith({
    ThemeMode? themeMode,
    AppLanguage? language,
    FontSizeOption? fontSize,
    bool? notificationsEnabled,
    bool? checklistRemindersEnabled,
    bool? renewalAlertsEnabled,
    bool? taskRemindersEnabled,
    bool? updateNoticesEnabled,
    bool? saveActivityHistory,
    bool? maskSensitiveExamples,
    bool? offlineOnlyMode,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      fontSize: fontSize ?? this.fontSize,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      checklistRemindersEnabled:
          checklistRemindersEnabled ?? this.checklistRemindersEnabled,
      renewalAlertsEnabled: renewalAlertsEnabled ?? this.renewalAlertsEnabled,
      taskRemindersEnabled: taskRemindersEnabled ?? this.taskRemindersEnabled,
      updateNoticesEnabled: updateNoticesEnabled ?? this.updateNoticesEnabled,
      saveActivityHistory: saveActivityHistory ?? this.saveActivityHistory,
      maskSensitiveExamples:
          maskSensitiveExamples ?? this.maskSensitiveExamples,
      offlineOnlyMode: offlineOnlyMode ?? this.offlineOnlyMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'language': language.code,
        'fontSize': fontSize.name,
        'notificationsEnabled': notificationsEnabled,
        'checklistRemindersEnabled': checklistRemindersEnabled,
        'renewalAlertsEnabled': renewalAlertsEnabled,
        'taskRemindersEnabled': taskRemindersEnabled,
        'updateNoticesEnabled': updateNoticesEnabled,
        'saveActivityHistory': saveActivityHistory,
        'maskSensitiveExamples': maskSensitiveExamples,
        'offlineOnlyMode': offlineOnlyMode,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final themeRaw = json['themeMode'] as String?;
    final parsedTheme = switch (themeRaw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    return AppSettings(
      themeMode: parsedTheme,
      language: AppLanguage.fromCode(json['language'] as String?),
      fontSize: FontSizeOption.fromName(json['fontSize'] as String?),
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      checklistRemindersEnabled:
          json['checklistRemindersEnabled'] as bool? ?? true,
      renewalAlertsEnabled: json['renewalAlertsEnabled'] as bool? ?? true,
      taskRemindersEnabled: json['taskRemindersEnabled'] as bool? ?? true,
      updateNoticesEnabled: json['updateNoticesEnabled'] as bool? ?? false,
      saveActivityHistory: json['saveActivityHistory'] as bool? ?? true,
      maskSensitiveExamples: json['maskSensitiveExamples'] as bool? ?? false,
      offlineOnlyMode: json['offlineOnlyMode'] as bool? ?? true,
    );
  }
}
