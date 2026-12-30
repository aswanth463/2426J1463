import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import 'category_document_detail_screen.dart';
import 'government_service_detail_screen.dart';

/// Full-featured offline document search screen supporting lookup by name,
/// category, and keywords, with live suggestions, recent searches, clear
/// button, category filter chips, and a helpful no-results view.
class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.searchProvider,
    this.savedProvider,
    this.historyProvider,
    this.initialQuery,
  });

  final SearchProvider searchProvider;
  final SavedDocumentsProvider? savedProvider;
  final HistoryProvider? historyProvider;
  final String? initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    final startQuery = widget.initialQuery?.trim();
    if (startQuery != null && startQuery.isNotEmpty) {
      widget.searchProvider.submitQuery(startQuery);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.historyProvider?.recordSearch(startQuery);
      });
    }
    _controller = TextEditingController(text: widget.searchProvider.query);
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _applyTerm(String term, {bool recordRecent = true}) {
    final trimmed = term.trim();
    _controller.value = TextEditingValue(
      text: trimmed,
      selection: TextSelection.collapsed(offset: trimmed.length),
    );
    if (recordRecent) {
      widget.searchProvider.submitQuery(trimmed);
      widget.historyProvider?.recordSearch(trimmed);
    } else {
      widget.searchProvider.setQuery(trimmed);
    }
    _focusNode.unfocus();
  }

  void _clearSearch() {
    _controller.clear();
    widget.searchProvider.clearQuery();
    _focusNode.requestFocus();
  }

  void _openResult(SearchResultItem item) {
    final currentQuery = _controller.text.trim();
    if (currentQuery.isNotEmpty) {
      widget.searchProvider.submitQuery(currentQuery);
    } else {
      widget.searchProvider.submitQuery(item.title);
    }

    if (item.service != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => GovernmentServiceDetailScreen(
            service: item.service!,
            savedProvider: widget.savedProvider,
            historyProvider: widget.historyProvider,
          ),
        ),
      );
      return;
    }

    final doc = item.categoryDocument;
    if (doc != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CategoryDocumentDetailScreen(
            document: doc,
            savedProvider: widget.savedProvider,
            historyProvider: widget.historyProvider,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return ListenableBuilder(
      listenable: widget.searchProvider,
      builder: (context, _) {
        final provider = widget.searchProvider;
        final query = provider.query.trim();
        final results = provider.results;
        final suggestions = provider.suggestions;
        final recent = provider.recentSearches;
        final isDefaultView =
            query.isEmpty && provider.selectedCategory == 'All';

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: Text(
              context.l10n.text('title_search'),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                vertical: AppConstants.spacingMd,
              ),
              child: ResponsiveContainer(
                maxWidth: 960,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      autofocus: query.isEmpty,
                      textInputAction: TextInputAction.search,
                      onChanged: provider.setQuery,
                      onSubmitted: (value) => _applyTerm(value),
                      decoration: InputDecoration(
                        labelText: context.l10n.text('search_label'),
                        hintText: 'e.g. Aadhaar, UIDAI, marksheet, bill, tax',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _controller.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.close_rounded),
                                onPressed: _clearSearch,
                              ),
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingMd),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final category
                              in DocumentSearchService.categories) ...[
                            ChoiceChip(
                              label: Text(category),
                              selected: provider.selectedCategory == category,
                              onSelected: (_) => provider.setCategory(category),
                            ),
                            const SizedBox(width: AppConstants.spacingSm),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                    if (isDefaultView) ...[
                      if (recent.isNotEmpty) ...[
                        SectionHeader(
                          title: 'Recent Searches',
                          subtitle: 'Tap a term to run it again.',
                          trailing: TextButton.icon(
                            onPressed: provider.clearRecentSearches,
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                            ),
                            label: const Text('Clear all'),
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingSm),
                        SurfaceCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (var i = 0; i < recent.length; i++) ...[
                                if (i > 0) const Divider(),
                                ListTile(
                                  leading: const Icon(
                                    Icons.history_rounded,
                                    size: AppConstants.iconMd,
                                  ),
                                  title: Text(
                                    recent[i],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: IconButton(
                                    tooltip: 'Remove search',
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: AppConstants.iconSm,
                                    ),
                                    onPressed: () =>
                                        provider.removeRecentSearch(recent[i]),
                                  ),
                                  onTap: () => _applyTerm(recent[i]),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingLg),
                      ],
                      SectionHeader(
                        title: context.l10n.text('search_suggestions'),
                        subtitle: 'Popular document names and keywords.',
                      ),
                      const SizedBox(height: AppConstants.spacingSm),
                      Wrap(
                        spacing: AppConstants.spacingSm,
                        runSpacing: AppConstants.spacingSm,
                        children: [
                          for (final suggestion in suggestions)
                            ActionChip(
                              avatar: const Icon(
                                Icons.search_rounded,
                                size: 16,
                              ),
                              label: Text(suggestion),
                              onPressed: () => _applyTerm(suggestion),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingLg),
                      SectionHeader(
                        title: 'All Documents',
                        subtitle:
                            'Browse all ${results.length} indexed records and portals.',
                      ),
                      const SizedBox(height: AppConstants.spacingSm),
                      _ResultsList(
                        results: results,
                        onOpenResult: _openResult,
                      ),
                    ] else ...[
                      if (query.isNotEmpty && suggestions.isNotEmpty) ...[
                        Text(
                          'Suggestions',
                          style: textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingSm),
                        Wrap(
                          spacing: AppConstants.spacingSm,
                          runSpacing: AppConstants.spacingSm,
                          children: [
                            for (final suggestion in suggestions)
                              ActionChip(
                                avatar: const Icon(
                                  Icons.north_west_rounded,
                                  size: 14,
                                ),
                                label: Text(suggestion),
                                onPressed: () => _applyTerm(suggestion),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spacingLg),
                      ],
                      if (results.isEmpty)
                        _NoResultsView(
                          query: query,
                          category: provider.selectedCategory,
                          onClear: () {
                            _controller.clear();
                            provider.resetFilters();
                          },
                          onPickSuggestion: (term) => _applyTerm(term),
                        )
                      else ...[
                        SectionHeader(
                          title: 'Search Results',
                          subtitle: query.isEmpty
                              ? 'Showing ${results.length} ${results.length == 1 ? 'document' : 'documents'} in ${provider.selectedCategory}.'
                              : '${results.length} ${results.length == 1 ? 'match' : 'matches'} found for "$query".',
                          trailing: StatusBadge(
                            label: '${results.length} found',
                            tone: AppTone.primary,
                            icon: Icons.check_circle_outline_rounded,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingSm),
                        _ResultsList(
                          results: results,
                          onOpenResult: _openResult,
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ResultsList extends StatelessWidget {
  const _ResultsList({
    required this.results,
    required this.onOpenResult,
  });

  final List<SearchResultItem> results;
  final ValueChanged<SearchResultItem> onOpenResult;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < results.length; i++) ...[
          if (i > 0) const SizedBox(height: AppConstants.spacingSm),
          DocumentListTile(
            icon: results[i].icon,
            tone: results[i].tone,
            title: results[i].title,
            subtitle: results[i].subtitle,
            badgeLabel:
                results[i].isOfficialService ? 'Official Link' : 'Guide',
            badgeTone: results[i].isOfficialService
                ? AppTone.success
                : results[i].tone,
            trailingMeta: results[i].category,
            onTap: () => onOpenResult(results[i]),
          ),
        ],
      ],
    );
  }
}

class _NoResultsView extends StatelessWidget {
  const _NoResultsView({
    required this.query,
    required this.category,
    required this.onClear,
    required this.onPickSuggestion,
  });

  final String query;
  final String category;
  final VoidCallback onClear;
  final ValueChanged<String> onPickSuggestion;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final message = category == 'All'
        ? 'No documents matched "$query". Try a document name, category, or keyword like "UIDAI", "marksheet", or "bill".'
        : 'No documents matched "$query" in $category. Try clearing the search or checking another category.';

    return SurfaceCard(
      padding: const EdgeInsets.all(AppConstants.spacingXl),
      child: Column(
        children: [
          const IconTile(
            icon: Icons.search_off_rounded,
            tone: AppTone.warning,
            size: 64,
            iconSize: AppConstants.iconLg,
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Text(
            context.l10n.text('search_no_results'),
            style: textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.spacingSm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              message,
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppConstants.spacingLg),
          FilledButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(context.l10n.text('search_clear_filters')),
          ),
          const SizedBox(height: AppConstants.spacingLg),
          Text(
            'Try searching for:',
            style: textTheme.labelMedium,
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppConstants.spacingSm,
            runSpacing: AppConstants.spacingSm,
            children: [
              for (final term
                  in DocumentSearchService.defaultSuggestions.take(4))
                ActionChip(
                  label: Text(term),
                  onPressed: () => onPickSuggestion(term),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
