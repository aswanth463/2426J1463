import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import 'category_document_detail_screen.dart';
import 'government_service_detail_screen.dart';

/// Complete document category directory organizing Filevia records into
/// Identity, Education, Financial, Address Proof, and Government Certificates.
class DocumentCategoriesScreen extends StatefulWidget {
  const DocumentCategoriesScreen({
    super.key,
    this.initialCategoryId = 'all',
    this.savedProvider,
    this.historyProvider,
  });

  final String initialCategoryId;
  final SavedDocumentsProvider? savedProvider;
  final HistoryProvider? historyProvider;

  @override
  State<DocumentCategoriesScreen> createState() =>
      _DocumentCategoriesScreenState();
}

class _DocumentCategoriesScreenState extends State<DocumentCategoriesScreen> {
  final TextEditingController _searchController = TextEditingController();
  late String _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.initialCategoryId;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDocument(CategoryDocumentItem item) {
    final linkedId = item.linkedServiceId;
    if (linkedId != null) {
      final service = GovernmentServiceCatalog.findById(linkedId);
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
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CategoryDocumentDetailScreen(
          document: item,
          savedProvider: widget.savedProvider,
          historyProvider: widget.historyProvider,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text;
    final visibleCategories = DocumentCategoryCatalog.filter(
      categoryId: _selectedCategoryId,
      query: query,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Document Categories', overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingLg),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: 'Organized by Category',
                  subtitle:
                      'Browse documents across five structured collections.',
                  trailing: StatusBadge(
                    label: '${DocumentCategoryCatalog.totalDocuments} docs',
                    tone: AppTone.primary,
                    icon: Icons.folder_copy_outlined,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingMd),
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Search categories or documents',
                    hintText: 'Marksheet, Bank, Utility Bill, Aadhaar...',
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
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _selectedCategoryId == 'all',
                        onSelected: (_) =>
                            setState(() => _selectedCategoryId = 'all'),
                      ),
                      const SizedBox(width: AppConstants.spacingSm),
                      for (final category
                          in DocumentCategoryCatalog.categories) ...[
                        ChoiceChip(
                          label: Text(category.title),
                          selected: _selectedCategoryId == category.id,
                          onSelected: (_) =>
                              setState(() => _selectedCategoryId = category.id),
                        ),
                        const SizedBox(width: AppConstants.spacingSm),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLg),
                if (visibleCategories.isEmpty)
                  EmptyStateView(
                    icon: Icons.folder_off_outlined,
                    title: 'No matching documents',
                    message:
                        'Try another search term or view all document categories.',
                    action: OutlinedButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _selectedCategoryId = 'all');
                      },
                      child: const Text('Show All Categories'),
                    ),
                  )
                else
                  Column(
                    children: [
                      for (var i = 0; i < visibleCategories.length; i++) ...[
                        if (i > 0)
                          const SizedBox(height: AppConstants.spacingLg),
                        _CategorySectionCard(
                          category: visibleCategories[i],
                          savedProvider: widget.savedProvider,
                          onOpenDocument: _openDocument,
                        ),
                      ],
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategorySectionCard extends StatelessWidget {
  const _CategorySectionCard({
    required this.category,
    required this.savedProvider,
    required this.onOpenDocument,
  });

  final DocumentCategoryItem category;
  final SavedDocumentsProvider? savedProvider;
  final ValueChanged<CategoryDocumentItem> onOpenDocument;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SurfaceCard(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconTile(
                icon: category.icon,
                tone: category.tone,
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
                        Text(category.title, style: textTheme.titleLarge),
                        StatusBadge(
                          label: '${category.documents.length} items',
                          tone: category.tone,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spacingXs),
                    Text(category.description, style: textTheme.bodyMedium),
                  ],
                ),
              ),
              if (savedProvider != null)
                ListenableBuilder(
                  listenable: savedProvider!,
                  builder: (context, _) {
                    final provider = savedProvider!;
                    final saved = provider.isSaved(
                      category.id,
                      SavedEntryType.category,
                    );
                    return IconButton(
                      tooltip: saved ? 'Remove category bookmark' : 'Save category',
                      icon: Icon(
                        saved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_outline_rounded,
                        color: saved
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                      onPressed: () async {
                        final nowSaved = await provider.toggleSave(
                          targetId: category.id,
                          title: category.title,
                          subtitle:
                              'Category with ${category.documents.length} documents',
                          type: SavedEntryType.category,
                          folder: category.title == 'Identity' ||
                                  category.title == 'Education'
                              ? category.title
                              : 'General',
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                nowSaved
                                    ? 'Saved ${category.title} category'
                                    : 'Removed ${category.title} category',
                              ),
                            ),
                          );
                      },
                    );
                  },
                ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns =
                  constraints.maxWidth >= AppBreakpoints.expandedMin - 100
                      ? 2
                      : 1;
              final docs = category.documents;
              final rows = <Widget>[];

              for (var i = 0; i < docs.length; i += columns) {
                final slice =
                    docs.sublist(i, (i + columns).clamp(0, docs.length));
                rows.add(
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var col = 0; col < columns; col++) ...[
                          if (col > 0)
                            const SizedBox(width: AppConstants.spacingSm),
                          Expanded(
                            child: col < slice.length
                                ? DocumentListTile(
                                    icon: slice[col].icon,
                                    tone: slice[col].tone,
                                    title: slice[col].title,
                                    subtitle: slice[col].subtitle,
                                    badgeLabel:
                                        slice[col].linkedServiceId != null
                                            ? 'Official Link'
                                            : 'Guide',
                                    badgeTone:
                                        slice[col].linkedServiceId != null
                                            ? AppTone.success
                                            : slice[col].tone,
                                    trailingMeta: slice[col].issuingAuthority,
                                    onTap: () => onOpenDocument(slice[col]),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
                if (i + columns < docs.length) {
                  rows.add(const SizedBox(height: AppConstants.spacingSm));
                }
              }

              return Column(children: rows);
            },
          ),
        ],
      ),
    );
  }
}
