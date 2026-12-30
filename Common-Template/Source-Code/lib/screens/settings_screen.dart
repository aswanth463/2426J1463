import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import 'notifications_screen.dart';

/// Complete Application Settings screen covering Theme (Light/System/Dark),
/// Language selection, live Font Size scaling, Notification preferences,
/// Privacy controls, and Reset to Defaults — all persisted locally.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settingsProvider,
    required this.themeProvider,
    required this.historyProvider,
    this.notificationProvider,
  });

  final SettingsProvider settingsProvider;
  final ThemeProvider themeProvider;
  final HistoryProvider historyProvider;
  final NotificationProvider? notificationProvider;

  Future<void> _confirmClearHistory(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear Activity History?'),
          content: const Text(
            'This will remove all locally recorded document views, searches, generated filenames, and completed checklists.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(context.l10n.text('btn_cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(context.l10n.text('btn_clear')),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await historyProvider.clearAll();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.text('msg_history_cleared'))),
        );
    }
  }

  Future<void> _confirmClearAllLocalData(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear All Local Data?'),
          content: const Text(
            'This will remove all locally stored profile info, saved bookmarks, checklists, activity history, reminders, and settings from this device.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(context.l10n.text('btn_cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Clear All Data'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await PrivacyStorageService.clearAllLocalData();
      await historyProvider.clearAll();
      await settingsProvider.resetToDefaults();
      themeProvider.setThemeMode(ThemeMode.system);
      historyProvider.trackingEnabled = true;
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('All local Filevia data cleared')),
        );
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reset Settings?'),
          content: const Text(
            'Restore theme, language, font size, notification, and privacy preferences to their default values.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(context.l10n.text('btn_cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(context.l10n.text('btn_reset')),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await settingsProvider.resetToDefaults();
      themeProvider.setThemeMode(ThemeMode.system);
      historyProvider.trackingEnabled = true;
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.text('msg_settings_reset'))),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: Listenable.merge([settingsProvider, themeProvider]),
      builder: (context, _) {
        final settings = settingsProvider.settings;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              l10n.text('title_settings'),
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                tooltip: l10n.text('btn_reset'),
                icon: const Icon(Icons.refresh_rounded),
                onPressed: () => _confirmReset(context),
              ),
              const SizedBox(width: AppConstants.spacingXs),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                vertical: AppConstants.spacingLg,
              ),
              child: ResponsiveContainer(
                maxWidth: 920,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Appearance & Font Size
                    SectionHeader(
                      title: l10n.text('settings_appearance_title'),
                      subtitle: l10n.text('settings_appearance_sub'),
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    SurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.text('settings_theme_mode'),
                            style: textTheme.titleSmall,
                          ),
                          const SizedBox(height: AppConstants.spacingSm),
                          SegmentedButton<ThemeMode>(
                            showSelectedIcon: false,
                            style: const ButtonStyle(
                              visualDensity: VisualDensity.compact,
                              padding: WidgetStatePropertyAll(
                                EdgeInsets.symmetric(
                                  horizontal: AppConstants.spacingSm,
                                ),
                              ),
                            ),
                            segments: [
                              ButtonSegment(
                                value: ThemeMode.light,
                                label: Text(l10n.text('theme_light')),
                                icon: const Icon(
                                  Icons.light_mode_outlined,
                                  size: 18,
                                ),
                              ),
                              ButtonSegment(
                                value: ThemeMode.system,
                                label: Text(l10n.text('theme_system')),
                                icon: const Icon(
                                  Icons.brightness_auto_outlined,
                                  size: 18,
                                ),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                label: Text(l10n.text('theme_dark')),
                                icon: const Icon(
                                  Icons.dark_mode_outlined,
                                  size: 18,
                                ),
                              ),
                            ],
                            selected: {themeProvider.themeMode},
                            onSelectionChanged: (selection) {
                              final mode = selection.first;
                              themeProvider.setThemeMode(mode);
                              settingsProvider.setThemeMode(mode);
                            },
                          ),
                          const Divider(height: AppConstants.spacingLg),
                          Wrap(
                            spacing: AppConstants.spacingSm,
                            runSpacing: AppConstants.spacingXs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                l10n.text('settings_font_size'),
                                style: textTheme.titleSmall,
                              ),
                              StatusBadge(
                                label:
                                    '${settings.fontSize.label} (${(settings.fontSize.scale * 100).round()}%)',
                                tone: AppTone.primary,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spacingSm),
                          Wrap(
                            spacing: AppConstants.spacingSm,
                            runSpacing: AppConstants.spacingSm,
                            children: [
                              for (final option in FontSizeOption.values)
                                ChoiceChip(
                                  label: Text(option.label),
                                  selected: settings.fontSize == option,
                                  onSelected: (_) =>
                                      settingsProvider.setFontSize(option),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spacingSm),
                          Text(
                            l10n.text('settings_font_preview'),
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                    // Language Selection
                    SectionHeader(
                      title: l10n.text('settings_language_title'),
                      subtitle: l10n.text('settings_language_sub'),
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    SurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppConstants.spacingSm,
                            runSpacing: AppConstants.spacingSm,
                            children: [
                              for (final lang in AppLanguage.values)
                                ChoiceChip(
                                  label: Text(
                                    lang == AppLanguage.english
                                        ? lang.label
                                        : '${lang.label} (${lang.nativeLabel})',
                                  ),
                                  selected: settings.language == lang,
                                  onSelected: (_) =>
                                      settingsProvider.setLanguage(lang),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spacingMd),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppConstants.spacingMd),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerLow,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusMd,
                              ),
                            ),
                            child: Row(
                              children: [
                                const IconTile(
                                  icon: Icons.translate_rounded,
                                  tone: AppTone.info,
                                  size: 38,
                                  iconSize: 18,
                                ),
                                const SizedBox(width: AppConstants.spacingMd),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        settings.language.greeting,
                                        style: textTheme.titleSmall,
                                      ),
                                      Text(
                                        '${l10n.text('settings_active_language')}: ${settings.language.label}',
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                    // Notification Preferences
                    SectionHeader(
                      title: l10n.text('settings_notifications_title'),
                      subtitle: l10n.text('settings_notifications_sub'),
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                      SurfaceCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            SwitchListTile(
                              secondary: const IconTile(
                                icon: Icons.notifications_none_rounded,
                                tone: AppTone.primary,
                                size: 40,
                                iconSize: AppConstants.iconSm,
                              ),
                              title: Text(l10n.text('notif_master_toggle')),
                              subtitle: Text(l10n.text('notif_master_sub')),
                              value: settings.notificationsEnabled,
                              onChanged: notificationProvider != null
                                  ? notificationProvider!
                                      .setNotificationsEnabled
                                  : settingsProvider.setNotificationsEnabled,
                            ),
                            const Divider(),
                            SwitchListTile(
                              secondary: const IconTile(
                                icon: Icons.checklist_rounded,
                              tone: AppTone.success,
                              size: 40,
                              iconSize: AppConstants.iconSm,
                            ),
                            title: Text(l10n.text('notif_checklist')),
                            subtitle: Text(l10n.text('notif_checklist_sub')),
                            value: settings.checklistRemindersEnabled,
                            onChanged: settingsProvider.setChecklistReminders,
                          ),
                          const Divider(),
                          SwitchListTile(
                            secondary: const IconTile(
                              icon: Icons.event_available_outlined,
                              tone: AppTone.warning,
                              size: 40,
                              iconSize: AppConstants.iconSm,
                            ),
                            title: Text(l10n.text('notif_renewal')),
                            subtitle: Text(l10n.text('notif_renewal_sub')),
                            value: settings.renewalAlertsEnabled,
                            onChanged: settingsProvider.setRenewalAlerts,
                          ),
                          const Divider(),
                          SwitchListTile(
                            secondary: const IconTile(
                              icon: Icons.task_alt_rounded,
                              tone: AppTone.success,
                              size: 40,
                              iconSize: AppConstants.iconSm,
                            ),
                            title: Text(l10n.text('notif_task_toggle')),
                            subtitle: Text(l10n.text('notif_task_sub')),
                            value: settings.taskRemindersEnabled,
                            onChanged: settingsProvider.setTaskReminders,
                          ),
                          const Divider(),
                          SwitchListTile(
                            secondary: const IconTile(
                              icon: Icons.campaign_outlined,
                              tone: AppTone.info,
                              size: 40,
                              iconSize: AppConstants.iconSm,
                            ),
                            title: Text(l10n.text('notif_updates')),
                            subtitle: Text(l10n.text('notif_updates_sub')),
                            value: settings.updateNoticesEnabled,
                            onChanged: settingsProvider.setUpdateNotices,
                          ),
                        ],
                      ),
                    ),
                    if (notificationProvider != null) ...[
                      const SizedBox(height: AppConstants.spacingSm),
                      SurfaceCard(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => NotificationsScreen(
                                notificationProvider: notificationProvider!,
                              ),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            const IconTile(
                              icon: Icons.alarm_rounded,
                              tone: AppTone.secondary,
                              size: 40,
                              iconSize: AppConstants.iconSm,
                            ),
                            const SizedBox(width: AppConstants.spacingMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.text('settings_manage_notifications'),
                                    style: textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.text(
                                        'settings_manage_notifications_sub'),
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppConstants.spacingLg),
                    // Privacy Settings
                    SectionHeader(
                      title: l10n.text('settings_privacy_title'),
                      subtitle: l10n.text('settings_privacy_sub'),
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    SurfaceCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          SwitchListTile(
                            secondary: const IconTile(
                              icon: Icons.history_rounded,
                              tone: AppTone.primary,
                              size: 40,
                              iconSize: AppConstants.iconSm,
                            ),
                            title: Text(l10n.text('privacy_history')),
                            subtitle: Text(l10n.text('privacy_history_sub')),
                            value: settings.saveActivityHistory,
                            onChanged: (value) {
                              historyProvider.trackingEnabled = value;
                              settingsProvider.setSaveActivityHistory(value);
                            },
                          ),
                          const Divider(),
                          SwitchListTile(
                            secondary: const IconTile(
                              icon: Icons.visibility_off_outlined,
                              tone: AppTone.secondary,
                              size: 40,
                              iconSize: AppConstants.iconSm,
                            ),
                            title: Text(l10n.text('privacy_mask')),
                            subtitle: Text(l10n.text('privacy_mask_sub')),
                            value: settings.maskSensitiveExamples,
                            onChanged: settingsProvider.setMaskSensitiveExamples,
                          ),
                          const Divider(),
                          SwitchListTile(
                            secondary: const IconTile(
                              icon: Icons.shield_outlined,
                              tone: AppTone.success,
                              size: 40,
                              iconSize: AppConstants.iconSm,
                            ),
                            title: Text(l10n.text('privacy_offline')),
                            subtitle: Text(l10n.text('privacy_offline_sub')),
                            value: settings.offlineOnlyMode,
                            onChanged: settingsProvider.setOfflineOnlyMode,
                          ),
                          const Divider(),
                          ListTile(
                            leading: const IconTile(
                              icon: Icons.delete_sweep_outlined,
                              tone: AppTone.error,
                              size: 40,
                              iconSize: AppConstants.iconSm,
                            ),
                            title: Text(l10n.text('privacy_clear_history')),
                            subtitle: Text(
                              l10n.text('privacy_clear_history_sub'),
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _confirmClearHistory(context),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const IconTile(
                              icon: Icons.phonelink_erase_outlined,
                              tone: AppTone.error,
                              size: 40,
                              iconSize: AppConstants.iconSm,
                            ),
                            title: const Text('Clear All Local Data'),
                            subtitle: const Text(
                              'Wipe profile, bookmarks, checklists, history & settings',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _confirmClearAllLocalData(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                    OutlinedButton.icon(
                      onPressed: () => _confirmReset(context),
                      icon: const Icon(Icons.restore_rounded, size: 18),
                      label: Text(l10n.text('settings_reset_all')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
