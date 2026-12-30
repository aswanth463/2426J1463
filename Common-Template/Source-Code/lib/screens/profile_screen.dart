import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';
import 'checklists_screen.dart';
import 'document_categories_screen.dart';
import 'document_comparison_screen.dart';
import 'document_naming_helper_screen.dart';
import 'settings_screen.dart';

/// Complete local User Profile screen featuring profile editing with
/// validation, live saved activity summary, application usage statistics,
/// appearance settings, and quick navigation.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.themeProvider,
    required this.navigationProvider,
    required this.checklistProvider,
    required this.savedProvider,
    required this.historyProvider,
    required this.profileProvider,
    required this.settingsProvider,
  });

  final ThemeProvider themeProvider;
  final NavigationProvider navigationProvider;
  final ChecklistProvider checklistProvider;
  final SavedDocumentsProvider savedProvider;
  final HistoryProvider historyProvider;
  final ProfileProvider profileProvider;
  final SettingsProvider settingsProvider;

  Future<void> _openEditProfileDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _EditProfileDialog(
        initial: profileProvider.profile,
        onSave: ({
          required String name,
          required String email,
          required String role,
          required String region,
        }) async {
          await profileProvider.updateProfile(
            name: name,
            email: email,
            role: role,
            region: region,
          );
          if (!context.mounted) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(context.l10n.text('msg_profile_saved'))),
            );
        },
      ),
    );
  }

  Future<void> _resetProfile(BuildContext context) async {
    await profileProvider.resetProfile();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(context.l10n.text('msg_profile_reset'))),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final combined = Listenable.merge([
      profileProvider,
      savedProvider,
      historyProvider,
      checklistProvider,
    ]);

    return ListenableBuilder(
      listenable: combined,
      builder: (context, _) {
        final profile = profileProvider.profile;
        final recentActivity = historyProvider.entries.take(3).toList();
        final checklistPct = (checklistProvider.overallProgress * 100).round();

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingLg),
            child: ResponsiveContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Profile Header Card
                  SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusLg,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                profile.initials,
                                style: textTheme.headlineSmall?.copyWith(
                                  color: theme.colorScheme.onPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppConstants.spacingMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile.displayName,
                                    style: textTheme.headlineSmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    profile.displayEmail,
                                    style: textTheme.bodyMedium,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: AppConstants.spacingSm),
                                  Wrap(
                                    spacing: AppConstants.spacingSm,
                                    runSpacing: AppConstants.spacingXs,
                                    children: [
                                      StatusBadge(
                                        label: profile.role,
                                        tone: AppTone.primary,
                                        icon: Icons.badge_outlined,
                                      ),
                                      if (profile.region.isNotEmpty)
                                        StatusBadge(
                                          label: profile.region,
                                          tone: AppTone.info,
                                          icon: Icons.location_on_outlined,
                                        ),
                                      StatusBadge(
                                        label: context.l10n.text(
                                          'profile_offline_ready',
                                        ),
                                        tone: AppTone.success,
                                        icon: Icons.verified_user_outlined,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spacingMd),
                        Wrap(
                          spacing: AppConstants.spacingSm,
                          runSpacing: AppConstants.spacingSm,
                          children: [
                            FilledButton.icon(
                              onPressed: () => _openEditProfileDialog(context),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: Text(
                                context.l10n.text('btn_edit_profile'),
                              ),
                            ),
                            if (profile.isConfigured)
                              OutlinedButton.icon(
                                onPressed: () => _resetProfile(context),
                                icon: const Icon(Icons.refresh_rounded, size: 18),
                                label: Text(context.l10n.text('btn_reset')),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingLg),
                  // Application Usage Statistics
                  SectionHeader(
                    title: context.l10n.text('profile_stats_title'),
                    subtitle: context.l10n.text('profile_stats_sub'),
                  ),
                  const SizedBox(height: AppConstants.spacingSm),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns =
                          constraints.maxWidth >= AppBreakpoints.mediumMin
                              ? 4
                              : 2;
                      final stats = [
                        (
                          icon: Icons.bookmark_rounded,
                          tone: AppTone.primary,
                          value: '${savedProvider.entries.length}',
                          label: 'Saved Items',
                        ),
                        (
                          icon: Icons.history_rounded,
                          tone: AppTone.info,
                          value: '${historyProvider.entries.length}',
                          label: 'Activity Events',
                        ),
                        (
                          icon: Icons.checklist_rounded,
                          tone: AppTone.success,
                          value: '$checklistPct%',
                          label: 'Checklist Ready',
                        ),
                        (
                          icon: Icons.folder_outlined,
                          tone: AppTone.warning,
                          value: '${savedProvider.folders.length}',
                          label: 'Folders',
                        ),
                      ];

                      final rows = <Widget>[];
                      for (var i = 0; i < stats.length; i += columns) {
                        final slice = stats.sublist(
                          i,
                          (i + columns).clamp(0, stats.length),
                        );
                        rows.add(
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var col = 0; col < columns; col++) ...[
                                  if (col > 0)
                                    const SizedBox(
                                      width: AppConstants.spacingSm,
                                    ),
                                  Expanded(
                                    child: col < slice.length
                                        ? _StatCard(
                                            icon: slice[col].icon,
                                            tone: slice[col].tone,
                                            value: slice[col].value,
                                            label: slice[col].label,
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                        if (i + columns < stats.length) {
                          rows.add(
                            const SizedBox(height: AppConstants.spacingSm),
                          );
                        }
                      }

                      return Column(children: rows);
                    },
                  ),
                  const SizedBox(height: AppConstants.spacingLg),
                  // Saved Activity Summary
                  SectionHeader(
                    title: context.l10n.text('profile_activity_title'),
                    subtitle: context.l10n.text('profile_activity_sub'),
                    trailing: TextButton.icon(
                      onPressed: () => navigationProvider
                          .selectDestination(AppDestination.history),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: Text(context.l10n.text('profile_view_history')),
                    ),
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
                            for (final type in ActivityType.values)
                              StatusBadge(
                                label:
                                    '${type.label}: ${historyProvider.filter(type: type).length}',
                                tone: AppTone.secondary,
                              ),
                          ],
                        ),
                        if (recentActivity.isEmpty) ...[
                          const SizedBox(height: AppConstants.spacingMd),
                          Text(
                            'No recent activity yet. View a document, run a search, or generate a filename to see activity here.',
                            style: textTheme.bodySmall,
                          ),
                        ] else ...[
                          const SizedBox(height: AppConstants.spacingMd),
                          const Divider(),
                          for (var i = 0; i < recentActivity.length; i++) ...[
                            if (i > 0) const Divider(),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: IconTile(
                                icon: switch (recentActivity[i].type) {
                                  ActivityType.viewedDocument =>
                                    Icons.visibility_outlined,
                                  ActivityType.search => Icons.search_rounded,
                                  ActivityType.generatedFilename =>
                                    Icons.drive_file_rename_outline_rounded,
                                  ActivityType.completedChecklist =>
                                    Icons.task_alt_rounded,
                                },
                                tone: AppTone.info,
                                size: 36,
                                iconSize: 18,
                              ),
                              title: Text(
                                recentActivity[i].title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                recentActivity[i].detail,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingLg),
                  SectionHeader(
                    title: context.l10n.text('profile_appearance_title'),
                    subtitle: context.l10n.text('profile_appearance_sub'),
                  ),
                  const SizedBox(height: AppConstants.spacingSm),
                  SurfaceCard(
                    padding: const EdgeInsets.all(AppConstants.spacingMd),
                    child: ListenableBuilder(
                      listenable: themeProvider,
                      builder: (context, _) {
                        return SegmentedButton<ThemeMode>(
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
                              label: Text(context.l10n.text('theme_light')),
                              icon: const Icon(
                                Icons.light_mode_outlined,
                                size: 18,
                              ),
                            ),
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text(context.l10n.text('theme_system')),
                              icon: const Icon(
                                Icons.brightness_auto_outlined,
                                size: 18,
                              ),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text(context.l10n.text('theme_dark')),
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
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingLg),
                  SectionHeader(
                    title: context.l10n.text('profile_quick_nav'),
                    subtitle: context.l10n.text('profile_quick_nav_sub'),
                  ),
                  const SizedBox(height: AppConstants.spacingSm),
                  SurfaceCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const IconTile(
                            icon: Icons.settings_outlined,
                            tone: AppTone.primary,
                            size: 40,
                            iconSize: AppConstants.iconSm,
                          ),
                          title: Text(
                            context.l10n.text('profile_app_settings'),
                          ),
                          subtitle: Text(
                            context.l10n.text('profile_app_settings_sub'),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => SettingsScreen(
                                  settingsProvider: settingsProvider,
                                  themeProvider: themeProvider,
                                  historyProvider: historyProvider,
                                ),
                              ),
                            );
                          },
                        ),
                        const Divider(),
                        ListTile(
                          leading: const IconTile(
                            icon: Icons.bookmark_outline_rounded,
                            size: 40,
                            iconSize: AppConstants.iconSm,
                          ),
                          title: const Text('Saved Documents'),
                          subtitle: const Text('Access bookmarked files'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => navigationProvider
                              .selectDestination(AppDestination.saved),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const IconTile(
                            icon: Icons.settings_outlined,
                            tone: AppTone.primary,
                            size: 40,
                            iconSize: AppConstants.iconSm,
                          ),
                          title: const Text('Application Settings'),
                          subtitle: const Text(
                            'Theme, language, font size, notifications & privacy',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => SettingsScreen(
                                  settingsProvider: settingsProvider,
                                  themeProvider: themeProvider,
                                  historyProvider: historyProvider,
                                ),
                              ),
                            );
                          },
                        ),
                        const Divider(),
                        ListTile(
                          leading: const IconTile(
                            icon: Icons.history_rounded,
                            tone: AppTone.info,
                            size: 40,
                            iconSize: AppConstants.iconSm,
                          ),
                          title: const Text('History'),
                          subtitle: const Text('Review recent document activity'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => navigationProvider
                              .selectDestination(AppDestination.history),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const IconTile(
                            icon: Icons.settings_outlined,
                            tone: AppTone.primary,
                            size: 40,
                            iconSize: AppConstants.iconSm,
                          ),
                          title: const Text('Application Settings'),
                          subtitle: const Text(
                            'Theme, language, font size, notifications & privacy',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => SettingsScreen(
                                  settingsProvider: settingsProvider,
                                  themeProvider: themeProvider,
                                  historyProvider: historyProvider,
                                ),
                              ),
                            );
                          },
                        ),
                        const Divider(),
                        ListTile(
                          leading: const IconTile(
                            icon: Icons.checklist_rounded,
                            tone: AppTone.success,
                            size: 40,
                            iconSize: AppConstants.iconSm,
                          ),
                          title: const Text('Document Checklists'),
                          subtitle: const Text(
                            'Create checklists & track progress offline',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ChecklistsScreen(
                                  checklistProvider: checklistProvider,
                                ),
                              ),
                            );
                          },
                        ),
                        const Divider(),
                        ListTile(
                          leading: const IconTile(
                            icon: Icons.settings_outlined,
                            tone: AppTone.primary,
                            size: 40,
                            iconSize: AppConstants.iconSm,
                          ),
                          title: const Text('Application Settings'),
                          subtitle: const Text(
                            'Theme, language, font size, notifications & privacy',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => SettingsScreen(
                                  settingsProvider: settingsProvider,
                                  themeProvider: themeProvider,
                                  historyProvider: historyProvider,
                                ),
                              ),
                            );
                          },
                        ),
                        const Divider(),
                        ListTile(
                          leading: const IconTile(
                            icon: Icons.drive_file_rename_outline_rounded,
                            tone: AppTone.primary,
                            size: 40,
                            iconSize: AppConstants.iconSm,
                          ),
                          title: const Text('Document Naming Helper'),
                          subtitle: const Text(
                            'Generate clean, organized filenames',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => DocumentNamingHelperScreen(
                                  historyProvider: historyProvider,
                                ),
                              ),
                            );
                          },
                        ),
                        const Divider(),
                        ListTile(
                          leading: const IconTile(
                            icon: Icons.settings_outlined,
                            tone: AppTone.primary,
                            size: 40,
                            iconSize: AppConstants.iconSm,
                          ),
                          title: const Text('Application Settings'),
                          subtitle: const Text(
                            'Theme, language, font size, notifications & privacy',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => SettingsScreen(
                                  settingsProvider: settingsProvider,
                                  themeProvider: themeProvider,
                                  historyProvider: historyProvider,
                                ),
                              ),
                            );
                          },
                        ),
                        const Divider(),
                        ListTile(
                          leading: const IconTile(
                            icon: Icons.compare_arrows_rounded,
                            tone: AppTone.secondary,
                            size: 40,
                            iconSize: AppConstants.iconSm,
                          ),
                          title: const Text('Compare Documents'),
                          subtitle: const Text(
                            'Side-by-side table of official records',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const DocumentComparisonScreen(),
                              ),
                            );
                          },
                        ),
                        const Divider(),
                        ListTile(
                          leading: const IconTile(
                            icon: Icons.settings_outlined,
                            tone: AppTone.primary,
                            size: 40,
                            iconSize: AppConstants.iconSm,
                          ),
                          title: const Text('Application Settings'),
                          subtitle: const Text(
                            'Theme, language, font size, notifications & privacy',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => SettingsScreen(
                                  settingsProvider: settingsProvider,
                                  themeProvider: themeProvider,
                                  historyProvider: historyProvider,
                                ),
                              ),
                            );
                          },
                        ),
                        const Divider(),
                        ListTile(
                          leading: const IconTile(
                            icon: Icons.folder_copy_outlined,
                            tone: AppTone.warning,
                            size: 40,
                            iconSize: AppConstants.iconSm,
                          ),
                          title: const Text('Document Categories'),
                          subtitle: const Text(
                            'Identity, Education, Financial & more',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => DocumentCategoriesScreen(
                                  savedProvider: savedProvider,
                                  historyProvider: historyProvider,
                                ),
                              ),
                            );
                          },
                        ),
                        const Divider(),
                        ListTile(
                          leading: const IconTile(
                            icon: Icons.settings_outlined,
                            tone: AppTone.primary,
                            size: 40,
                            iconSize: AppConstants.iconSm,
                          ),
                          title: const Text('Application Settings'),
                          subtitle: const Text(
                            'Theme, language, font size, notifications & privacy',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => SettingsScreen(
                                  settingsProvider: settingsProvider,
                                  themeProvider: themeProvider,
                                  historyProvider: historyProvider,
                                ),
                              ),
                            );
                          },
                        ),
                        const Divider(),
                        ListTile(
                          leading: const IconTile(
                            icon: Icons.explore_outlined,
                            tone: AppTone.secondary,
                            size: 40,
                            iconSize: AppConstants.iconSm,
                          ),
                          title: const Text('Explore Services'),
                          subtitle: const Text('Discover document categories'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => navigationProvider
                              .selectDestination(AppDestination.explore),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingLg),
                  SurfaceCard(
                    padding: const EdgeInsets.all(AppConstants.spacingMd),
                    child: Row(
                      children: [
                        const IconTile(
                          icon: Icons.info_outline_rounded,
                          tone: AppTone.info,
                          size: 40,
                          iconSize: AppConstants.iconSm,
                        ),
                        const SizedBox(width: AppConstants.spacingMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppConstants.appName,
                                style: textTheme.titleSmall,
                              ),
                              Text(
                                'Version ${AppConstants.appVersion}  •  ${AppConstants.appTagline}',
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
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.tone,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final AppTone tone;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SurfaceCard(
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(
            icon: icon,
            tone: tone,
            size: 38,
            iconSize: AppConstants.iconSm,
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Text(value, style: textTheme.headlineSmall),
          const SizedBox(height: 2),
          Text(
            label,
            style: textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({
    required this.initial,
    required this.onSave,
  });

  final UserProfile initial;
  final Future<void> Function({
    required String name,
    required String email,
    required String role,
    required String region,
  }) onSave;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _regionController;
  late String _selectedRole;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial.name);
    _emailController = TextEditingController(text: widget.initial.email);
    _regionController = TextEditingController(text: widget.initial.region);
    _selectedRole =
        ProfileProvider.roleOptions.contains(widget.initial.role)
            ? widget.initial.role
            : 'Citizen';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _regionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop();
    await widget.onSave(
      name: _nameController.text,
      email: _emailController.text,
      role: _selectedRole,
      region: _regionController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profile'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                validator: ProfileProvider.validateName,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'e.g. Arjun Kumar',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: ProfileProvider.validateEmail,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'e.g. arjun@example.com',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              TextFormField(
                controller: _regionController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'State / Region (optional)',
                  hintText: 'e.g. Kerala, Bengaluru',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              Text('Profile Role', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: AppConstants.spacingXs),
              Wrap(
                spacing: AppConstants.spacingXs,
                runSpacing: AppConstants.spacingXs,
                children: [
                  for (final role in ProfileProvider.roleOptions)
                    ChoiceChip(
                      label: Text(role),
                      selected: _selectedRole == role,
                      onSelected: (_) => setState(() => _selectedRole = role),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Save Profile'),
        ),
      ],
    );
  }
}
