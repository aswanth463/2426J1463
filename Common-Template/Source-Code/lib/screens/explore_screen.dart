import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';

/// Directory screen for discovering Filevia document categories and services.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, this.navigationProvider});

  final NavigationProvider? navigationProvider;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  int _lastAppliedRevision = 0;

  static const _categories = [
    'All',
    'Identity',
    'Certificates',
    'Property',
    'Tax',
    'Education',
    'Transport',
  ];

  static const _services = [
    (
      category: 'Identity',
      icon: Icons.badge_outlined,
      title: 'Citizen ID Records',
      description: 'Store and reference national ID cards, passports, and proofs.',
      tone: AppTone.primary,
      badge: 'Identity',
    ),
    (
      category: 'Certificates',
      icon: Icons.workspace_premium_outlined,
      title: 'Vital Certificates',
      description: 'Birth, marriage, and residency certificates organized by year.',
      tone: AppTone.info,
      badge: 'Certificates',
    ),
    (
      category: 'Property',
      icon: Icons.home_work_outlined,
      title: 'Land & Housing Deeds',
      description: 'Keep property titles, lease agreements, and survey maps handy.',
      tone: AppTone.secondary,
      badge: 'Property',
    ),
    (
      category: 'Tax',
      icon: Icons.receipt_long_outlined,
      title: 'Tax & Filings',
      description: 'Archive annual returns, payment receipts, and notices.',
      tone: AppTone.success,
      badge: 'Tax',
    ),
    (
      category: 'Education',
      icon: Icons.school_outlined,
      title: 'Education Records',
      description: 'Manage transcripts, diplomas, and professional licenses.',
      tone: AppTone.warning,
      badge: 'Education',
    ),
    (
      category: 'Transport',
      icon: Icons.directions_car_outlined,
      title: 'Vehicle & Licensing',
      description: 'Track driver licenses, registrations, and insurance PDFs.',
      tone: AppTone.info,
      badge: 'Transport',
    ),
  ];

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
      if (category != null && _categories.contains(category)) {
        _selectedCategory = category;
      } else if (query != null && query.isNotEmpty) {
        _selectedCategory = 'All';
      }
    });
  }

  @override
  void dispose() {
    widget.navigationProvider?.removeListener(_syncFromNavigation);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = _services.where((item) {
      final matchesCategory =
          _selectedCategory == 'All' || item.category == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingLg),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader(
                title: 'Explore Services',
                subtitle:
                    'Browse document categories and official record collections.',
              ),
              const SizedBox(height: AppConstants.spacingMd),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Search categories',
                  hintText: 'Try certificates, tax, or property',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: query.isEmpty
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
                    for (final category in _categories) ...[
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
                                          description: slice[col].description,
                                          tone: slice[col].tone,
                                          badgeLabel: slice[col].badge,
                                          badgeTone: slice[col].tone,
                                          onTap: () {
                                            ScaffoldMessenger.of(context)
                                              ..hideCurrentSnackBar()
                                              ..showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Selected ${slice[col].title}',
                                                  ),
                                                ),
                                              );
                                          },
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
