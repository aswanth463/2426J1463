import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import 'checklists_screen.dart';
import 'document_categories_screen.dart';
import 'document_comparison_screen.dart';
import 'document_naming_helper_screen.dart';
import 'government_service_detail_screen.dart';
import 'search_screen.dart';

/// Filevia Home Dashboard with welcome banner, search bar, quick actions,
/// government service categories, popular documents, and recently viewed items.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.themeProvider,
    required this.navigationProvider,
    required this.searchProvider,
    required this.checklistProvider,
    required this.savedProvider,
    required this.historyProvider,
  });

  final ThemeProvider themeProvider;
  final NavigationProvider navigationProvider;
  final SearchProvider searchProvider;
  final ChecklistProvider checklistProvider;
  final SavedDocumentsProvider savedProvider;
  final HistoryProvider historyProvider;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  static final List<ServiceCategoryItem> _categories = [
    ServiceCategoryItem(
      id: 'cat-identity',
      title: 'Identity',
      subtitle: 'Aadhaar, Passport, Voter',
      icon: Icons.badge_outlined,
      tone: AppTone.primary,
      documentCount: GovernmentServiceCatalog.countByCategory('Identity'),
      filterKey: 'Identity',
    ),
    ServiceCategoryItem(
      id: 'cat-tax',
      title: 'Tax & PAN',
      subtitle: 'PAN & e-Filing',
      icon: Icons.credit_card_outlined,
      tone: AppTone.success,
      documentCount: GovernmentServiceCatalog.countByCategory('Tax'),
      filterKey: 'Tax',
    ),
    ServiceCategoryItem(
      id: 'cat-transport',
      title: 'Transport',
      subtitle: 'Driving Licence',
      icon: Icons.directions_car_outlined,
      tone: AppTone.warning,
      documentCount: GovernmentServiceCatalog.countByCategory('Transport'),
      filterKey: 'Transport',
    ),
    ServiceCategoryItem(
      id: 'cat-welfare',
      title: 'Welfare',
      subtitle: 'Ration Card & NFSA',
      icon: Icons.shopping_basket_outlined,
      tone: AppTone.error,
      documentCount: GovernmentServiceCatalog.countByCategory('Welfare'),
      filterKey: 'Welfare',
    ),
    ServiceCategoryItem(
      id: 'cat-certificates',
      title: 'Certificates',
      subtitle: 'Income & Community',
      icon: Icons.workspace_premium_outlined,
      tone: AppTone.info,
      documentCount: GovernmentServiceCatalog.countByCategory('Certificates'),
      filterKey: 'Certificates',
    ),
    ServiceCategoryItem(
      id: 'cat-all',
      title: 'All Services',
      subtitle: 'Full directory',
      icon: Icons.account_balance_outlined,
      tone: AppTone.secondary,
      documentCount: GovernmentServiceCatalog.countByCategory('All'),
      filterKey: 'All',
    ),
  ];

  static const List<PopularDocumentItem> _popularDocuments = [
    PopularDocumentItem(
      id: 'aadhaar',
      title: 'Aadhaar',
      department: 'UIDAI',
      category: 'Identity',
      icon: Icons.fingerprint_rounded,
      tone: AppTone.primary,
      statusLabel: 'Essential',
      statusTone: AppTone.info,
    ),
    PopularDocumentItem(
      id: 'pan',
      title: 'PAN',
      department: 'Income Tax Department',
      category: 'Tax',
      icon: Icons.credit_card_outlined,
      tone: AppTone.success,
      statusLabel: 'Popular',
      statusTone: AppTone.success,
    ),
    PopularDocumentItem(
      id: 'passport',
      title: 'Passport',
      department: 'Ministry of External Affairs',
      category: 'Identity',
      icon: Icons.menu_book_outlined,
      tone: AppTone.info,
      statusLabel: 'Official',
      statusTone: AppTone.info,
    ),
    PopularDocumentItem(
      id: 'income-certificate',
      title: 'Income Certificate',
      department: 'State e-District / ServicePlus',
      category: 'Certificates',
      icon: Icons.receipt_long_outlined,
      tone: AppTone.warning,
      statusLabel: 'Updated',
      statusTone: AppTone.warning,
    ),
  ];

  static const List<RecentDocumentItem> _recentDocuments = [
    RecentDocumentItem(
      id: 'rec-1',
      title: 'Residency Certificate.pdf',
      category: 'Certificates',
      viewedAtLabel: 'Today, 10:42 AM',
      sizeLabel: '428 KB',
      icon: Icons.description_outlined,
      tone: AppTone.primary,
    ),
    RecentDocumentItem(
      id: 'rec-2',
      title: 'Annual Tax Receipt 2026.pdf',
      category: 'Tax',
      viewedAtLabel: 'Yesterday, 4:15 PM',
      sizeLabel: '312 KB',
      icon: Icons.receipt_outlined,
      tone: AppTone.success,
    ),
    RecentDocumentItem(
      id: 'rec-3',
      title: 'Property Survey Scan.png',
      category: 'Property',
      viewedAtLabel: 'Dec 22, 2026',
      sizeLabel: '1.8 MB',
      icon: Icons.image_outlined,
      tone: AppTone.info,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _submitSearch([String? raw]) {
    final query = (raw ?? _searchController.text).trim();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SearchScreen(
          searchProvider: widget.searchProvider,
          savedProvider: widget.savedProvider,
          historyProvider: widget.historyProvider,
          initialQuery: query,
        ),
      ),
    );
  }

  void _openPopularDocument(PopularDocumentItem doc) {
    final service = GovernmentServiceCatalog.findById(doc.id);
    if (service != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => GovernmentServiceDetailScreen(
            service: service,
            savedProvider: widget.savedProvider,
            historyProvider: widget.historyProvider,
          ),
        ),
      );
      return;
    }
    widget.navigationProvider.openExplore(category: doc.category, query: '');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final nav = widget.navigationProvider;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingLg),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _WelcomeBanner(
                isDark: isDark,
                searchController: _searchController,
                onSubmitted: _submitSearch,
                onClear: () {
                  _searchController.clear();
                  setState(() {});
                },
              ),
              const SizedBox(height: AppConstants.spacingLg),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide =
                      constraints.maxWidth >= AppBreakpoints.mediumMin;
                  final namingCard = SurfaceCard(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => DocumentNamingHelperScreen(
                            historyProvider: widget.historyProvider,
                          ),
                        ),
                      );
                    },
                    padding: const EdgeInsets.all(AppConstants.spacingMd),
                    child: Row(
                      children: [
                        const IconTile(
                          icon: Icons.drive_file_rename_outline_rounded,
                          tone: AppTone.primary,
                          size: 48,
                          iconSize: AppConstants.iconMd,
                        ),
                        const SizedBox(width: AppConstants.spacingMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: AppConstants.spacingSm,
                                runSpacing: AppConstants.spacingXs,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    context.l10n.text('home_naming_title'),
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const StatusBadge(
                                    label: 'Main Tool',
                                    tone: AppTone.info,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.l10n.text('home_naming_desc'),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppConstants.spacingSm),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ],
                    ),
                  );
                  final compareCard = SurfaceCard(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const DocumentComparisonScreen(),
                        ),
                      );
                    },
                    padding: const EdgeInsets.all(AppConstants.spacingMd),
                    child: Row(
                      children: [
                        const IconTile(
                          icon: Icons.compare_arrows_rounded,
                          tone: AppTone.secondary,
                          size: 48,
                          iconSize: AppConstants.iconMd,
                        ),
                        const SizedBox(width: AppConstants.spacingMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: AppConstants.spacingSm,
                                runSpacing: AppConstants.spacingXs,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    context.l10n.text('home_compare_title'),
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const StatusBadge(
                                    label: 'Side-by-Side',
                                    tone: AppTone.secondary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.l10n.text('home_compare_desc'),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppConstants.spacingSm),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ],
                    ),
                  );

                  if (!wide) {
                    return Column(
                      children: [
                        namingCard,
                        const SizedBox(height: AppConstants.spacingSm),
                        compareCard,
                      ],
                    );
                  }

                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: namingCard),
                        const SizedBox(width: AppConstants.spacingMd),
                        Expanded(child: compareCard),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: AppConstants.spacingXl),
              SectionHeader(
                title: context.l10n.text('home_quick_actions'),
                subtitle: context.l10n.text('home_quick_actions_sub'),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              _QuickActionsGrid(
                navigationProvider: nav,
                checklistProvider: widget.checklistProvider,
              ),
              const SizedBox(height: AppConstants.spacingXl),
              SectionHeader(
                title: context.l10n.text('home_categories_title'),
                subtitle: context.l10n.text('home_categories_sub'),
                trailing: TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DocumentCategoriesScreen(
                          savedProvider: widget.savedProvider,
                          historyProvider: widget.historyProvider,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: Text(context.l10n.text('btn_see_all')),
                ),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              _CategoriesGrid(
                categories: _categories,
                onSelectCategory: (category) =>
                    nav.openExplore(category: category.filterKey, query: ''),
              ),
              const SizedBox(height: AppConstants.spacingXl),
              SectionHeader(
                title: context.l10n.text('home_popular_title'),
                subtitle: context.l10n.text('home_popular_sub'),
                trailing: TextButton.icon(
                  onPressed: () => nav.openExplore(category: 'All', query: ''),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: Text(context.l10n.text('btn_explore')),
                ),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              _PopularDocumentsGrid(
                documents: _popularDocuments,
                onOpenDocument: _openPopularDocument,
              ),
              const SizedBox(height: AppConstants.spacingXl),
              SectionHeader(
                title: context.l10n.text('home_recent_title'),
                subtitle: context.l10n.text('home_recent_sub'),
                trailing: TextButton.icon(
                  onPressed: () => nav.selectDestination(AppDestination.history),
                  icon: const Icon(Icons.history_rounded, size: 18),
                  label: Text(context.l10n.text('nav_history')),
                ),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              Column(
                children: [
                  for (var i = 0; i < _recentDocuments.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppConstants.spacingSm),
                    DocumentListTile(
                      icon: _recentDocuments[i].icon,
                      tone: _recentDocuments[i].tone,
                      title: _recentDocuments[i].title,
                      subtitle: _recentDocuments[i].category,
                      badgeLabel: _recentDocuments[i].sizeLabel,
                      badgeTone: AppTone.secondary,
                      trailingMeta: _recentDocuments[i].viewedAtLabel,
                      onTap: () => nav.selectDestination(AppDestination.saved),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({
    required this.isDark,
    required this.searchController,
    required this.onSubmitted,
    required this.onClear,
  });

  final bool isDark;
  final TextEditingController searchController;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isCompact = context.isCompact;

    return Container(
      padding: EdgeInsets.all(
        isCompact ? AppConstants.spacingLg : AppConstants.spacingXl,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF152D47), Color(0xFF0E2034)]
              : const [AppColors.navy, AppColors.navyLight],
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        border: isDark ? Border.all(color: AppColors.darkBorder) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppConstants.radiusPill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.account_balance_outlined,
                  size: 14,
                  color: Colors.white,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    context.l10n.text('home_badge'),
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelMedium?.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Text(
            context.l10n.text('home_welcome'),
            style: (isCompact ? textTheme.headlineSmall : textTheme.displaySmall)
                ?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppConstants.spacingSm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(
              context.l10n.text('home_subtitle'),
              style: textTheme.bodyLarge?.copyWith(
                color: Colors.white.withValues(alpha: 0.88),
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spacingLg),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: searchController,
            builder: (context, value, _) {
              return ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: TextField(
                  controller: searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: onSubmitted,
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.lightTextPrimary,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: context.l10n.text('home_search_hint'),
                    hintStyle: textTheme.bodyMedium?.copyWith(
                      color: AppColors.lightTextMuted,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.navy,
                    ),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (value.text.isNotEmpty)
                          IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.lightTextSecondary,
                            ),
                            onPressed: onClear,
                          ),
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: IconButton(
                            tooltip: 'Search services',
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.navy,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 18,
                            ),
                            onPressed: () => onSubmitted(searchController.text),
                          ),
                        ),
                      ],
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                      borderSide: const BorderSide(
                        color: AppColors.accentGold,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({
    required this.navigationProvider,
    required this.checklistProvider,
  });

  final NavigationProvider navigationProvider;
  final ChecklistProvider checklistProvider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final actions = [
      (
        icon: Icons.checklist_rounded,
        label: l10n.text('qa_checklists'),
        caption: l10n.text('qa_checklists_sub'),
        tone: AppTone.primary,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ChecklistsScreen(
                checklistProvider: checklistProvider,
              ),
            ),
          );
        },
      ),
      (
        icon: Icons.bookmark_outline_rounded,
        label: l10n.text('qa_saved'),
        caption: l10n.text('qa_saved_sub'),
        tone: AppTone.info,
        onTap: () =>
            navigationProvider.selectDestination(AppDestination.saved),
      ),
      (
        icon: Icons.history_rounded,
        label: l10n.text('qa_history'),
        caption: l10n.text('qa_history_sub'),
        tone: AppTone.success,
        onTap: () =>
            navigationProvider.selectDestination(AppDestination.history),
      ),
      (
        icon: Icons.tune_rounded,
        label: l10n.text('qa_prefs'),
        caption: l10n.text('qa_prefs_sub'),
        tone: AppTone.warning,
        onTap: () =>
            navigationProvider.selectDestination(AppDestination.profile),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= AppBreakpoints.mediumMin ? 4 : 2;
        return _buildRows(
          columns: columns,
          spacing: AppConstants.spacingSm,
          children: [
            for (final action in actions)
              QuickActionButton(
                icon: action.icon,
                label: action.label,
                caption: action.caption,
                tone: action.tone,
                onTap: action.onTap,
              ),
          ],
        );
      },
    );
  }
}

class _CategoriesGrid extends StatelessWidget {
  const _CategoriesGrid({
    required this.categories,
    required this.onSelectCategory,
  });

  final List<ServiceCategoryItem> categories;
  final ValueChanged<ServiceCategoryItem> onSelectCategory;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= AppBreakpoints.mediumMin ? 3 : 2;
        return _buildRows(
          columns: columns,
          spacing: AppConstants.spacingMd,
          children: [
            for (final category in categories)
              CategoryTile(
                icon: category.icon,
                title: category.title,
                subtitle: category.subtitle,
                countLabel:
                    '${category.documentCount} ${category.documentCount == 1 ? 'service' : 'services'}',
                tone: category.tone,
                onTap: () => onSelectCategory(category),
              ),
          ],
        );
      },
    );
  }
}

class _PopularDocumentsGrid extends StatelessWidget {
  const _PopularDocumentsGrid({
    required this.documents,
    required this.onOpenDocument,
  });

  final List<PopularDocumentItem> documents;
  final ValueChanged<PopularDocumentItem> onOpenDocument;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            constraints.maxWidth >= AppBreakpoints.expandedMin ? 2 : 1;
        return _buildRows(
          columns: columns,
          spacing: AppConstants.spacingMd,
          children: [
            for (final doc in documents)
              DocumentListTile(
                icon: doc.icon,
                tone: doc.tone,
                title: doc.title,
                subtitle: doc.department,
                badgeLabel: doc.statusLabel,
                badgeTone: doc.statusTone,
                trailingMeta: doc.category,
                onTap: () => onOpenDocument(doc),
              ),
          ],
        );
      },
    );
  }
}

Widget _buildRows({
  required int columns,
  required double spacing,
  required List<Widget> children,
}) {
  final rows = <Widget>[];
  for (var i = 0; i < children.length; i += columns) {
    final slice = children.sublist(i, (i + columns).clamp(0, children.length));
    rows.add(
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var col = 0; col < columns; col++) ...[
              if (col > 0) SizedBox(width: spacing),
              Expanded(
                child: col < slice.length ? slice[col] : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      ),
    );
    if (i + columns < children.length) {
      rows.add(SizedBox(height: spacing));
    }
  }
  return Column(children: rows);
}
