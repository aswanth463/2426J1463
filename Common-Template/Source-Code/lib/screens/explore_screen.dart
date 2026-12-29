import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import 'document_comparison_screen.dart';
import 'government_service_detail_screen.dart';

/// Directory screen hosting all Government Services with live search,
/// category filtering, and navigation to detailed official reference pages.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    this.navigationProvider,
    this.savedProvider,
    this.historyProvider,
  });

  final NavigationProvider? navigationProvider;
  final SavedDocumentsProvider? savedProvider;
  final HistoryProvider? historyProvider;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  int _lastAppliedRevision = 0;

  @override
  void initState() {
    super.initState();
    widget.navigationProvider?.addListener(_syncFromNavigation);
    _syncFromNavigation();
  }

  @override
  void didUpdateWidget(covariant ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.navigationProvider != widget.navigationProvider) {
      oldWidget.navigationProvider?.removeListener(_syncFromNavigation);
      widget.navigationProvider?.addListener(_syncFromNavigation);
      _syncFromNavigation();
    }
  }

  void _syncFromNavigation() {
    final nav = widget.navigationProvider;
    if (nav == null || nav.exploreFilterRevision == _lastAppliedRevision) {
      return;
    }
    _lastAppliedRevision = nav.exploreFilterRevision;

    final query = nav.pendingExploreQuery;
    final category = nav.pendingExploreCategory;
    nav.clearPendingExploreFilter();

    if (!mounted) return;
    setState(() {
      if (query != null) {
        _searchController.text = query;
      }
      if (category != null &&
          GovernmentServiceCatalog.categories.contains(category)) {
        _selectedCategory = category;
      } else if (query != null && query.isNotEmpty) {
        _selectedCategory = 'All';
      }
    });
  }

  void _openServiceDetail(GovernmentService service) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GovernmentServiceDetailScreen(
          service: service,
          savedProvider: widget.savedProvider,
          historyProvider: widget.historyProvider,
        ),
      ),
    );
  }

  @override
  void dispose() {
    widget.navigationProvider?.removeListener(_syncFromNavigation);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text;
    final filtered = GovernmentServiceCatalog.filter(
      category: _selectedCategory,
      query: query,
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingLg),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: 'Government Services',
                subtitle:
                    'Document checklists and verified official portal links.',
                trailing: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const DocumentComparisonScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.compare_arrows_rounded, size: 18),
                  label: const Text('Compare'),
                ),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Search government services',
                  hintText: 'Aadhaar, PAN, Passport, Ration Card...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: query.trim().isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final category
                        in GovernmentServiceCatalog.categories) ...[
                      ChoiceChip(
                        label: Text(category),
                        selected: _selectedCategory == category,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = category),
                      ),
                      const SizedBox(width: AppConstants.spacingSm),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              if (filtered.isEmpty)
                EmptyStateView(
                  icon: Icons.search_off_rounded,
                  title: 'No matching services',
                  message:
                      'Try a different search term or reset the category filter.',
                  action: OutlinedButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _selectedCategory = 'All');
                    },
                    child: const Text('Reset Filters'),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns =
                        AppBreakpoints.gridColumns(constraints.maxWidth);
                    final rows = <Widget>[];

                    for (var i = 0; i < filtered.length; i += columns) {
                      final slice = filtered.sublist(
                        i,
                        (i + columns).clamp(0, filtered.length),
                      );
                      rows.add(
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var col = 0; col < columns; col++) ...[
                                if (col > 0)
                                  const SizedBox(width: AppConstants.spacingMd),
                                Expanded(
                                  child: col < slice.length
                                      ? ServiceCard(
                                          icon: slice[col].icon,
                                          title: slice[col].title,
                                          description:
                                              slice[col].shortDescription,
                                          tone: slice[col].tone,
                                          badgeLabel: slice[col].category,
                                          badgeTone: slice[col].tone,
                                          onTap: () =>
                                              _openServiceDetail(slice[col]),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                      if (i + columns < filtered.length) {
                        rows.add(const SizedBox(height: AppConstants.spacingMd));
                      }
                    }

                    return Column(children: rows);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
