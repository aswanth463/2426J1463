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
  });

  final ThemeProvider? themeProvider;
  final NavigationProvider? navigationProvider;
  final SearchProvider? searchProvider;

  @override
  State<FileviaApp> createState() => _FileviaAppState();
}

class _FileviaAppState extends State<FileviaApp> {
  late final ThemeProvider _themeProvider;
  late final NavigationProvider _navigationProvider;
  late final SearchProvider _searchProvider;
  late final bool _ownsThemeProvider;
  late final bool _ownsNavigationProvider;
  late final bool _ownsSearchProvider;

  @override
  void initState() {
    super.initState();
    _ownsThemeProvider = widget.themeProvider == null;
    _themeProvider = widget.themeProvider ?? ThemeProvider();
    _ownsNavigationProvider = widget.navigationProvider == null;
    _navigationProvider = widget.navigationProvider ?? NavigationProvider();
    _ownsSearchProvider = widget.searchProvider == null;
    _searchProvider = widget.searchProvider ?? SearchProvider();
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
    super.dispose();
  }

  Widget _buildShellFor(AppDestination destination) {
    _navigationProvider.selectDestination(destination);
    return MainShellScreen(
      themeProvider: _themeProvider,
      navigationProvider: _navigationProvider,
      searchProvider: _searchProvider,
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
                ),
            AppRoutes.explore: (_) => _buildShellFor(AppDestination.explore),
            AppRoutes.saved: (_) => _buildShellFor(AppDestination.saved),
            AppRoutes.history: (_) => _buildShellFor(AppDestination.history),
            AppRoutes.profile: (_) => _buildShellFor(AppDestination.profile),
            AppRoutes.documentCategories: (_) =>
                const DocumentCategoriesScreen(),
            AppRoutes.search: (_) => SearchScreen(
                  searchProvider: _searchProvider,
                ),
            AppRoutes.namingHelper: (_) => const DocumentNamingHelperScreen(),
            AppRoutes.compareDocuments: (_) => const DocumentComparisonScreen(),
          },
        );
      },
    );
  }
}
