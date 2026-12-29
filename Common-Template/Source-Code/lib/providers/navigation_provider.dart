import 'package:material_ui/material_ui.dart';

/// Top-level bottom navigation destinations for Filevia.
enum AppDestination {
  home(
    label: 'Home',
    pageTitle: 'Filevia',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
  ),
  explore(
    label: 'Explore',
    pageTitle: 'Explore',
    icon: Icons.explore_outlined,
    selectedIcon: Icons.explore_rounded,
  ),
  saved(
    label: 'Saved',
    pageTitle: 'Saved Documents',
    icon: Icons.bookmark_outline_rounded,
    selectedIcon: Icons.bookmark_rounded,
  ),
  history(
    label: 'History',
    pageTitle: 'History',
    icon: Icons.history_rounded,
    selectedIcon: Icons.history_rounded,
  ),
  profile(
    label: 'Profile',
    pageTitle: 'Profile',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
  );

  const AppDestination({
    required this.label,
    required this.pageTitle,
    required this.icon,
    required this.selectedIcon,
  });

  /// Short label shown in the bottom navigation bar.
  final String label;

  /// Full title shown in the app bar and accessibility tooltip.
  final String pageTitle;

  final IconData icon;
  final IconData selectedIcon;
}

/// Manages the active top-level navigation destination for Filevia.
class NavigationProvider extends ChangeNotifier {
  NavigationProvider({AppDestination initialDestination = AppDestination.home})
      : _currentIndex = initialDestination.index;

  int _currentIndex;

  int get currentIndex => _currentIndex;

  AppDestination get currentDestination => AppDestination.values[_currentIndex];

  void selectIndex(int index) {
    if (index < 0 || index >= AppDestination.values.length) return;
    if (_currentIndex == index) return;
    _currentIndex = index;
    notifyListeners();
  }

  void selectDestination(AppDestination destination) {
    selectIndex(destination.index);
  }
}
