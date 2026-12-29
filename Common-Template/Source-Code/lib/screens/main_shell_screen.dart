import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../providers/providers.dart';
import 'explore_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'saved_documents_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

/// Top-level application shell hosting all five Filevia destinations with a
/// Material 3 bottom navigation bar and preserved per-tab state.
class MainShellScreen extends StatelessWidget {
  const MainShellScreen({
    super.key,
    required this.themeProvider,
    required this.navigationProvider,
    required this.searchProvider,
    required this.checklistProvider,
    required this.savedProvider,
    required this.historyProvider,
    required this.profileProvider,
    required this.settingsProvider,
  });

  final ThemeProvider themeProvider;
  final NavigationProvider navigationProvider;
  final SearchProvider searchProvider;
  final ChecklistProvider checklistProvider;
  final SavedDocumentsProvider savedProvider;
  final HistoryProvider historyProvider;
  final ProfileProvider profileProvider;
  final SettingsProvider settingsProvider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: navigationProvider,
      builder: (context, _) {
        final destination = navigationProvider.currentDestination;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: AppConstants.spacingMd,
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.verified_user_outlined,
                    size: AppConstants.iconSm,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingSm),
                Flexible(
                  child: Text(
                    destination.pageTitle,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Search documents',
                icon: const Icon(Icons.search_rounded),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SearchScreen(
                        searchProvider: searchProvider,
                        savedProvider: savedProvider,
                        historyProvider: historyProvider,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip:
                    isDark ? 'Switch to light theme' : 'Switch to dark theme',
                icon: Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                ),
                onPressed: () {
                  themeProvider.toggleBrightness(theme.brightness);
                  settingsProvider.setThemeMode(themeProvider.themeMode);
                },
              ),
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () {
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
              const SizedBox(width: AppConstants.spacingXs),
            ],
          ),
          body: IndexedStack(
            index: navigationProvider.currentIndex,
            children: [
              HomeScreen(
                themeProvider: themeProvider,
                navigationProvider: navigationProvider,
                searchProvider: searchProvider,
                checklistProvider: checklistProvider,
                savedProvider: savedProvider,
                historyProvider: historyProvider,
              ),
              ExploreScreen(
                navigationProvider: navigationProvider,
                savedProvider: savedProvider,
                historyProvider: historyProvider,
              ),
              SavedDocumentsScreen(savedProvider: savedProvider),
              HistoryScreen(
                historyProvider: historyProvider,
                savedProvider: savedProvider,
                searchProvider: searchProvider,
                checklistProvider: checklistProvider,
              ),
              ProfileScreen(
                themeProvider: themeProvider,
                navigationProvider: navigationProvider,
                checklistProvider: checklistProvider,
                savedProvider: savedProvider,
                historyProvider: historyProvider,
                profileProvider: profileProvider,
                settingsProvider: settingsProvider,
              ),
            ],
          ),
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: theme.colorScheme.outline, width: 1),
              ),
            ),
            child: NavigationBar(
              selectedIndex: navigationProvider.currentIndex,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: navigationProvider.selectIndex,
              destinations: [
                for (final item in AppDestination.values)
                  NavigationDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.selectedIcon),
                    label: item.label,
                    tooltip: item.pageTitle,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
