import 'package:material_ui/material_ui.dart';

import 'constants/constants.dart';
import 'providers/providers.dart';
import 'screens/screens.dart';

/// Root widget configuring Material 3 themes, routes, and top-level state.
class FileviaApp extends StatefulWidget {
  const FileviaApp({super.key, this.themeProvider});

  final ThemeProvider? themeProvider;

  @override
  State<FileviaApp> createState() => _FileviaAppState();
}

class _FileviaAppState extends State<FileviaApp> {
  late final ThemeProvider _themeProvider;
  late final bool _ownsProvider;

  @override
  void initState() {
    super.initState();
    _ownsProvider = widget.themeProvider == null;
    _themeProvider = widget.themeProvider ?? ThemeProvider();
  }

  @override
  void dispose() {
    if (_ownsProvider) {
      _themeProvider.dispose();
    }
    super.dispose();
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
            AppRoutes.home: (_) => HomeScreen(themeProvider: _themeProvider),
          },
        );
      },
    );
  }
}
