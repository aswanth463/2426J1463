import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

/// Displays bookmarked and locally saved documents with status filtering.
class SavedDocumentsScreen extends StatefulWidget {
  const SavedDocumentsScreen({super.key});

  @override
  State<SavedDocumentsScreen> createState() => _SavedDocumentsScreenState();
}

class _SavedDocumentsScreenState extends State<SavedDocumentsScreen> {
  String _selectedFilter = 'All';

  static const _filters = ['All', 'Starred', 'PDF / Docs', 'Images'];

  late List<FileItem> _documents;

  @override
  void initState() {
    super.initState();
    _documents = [
      FileItem(
        id: 'doc-1',
        name: 'Residency Certificate.pdf',
        path: '/vault/certificates/residency-certificate.pdf',
        type: FileItemType.document,
        sizeBytes: 428 * 1024,
        modifiedAt: DateTime(2026, 12, 20),
        isStarred: true,
      ),
      FileItem(
        id: 'doc-2',
        name: 'Annual Tax Receipt 2026.pdf',
        path: '/vault/tax/annual-tax-receipt-2026.pdf',
        type: FileItemType.document,
        sizeBytes: 312 * 1024,
        modifiedAt: DateTime(2026, 12, 14),
        isStarred: true,
      ),
      FileItem(
        id: 'doc-3',
        name: 'Property Survey Scan.png',
        path: '/vault/property/property-survey-scan.png',
        type: FileItemType.image,
        sizeBytes: 1850 * 1024,
        modifiedAt: DateTime(2026, 12, 5),
      ),
      FileItem(
        id: 'doc-4',
        name: 'Identity Backup Archive.zip',
        path: '/vault/identity/identity-backup.zip',
        type: FileItemType.archive,
        sizeBytes: 4200 * 1024,
        modifiedAt: DateTime(2026, 11, 28),
      ),
    ];
  }

  void _toggleStar(String id) {
    setState(() {
      _documents = [
        for (final doc in _documents)
          if (doc.id == id) doc.copyWith(isStarred: !doc.isStarred) else doc,
      ];
    });
  }

  String _formatSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).round()} KB';
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  ({IconData icon, AppTone tone}) _iconForType(FileItemType type) {
    return switch (type) {
      FileItemType.document => (
          icon: Icons.description_outlined,
          tone: AppTone.primary,
        ),
      FileItemType.image => (
          icon: Icons.image_outlined,
          tone: AppTone.info,
        ),
      FileItemType.archive => (
          icon: Icons.folder_zip_outlined,
          tone: AppTone.secondary,
        ),
      _ => (icon: Icons.insert_drive_file_outlined, tone: AppTone.primary),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _documents.where((doc) {
      return switch (_selectedFilter) {
        'Starred' => doc.isStarred,
        'PDF / Docs' => doc.type == FileItemType.document,
        'Images' => doc.type == FileItemType.image,
        _ => true,
      };
    }).toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingLg),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: 'Saved Documents',
                subtitle:
                    'Sample offline-ready records demonstrating the saved vault layout.',
                trailing: StatusBadge(
                  label: '${filtered.length} files',
                  tone: AppTone.primary,
                  icon: Icons.bookmark_rounded,
                ),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final filter in _filters) ...[
                      ChoiceChip(
                        label: Text(filter),
                        selected: _selectedFilter == filter,
                        onSelected: (_) =>
                            setState(() => _selectedFilter = filter),
                      ),
                      const SizedBox(width: AppConstants.spacingSm),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              if (filtered.isEmpty)
                EmptyStateView(
                  icon: Icons.bookmark_border_rounded,
                  title: 'No saved documents here',
                  message:
                      'Star a document or switch filters to view all saved files.',
                  action: OutlinedButton(
                    onPressed: () => setState(() => _selectedFilter = 'All'),
                    child: const Text('Show All Documents'),
                  ),
                )
              else
                Column(
                  children: [
                    for (var i = 0; i < filtered.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppConstants.spacingSm),
                      _DocumentRow(
                        item: filtered[i],
                        iconData: _iconForType(filtered[i].type).icon,
                        tone: _iconForType(filtered[i].type).tone,
                        subtitle:
                            '${_formatSize(filtered[i].sizeBytes)}  •  Updated ${_formatDate(filtered[i].modifiedAt)}',
                        onToggleStar: () => _toggleStar(filtered[i].id),
                        onTap: () {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text('Opened ${filtered[i].name}'),
                              ),
                            );
                        },
                        starTooltip: filtered[i].isStarred
                            ? 'Remove bookmark'
                            : 'Bookmark document',
                        starColor: theme.colorScheme.tertiary,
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

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    required this.item,
    required this.iconData,
    required this.tone,
    required this.subtitle,
    required this.onToggleStar,
    required this.onTap,
    required this.starTooltip,
    required this.starColor,
  });

  final FileItem item;
  final IconData iconData;
  final AppTone tone;
  final String subtitle;
  final VoidCallback onToggleStar;
  final VoidCallback onTap;
  final String starTooltip;
  final Color starColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      child: Row(
        children: [
          IconTile(icon: iconData, tone: tone),
          const SizedBox(width: AppConstants.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppConstants.spacingXs),
                Text(
                  subtitle,
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppConstants.spacingSm),
          IconButton(
            tooltip: starTooltip,
            onPressed: onToggleStar,
            icon: Icon(
              item.isStarred
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_outline_rounded,
              color: item.isStarred
                  ? starColor
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
