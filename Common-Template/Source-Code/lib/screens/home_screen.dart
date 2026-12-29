import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';

/// Initial landing screen for Filevia.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.themeProvider});

  final ThemeProvider themeProvider;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () => themeProvider.toggleBrightness(brightness),
          ),
        ],
      ),
      body: const EmptyStateView(
        icon: Icons.folder_open_rounded,
        title: 'Welcome to Filevia',
        message:
            'Your project architecture is ready. Add file sources, services, and feature screens to get started.',
      ),
    );
  }
}
