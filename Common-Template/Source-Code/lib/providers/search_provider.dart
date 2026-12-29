import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/services.dart';

/// Holds live document search query, category filter, and session-scoped
/// recent searches for Filevia's offline search system.
class SearchProvider extends ChangeNotifier {
  static const int maxRecentSearches = 8;

  String _query = '';
  String _selectedCategory = 'All';
  final List<String> _recentSearches = [];

  String get query => _query;

  String get selectedCategory => _selectedCategory;

  List<String> get recentSearches => List.unmodifiable(_recentSearches);

  List<SearchResultItem> get results => DocumentSearchService.search(
        query: _query,
        category: _selectedCategory,
      );

  List<String> get suggestions => DocumentSearchService.suggestionsFor(_query);

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  /// Applies [value] as the active query and records it in recent searches.
  void submitQuery(String value) {
    final trimmed = value.trim();
    _query = trimmed;
    if (trimmed.isNotEmpty) {
      _recentSearches.removeWhere(
        (existing) => existing.toLowerCase() == trimmed.toLowerCase(),
      );
      _recentSearches.insert(0, trimmed);
      if (_recentSearches.length > maxRecentSearches) {
        _recentSearches.removeLast();
      }
    }
    notifyListeners();
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void clearQuery() {
    if (_query.isEmpty) return;
    _query = '';
    notifyListeners();
  }

  void resetFilters() {
    _query = '';
    _selectedCategory = 'All';
    notifyListeners();
  }

  void removeRecentSearch(String term) {
    _recentSearches.remove(term);
    notifyListeners();
  }

  void clearRecentSearches() {
    if (_recentSearches.isEmpty) return;
    _recentSearches.clear();
    notifyListeners();
  }
}
