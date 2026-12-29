import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';

/// Complete Application Settings screen covering Theme (Light/System/Dark),
/// Language selection, live Font Size scaling, Notification preferences,
/// Privacy controls, and Reset to Defaults — all persisted locally.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settingsProvider,
    required this.themeProvider,
    required this.historyProvider,
  });

  final SettingsProvider settingsProvider;
  final ThemeProvider themeProvider;
  final HistoryProvider historyProvider;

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
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Clear'),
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
        ..showSnackBar(const SnackBar(content: Text('Activity history cleared')));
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
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Reset'),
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
          const SnackBar(content: Text('Settings restored to defaults')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge([settingsProvider, themeProvider]),
      builder: (context, _) {
        final settings = settingsProvider.settings;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Settings', overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(
                tooltip: 'Reset to defaults',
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
                    const SectionHeader(
                      title: 'Appearance & Text Size',
                      subtitle: 'Customize light/dark navy theme and readable font scaling.',
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    SurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Theme Mode', style: textTheme.titleSmall),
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
                            segments: const [
                              ButtonSegment(
                                value: ThemeMode.light,
                                label: Text('Light'),
                                icon: Icon(Icons.light_mode_outlined, size: 18),
                              ),
                              ButtonSegment(
                                value: ThemeMode.system,
                                label: Text('System'),
                                icon: Icon(
                                  Icons.brightness_auto_outlined,
                                  size: 18,
                                ),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                label: Text('Dark'),
                                icon: Icon(Icons.dark_mode_outlined, size: 18),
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
                              Text('Font Size', style: textTheme.titleSmall),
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
                            'Sample preview: Official documents and guidance scale immediately across Filevia.',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                    // Language Selection
                    const SectionHeader(
                      title: 'Language',
                      subtitle: 'Select your preferred interface language.',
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
                                        'Active language: ${settings.language.label}',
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
                    const SectionHeader(
                      title: 'Notification Preferences',
                      subtitle: 'Choose which local reminders Filevia prepares for you.',
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    SurfaceCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          SwitchListTile(
                            secondary: const IconTile(
                              icon: Icons.checklist_rounded,
                              tone: AppTone.success,
                              size: 40,
                              iconSize: AppConstants.iconSm,
                            ),
                            title: const Text('Checklist Reminders'),
                            subtitle: const Text(
                              'Highlight incomplete document checklists',
                            ),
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
                            title: const Text('Document Renewal Alerts'),
                            subtitle: const Text(
                              'Remind before passport or licence expiry',
                            ),
                            value: settings.renewalAlertsEnabled,
                            onChanged: settingsProvider.setRenewalAlerts,
                          ),
                          const Divider(),
                          SwitchListTile(
                            secondary: const IconTile(
                              icon: Icons.campaign_outlined,
                              tone: AppTone.info,
                              size: 40,
                              iconSize: AppConstants.iconSm,
                            ),
                            title: const Text('Portal Update Notices'),
                            subtitle: const Text(
                              'Notify when guidance links are updated',
                            ),
                            value: settings.updateNoticesEnabled,
                            onChanged: settingsProvider.setUpdateNotices,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                    // Privacy Settings
                    const SectionHeader(
                      title: 'Privacy & Data',
                      subtitle: 'Control local activity tracking and offline privacy.',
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
                            title: const Text('Record Activity History'),
                            subtitle: const Text(
                              'Save document views, searches, and filenames locally',
                            ),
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
                            title: const Text('Mask Sample Details'),
                            subtitle: const Text(
                              'Hide placeholder names in shared previews',
                            ),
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
                            title: const Text('Offline-Only Mode'),
                            subtitle: const Text(
                              'Keep all profiles, bookmarks, and checklists on-device',
                            ),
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
                            title: const Text('Clear Activity History'),
                            subtitle: const Text(
                              'Remove recorded searches and viewed items',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _confirmClearHistory(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                    OutlinedButton.icon(
                      onPressed: () => _confirmReset(context),
                      icon: const Icon(Icons.restore_rounded, size: 18),
                      label: const Text('Reset All Settings to Defaults'),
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
