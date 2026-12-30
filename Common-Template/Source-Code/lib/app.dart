import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'constants/constants.dart';
import 'providers/providers.dart';
import 'screens/screens.dart';
import 'services/services.dart';

/// Root widget configuring Material 3 themes, routes, and top-level state.
class FileviaApp extends StatefulWidget {
  const FileviaApp({
    super.key,
    this.themeProvider,
    this.navigationProvider,
    this.searchProvider,
    this.checklistProvider,
    this.savedProvider,
    this.historyProvider,
    this.profileProvider,
    this.settingsProvider,
    this.notificationProvider,
    this.notificationService,
  });

  final ThemeProvider? themeProvider;
  final NavigationProvider? navigationProvider;
  final SearchProvider? searchProvider;
  final ChecklistProvider? checklistProvider;
  final SavedDocumentsProvider? savedProvider;
  final HistoryProvider? historyProvider;
  final ProfileProvider? profileProvider;
  final SettingsProvider? settingsProvider;
  final NotificationProvider? notificationProvider;
  final NotificationService? notificationService;

  @override
  State<FileviaApp> createState() => _FileviaAppState();
}

class _FileviaAppState extends State<FileviaApp> {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  late final ThemeProvider _themeProvider;
  late final NavigationProvider _navigationProvider;
  late final SearchProvider _searchProvider;
  late final ChecklistProvider _checklistProvider;
  late final SavedDocumentsProvider _savedProvider;
  late final HistoryProvider _historyProvider;
  late final ProfileProvider _profileProvider;
  late final SettingsProvider _settingsProvider;
  late final NotificationProvider _notificationProvider;
  late final bool _ownsNotificationProvider;
  late final bool _ownsThemeProvider;
  late final bool _ownsNavigationProvider;
  late final bool _ownsSearchProvider;
  late final bool _ownsChecklistProvider;
  late final bool _ownsSavedProvider;
  late final bool _ownsHistoryProvider;
  late final bool _ownsProfileProvider;
  late final bool _ownsSettingsProvider;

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
    _ownsHistoryProvider = widget.historyProvider == null;
    _historyProvider = widget.historyProvider ?? HistoryProvider();
    _ownsProfileProvider = widget.profileProvider == null;
    _profileProvider = widget.profileProvider ?? ProfileProvider();
    _ownsSettingsProvider = widget.settingsProvider == null;
    _settingsProvider = widget.settingsProvider ?? SettingsProvider();
    _checklistProvider.onChecklistCompleted = (checklist) {
      _historyProvider.recordCompletedChecklist(
        checklistId: checklist.id,
        title: checklist.title,
        itemCount: checklist.totalCount,
      );
    };
    if (!_checklistProvider.isLoaded) {
      _checklistProvider.loadChecklists();
    }
    _ownsSavedProvider = widget.savedProvider == null;
    _savedProvider = widget.savedProvider ?? SavedDocumentsProvider();
    if (!_savedProvider.isLoaded) {
      _savedProvider.load();
    }
    if (!_historyProvider.isLoaded) {
      _historyProvider.load();
    }
    if (!_profileProvider.isLoaded) {
      _profileProvider.load();
    }
    const GuidanceStorageService().warmCache();
    _ownsNotificationProvider = widget.notificationProvider == null;
    final notificationService = widget.notificationService ??
        LocalNotificationService(
          onNotificationTap: (_) =>
              navigatorKey.currentState?.pushNamed(AppRoutes.notifications),
        );
    _notificationProvider = widget.notificationProvider ??
        NotificationProvider(
          settingsProvider: _settingsProvider,
          checklistProvider: _checklistProvider,
          notificationService: notificationService,
        );
    _initSettings();
  }

  Future<void> _initSettings() async {
    if (!_settingsProvider.isLoaded) {
      await _settingsProvider.load();
    }
    if (!mounted) return;
    if (widget.themeProvider == null) {
      _themeProvider.setThemeMode(_settingsProvider.settings.themeMode);
    }
    _historyProvider.trackingEnabled =
        _settingsProvider.settings.saveActivityHistory;
    if (!_notificationProvider.isLoaded) {
      await _notificationProvider.load();
    }
  }

  @override
  void dispose() {
    if (_ownsNotificationProvider) {
      _notificationProvider.dispose();
    }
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
    if (_ownsHistoryProvider) {
      _historyProvider.dispose();
    }
    if (_ownsProfileProvider) {
      _profileProvider.dispose();
    }
    if (_ownsSettingsProvider) {
      _settingsProvider.dispose();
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
      historyProvider: _historyProvider,
      profileProvider: _profileProvider,
      settingsProvider: _settingsProvider,
      notificationProvider: _notificationProvider,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_themeProvider, _settingsProvider]),
      builder: (context, _) {
        final settings = _settingsProvider.settings;
        final fontScale = settings.fontSize.scale;

        return MaterialApp(
          navigatorKey: navigatorKey,
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          locale: settings.language.locale,
          supportedLocales: const [
            Locale('en'),
            Locale('ta'),
            Locale('hi'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _themeProvider.themeMode,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return AppLocalizationsScope(
              language: settings.language,
              child: MediaQuery(
                data: media.copyWith(textScaler: TextScaler.linear(fontScale)),
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          initialRoute: AppRoutes.home,
          routes: {
            AppRoutes.home: (_) => MainShellScreen(
                  themeProvider: _themeProvider,
                  navigationProvider: _navigationProvider,
                  searchProvider: _searchProvider,
                  checklistProvider: _checklistProvider,
                  savedProvider: _savedProvider,
                  historyProvider: _historyProvider,
                  profileProvider: _profileProvider,
                  settingsProvider: _settingsProvider,
                  notificationProvider: _notificationProvider,
                ),
            AppRoutes.explore: (_) => _buildShellFor(AppDestination.explore),
            AppRoutes.saved: (_) => _buildShellFor(AppDestination.saved),
            AppRoutes.history: (_) => _buildShellFor(AppDestination.history),
            AppRoutes.profile: (_) => _buildShellFor(AppDestination.profile),
            AppRoutes.documentCategories: (_) => DocumentCategoriesScreen(
                  savedProvider: _savedProvider,
                  historyProvider: _historyProvider,
                ),
            AppRoutes.search: (_) => SearchScreen(
                  searchProvider: _searchProvider,
                  savedProvider: _savedProvider,
                  historyProvider: _historyProvider,
                ),
            AppRoutes.namingHelper: (_) => DocumentNamingHelperScreen(
                  historyProvider: _historyProvider,
                ),
            AppRoutes.compareDocuments: (_) => const DocumentComparisonScreen(),
            AppRoutes.checklists: (_) => ChecklistsScreen(
                  checklistProvider: _checklistProvider,
                ),
            AppRoutes.settings: (_) => SettingsScreen(
                  settingsProvider: _settingsProvider,
                  themeProvider: _themeProvider,
                  historyProvider: _historyProvider,
                ),
            AppRoutes.notifications: (_) => NotificationsScreen(
                  notificationProvider: _notificationProvider,
                ),
          },
        );
      },
    );
  }
}
