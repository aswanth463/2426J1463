import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import 'category_document_detail_screen.dart';
import 'checklist_detail_screen.dart';
import 'government_service_detail_screen.dart';
import 'search_screen.dart';

/// Displays locally persisted user activity history covering viewed documents,
/// searches, generated filenames, and completed checklists.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.historyProvider,
    required this.savedProvider,
    required this.searchProvider,
    required this.checklistProvider,
  });

  final HistoryProvider historyProvider;
  final SavedDocumentsProvider savedProvider;
  final SearchProvider searchProvider;
  final ChecklistProvider checklistProvider;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  ActivityType? _selectedType;

  String _formatTimestamp(DateTime timestamp) {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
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
    return '${months[timestamp.month - 1]} ${timestamp.day}, ${timestamp.year}';
  }

  ({IconData icon, AppTone tone, String label}) _metaForType(ActivityType type) {
    return switch (type) {
      ActivityType.viewedDocument => (
          icon: Icons.visibility_outlined,
          tone: AppTone.info,
          label: 'Viewed',
        ),
      ActivityType.search => (
          icon: Icons.search_rounded,
          tone: AppTone.secondary,
          label: 'Search',
        ),
      ActivityType.generatedFilename => (
          icon: Icons.drive_file_rename_outline_rounded,
          tone: AppTone.primary,
          label: 'Filename',
        ),
      ActivityType.completedChecklist => (
          icon: Icons.task_alt_rounded,
          tone: AppTone.success,
          label: 'Checklist',
        ),
    };
  }

  Future<void> _openEntry(ActivityEntry entry) async {
    final targetId = entry.targetId;
    switch (entry.type) {
      case ActivityType.viewedDocument:
        if (entry.targetKind == 'service' && targetId != null) {
          final service = GovernmentServiceCatalog.findById(targetId);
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
        if (entry.targetKind == 'category_doc' && targetId != null) {
          for (final category in DocumentCategoryCatalog.categories) {
            for (final doc in category.documents) {
              if (doc.id == targetId) {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CategoryDocumentDetailScreen(
                      document: doc,
                      savedProvider: widget.savedProvider,
                      historyProvider: widget.historyProvider,
                    ),
                  ),
                );
                return;
              }
            }
          }
        }
      case ActivityType.search:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SearchScreen(
              searchProvider: widget.searchProvider,
              savedProvider: widget.savedProvider,
              historyProvider: widget.historyProvider,
              initialQuery: targetId ?? entry.title,
            ),
          ),
        );
      case ActivityType.generatedFilename:
        await Clipboard.setData(ClipboardData(text: entry.title));
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('Copied filename: ${entry.title}')),
          );
      case ActivityType.completedChecklist:
        if (targetId != null &&
            widget.checklistProvider.findById(targetId) != null) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ChecklistDetailScreen(
                checklistId: targetId,
                checklistProvider: widget.checklistProvider,
              ),
            ),
          );
        }
    }
  }

  Future<void> _deleteEntry(ActivityEntry entry) async {
    await widget.historyProvider.deleteById(entry.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${entry.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => widget.historyProvider.restoreEntry(entry),
          ),
        ),
      );
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear All History?'),
          content: const Text(
            'This will permanently remove all recorded document views, searches, generated filenames, and completed checklists from this device.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Clear History'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await widget.historyProvider.clearAll();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Activity history cleared')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.historyProvider,
      builder: (context, _) {
        final provider = widget.historyProvider;
        final filtered = provider.filter(type: _selectedType);

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingLg),
            child: ResponsiveContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(
                    title: 'Activity History',
                    subtitle:
                        'Viewed documents, searches, filenames, and completed checklists saved locally.',
                    trailing: provider.entries.isEmpty
                        ? null
                        : TextButton.icon(
                            onPressed: _confirmClearAll,
                            icon: const Icon(
                              Icons.delete_sweep_outlined,
                              size: 18,
                            ),
                            label: const Text('Clear All'),
                          ),
                  ),
                  const SizedBox(height: AppConstants.spacingMd),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: Text('All (${provider.entries.length})'),
                          selected: _selectedType == null,
                          onSelected: (_) =>
                              setState(() => _selectedType = null),
                        ),
                        const SizedBox(width: AppConstants.spacingSm),
                        for (final type in ActivityType.values) ...[
                          ChoiceChip(
                            label: Text(type.label),
                            selected: _selectedType == type,
                            onSelected: (_) =>
                                setState(() => _selectedType = type),
                          ),
                          const SizedBox(width: AppConstants.spacingSm),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingLg),
                  if (filtered.isEmpty)
                    EmptyStateView(
                      icon: Icons.history_toggle_off_rounded,
                      title: provider.entries.isEmpty
                          ? 'No activity recorded yet'
                          : 'No matching activity',
                      message: provider.entries.isEmpty
                          ? 'View a document, run a search, copy a filename, or complete a checklist to see it here.'
                          : 'Switch filters to view other recorded activity.',
                      action: _selectedType != null
                          ? OutlinedButton(
                              onPressed: () =>
                                  setState(() => _selectedType = null),
                              child: const Text('Show All History'),
                            )
                          : null,
                    )
                  else
                    Column(
                      children: [
                        for (var i = 0; i < filtered.length; i++) ...[
                          if (i > 0)
                            const SizedBox(height: AppConstants.spacingSm),
                          Builder(
                            builder: (context) {
                              final entry = filtered[i];
                              final meta = _metaForType(entry.type);
                              return SurfaceCard(
                                onTap: () => _openEntry(entry),
                                padding: const EdgeInsets.all(
                                  AppConstants.spacingMd,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    IconTile(
                                      icon: meta.icon,
                                      tone: meta.tone,
                                    ),
                                    const SizedBox(
                                      width: AppConstants.spacingMd,
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            entry.title,
                                            style: textTheme.titleMedium,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            entry.detail,
                                            style: textTheme.bodySmall,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(
                                            height: AppConstants.spacingSm,
                                          ),
                                          Wrap(
                                            spacing: AppConstants.spacingSm,
                                            runSpacing: AppConstants.spacingXs,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              StatusBadge(
                                                label: meta.label,
                                                tone: meta.tone,
                                              ),
                                              Text(
                                                _formatTimestamp(
                                                  entry.timestamp,
                                                ),
                                                style: textTheme.labelSmall,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete entry',
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 20,
                                      ),
                                      onPressed: () => _deleteEntry(entry),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
