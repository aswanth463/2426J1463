import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';
import 'checklists_screen.dart';
import 'document_categories_screen.dart';
import 'document_comparison_screen.dart';
import 'document_naming_helper_screen.dart';

/// Displays local profile details, appearance preferences, and quick links.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.themeProvider,
    required this.navigationProvider,
    required this.checklistProvider,
    required this.savedProvider,
    required this.historyProvider,
  });

  final ThemeProvider themeProvider;
  final NavigationProvider navigationProvider;
  final ChecklistProvider checklistProvider;
  final SavedDocumentsProvider savedProvider;
  final HistoryProvider historyProvider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingLg),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SurfaceCard(
                child: Row(
                  children: [
                    const IconTile(
                      icon: Icons.person_outline_rounded,
                      size: 64,
                      iconSize: AppConstants.iconLg,
                    ),
                    const SizedBox(width: AppConstants.spacingMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Local Profile', style: textTheme.headlineSmall),
                          const SizedBox(height: AppConstants.spacingXs),
                          Text(
                            'Offline-first workspace — no account sign-in required.',
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppConstants.spacingSm),
                          const StatusBadge(
                            label: 'Offline Ready',
                            tone: AppTone.success,
                            icon: Icons.verified_user_outlined,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              const SectionHeader(
                title: 'Appearance',
                subtitle: 'Choose your preferred light, dark, or system theme.',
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
                          EdgeInsets.symmetric(horizontal: AppConstants.spacingSm),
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
                          icon: Icon(Icons.brightness_auto_outlined, size: 18),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                          icon: Icon(Icons.dark_mode_outlined, size: 18),
                        ),
                      ],
                      selected: {themeProvider.themeMode},
                      onSelectionChanged: (selection) {
                        themeProvider.setThemeMode(selection.first);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              const SectionHeader(
                title: 'Quick Navigation',
                subtitle: 'Jump directly to your vault sections.',
              ),
              const SizedBox(height: AppConstants.spacingSm),
              SurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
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
                          Text(AppConstants.appName, style: textTheme.titleSmall),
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
  }
}
