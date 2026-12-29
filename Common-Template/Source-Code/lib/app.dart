import 'package:material_ui/material_ui.dart';

import 'constants/constants.dart';
import 'providers/providers.dart';
import 'screens/screens.dart';

/// Root widget configuring Material 3 themes, routes, and top-level state.
class FileviaApp extends StatefulWidget {
  const FileviaApp({
    super.key,
    this.themeProvider,
    this.navigationProvider,
    this.searchProvider,
    this.checklistProvider,
    this.savedProvider,
  });

  final ThemeProvider? themeProvider;
  final NavigationProvider? navigationProvider;
  final SearchProvider? searchProvider;
  final ChecklistProvider? checklistProvider;
  final SavedDocumentsProvider? savedProvider;

  @override
  State<FileviaApp> createState() => _FileviaAppState();
}

class _FileviaAppState extends State<FileviaApp> {
  late final ThemeProvider _themeProvider;
  late final NavigationProvider _navigationProvider;
  late final SearchProvider _searchProvider;
  late final ChecklistProvider _checklistProvider;
  late final SavedDocumentsProvider _savedProvider;
  late final bool _ownsThemeProvider;
  late final bool _ownsNavigationProvider;
  late final bool _ownsSearchProvider;
  late final bool _ownsChecklistProvider;
  late final bool _ownsSavedProvider;

  @override
  void initState() {
    super.initState();
    _ownsThemeProvider = widget.themeProvider == null;
    _themeProvider = widget.themeProvider ?? ThemeProvider();
    _ownsNavigationProvider = widget.navigationProvider == null;
    _navigationProvider = widget.navigationProvider ?? NavigationProvider();
    _ownsSearchProvider = widget.searchProvider == null;
    _searchProvider = widget.searchProvider ?? SearchProvider();
    _ownsChecklistProvider = widget.checklistProvider == null;
    _checklistProvider = widget.checklistProvider ?? ChecklistProvider();
    if (!_checklistProvider.isLoaded) {
      _checklistProvider.loadChecklists();
    }
    _ownsSavedProvider = widget.savedProvider == null;
    _savedProvider = widget.savedProvider ?? SavedDocumentsProvider();
    if (!_savedProvider.isLoaded) {
      _savedProvider.load();
    }
  }

  @override
  void dispose() {
    if (_ownsThemeProvider) {
      _themeProvider.dispose();
    }
    if (_ownsNavigationProvider) {
      _navigationProvider.dispose();
    }
    if (_ownsSearchProvider) {
      _searchProvider.dispose();
    }
    if (_ownsChecklistProvider) {
      _checklistProvider.dispose();
    }
    if (_ownsSavedProvider) {
      _savedProvider.dispose();
    }
    super.dispose();
  }

  Widget _buildShellFor(AppDestination destination) {
    _navigationProvider.selectDestination(destination);
    return MainShellScreen(
      themeProvider: _themeProvider,
      navigationProvider: _navigationProvider,
      searchProvider: _searchProvider,
      checklistProvider: _checklistProvider,
      savedProvider: _savedProvider,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _themeProvider,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _themeProvider.themeMode,
          initialRoute: AppRoutes.home,
          routes: {
            AppRoutes.home: (_) => MainShellScreen(
                  themeProvider: _themeProvider,
                  navigationProvider: _navigationProvider,
                  searchProvider: _searchProvider,
                  checklistProvider: _checklistProvider,
                  savedProvider: _savedProvider,
                ),
            AppRoutes.explore: (_) => _buildShellFor(AppDestination.explore),
            AppRoutes.saved: (_) => _buildShellFor(AppDestination.saved),
            AppRoutes.history: (_) => _buildShellFor(AppDestination.history),
            AppRoutes.profile: (_) => _buildShellFor(AppDestination.profile),
            AppRoutes.documentCategories: (_) => DocumentCategoriesScreen(
                  savedProvider: _savedProvider,
                ),
            AppRoutes.search: (_) => SearchScreen(
                  searchProvider: _searchProvider,
                  savedProvider: _savedProvider,
                ),
            AppRoutes.namingHelper: (_) => const DocumentNamingHelperScreen(),
            AppRoutes.compareDocuments: (_) => const DocumentComparisonScreen(),
            AppRoutes.checklists: (_) => ChecklistsScreen(
                  checklistProvider: _checklistProvider,
                ),
          },
        );
      },
    );
  }
}
