import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

/// Interactive workspace for viewing, checking off, adding, editing, and
/// removing documents inside a single [DocumentChecklist].
class ChecklistDetailScreen extends StatelessWidget {
  const ChecklistDetailScreen({
    super.key,
    required this.checklistId,
    required this.checklistProvider,
  });

  final String checklistId;
  final ChecklistProvider checklistProvider;

  Future<void> _showItemDialog(
    BuildContext context, {
    ChecklistItem? existing,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _ChecklistItemDialog(
        existing: existing,
        onSubmit: (title, note) async {
          if (existing != null) {
            await checklistProvider.updateItem(
              checklistId,
              existing.id,
              title: title,
              note: note,
            );
          } else {
            await checklistProvider.addItem(
              checklistId,
              title: title,
              note: note,
            );
          }
        },
      ),
    );
  }

  Future<void> _showEditChecklistDialog(
    BuildContext context,
    DocumentChecklist checklist,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _EditChecklistMetadataDialog(
        initialTitle: checklist.title,
        initialPurpose: checklist.purpose,
        onSubmit: (title, purpose) async {
          await checklistProvider.updateChecklist(
            checklist.id,
            title: title,
            purpose: purpose,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return ListenableBuilder(
      listenable: checklistProvider,
      builder: (context, _) {
        final checklist = checklistProvider.findById(checklistId);
        if (checklist == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Checklist')),
            body: const EmptyStateView(
              icon: Icons.checklist_rounded,
              title: 'Checklist not found',
              message: 'This checklist may have been deleted.',
            ),
          );
        }

        final percent = (checklist.progress * 100).round();

        return Scaffold(
          appBar: AppBar(
            title: Text(checklist.title, overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(
                tooltip: 'Edit checklist',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _showEditChecklistDialog(context, checklist),
              ),
              const SizedBox(width: AppConstants.spacingXs),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showItemDialog(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Document'),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                0,
                AppConstants.spacingLg,
                0,
                96,
              ),
              child: ResponsiveContainer(
                maxWidth: 920,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppConstants.spacingSm,
                            runSpacing: AppConstants.spacingXs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                '${checklist.completedCount} of ${checklist.totalCount} documents ready',
                                style: textTheme.titleMedium,
                              ),
                              StatusBadge(
                                label: checklist.isComplete
                                    ? 'Complete'
                                    : '$percent%',
                                tone: checklist.isComplete
                                    ? AppTone.success
                                    : AppTone.info,
                                icon: checklist.isComplete
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.timelapse_rounded,
                              ),
                            ],
                          ),
                          if (checklist.purpose.isNotEmpty) ...[
                            const SizedBox(height: AppConstants.spacingXs),
                            Text(
                              checklist.purpose,
                              style: textTheme.bodyMedium,
                            ),
                          ],
                          const SizedBox(height: AppConstants.spacingMd),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusPill,
                            ),
                            child: LinearProgressIndicator(
                              value: checklist.progress,
                              minHeight: 8,
                              backgroundColor:
                                  theme.colorScheme.surfaceContainer,
                            ),
                          ),
                          const SizedBox(height: AppConstants.spacingSm),
                          Text(
                            'Progress is saved locally on this device.',
                            style: textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                    const SectionHeader(
                      title: 'Documents',
                      subtitle:
                          'Check off completed items or edit their details.',
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    if (checklist.items.isEmpty)
                      EmptyStateView(
                        icon: Icons.playlist_add_rounded,
                        title: 'No documents added yet',
                        message:
                            'Tap Add Document to build your custom preparation checklist.',
                        action: FilledButton.icon(
                          onPressed: () => _showItemDialog(context),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Add Document'),
                        ),
                      )
                    else
                      Column(
                        children: [
                          for (var i = 0; i < checklist.items.length; i++) ...[
                            if (i > 0)
                              const SizedBox(height: AppConstants.spacingSm),
                            _ChecklistItemCard(
                              item: checklist.items[i],
                              onToggle: () => checklistProvider.toggleItem(
                                checklist.id,
                                checklist.items[i].id,
                              ),
                              onEdit: () => _showItemDialog(
                                context,
                                existing: checklist.items[i],
                              ),
                              onDelete: () => checklistProvider.removeItem(
                                checklist.id,
                                checklist.items[i].id,
                              ),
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
      },
    );
  }
}

class _ChecklistItemCard extends StatelessWidget {
  const _ChecklistItemCard({
    required this.item,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final ChecklistItem item;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return SurfaceCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingSm,
        vertical: AppConstants.spacingXs,
      ),
      child: Row(
        children: [
          Checkbox(
            value: item.isCompleted,
            onChanged: (_) => onToggle(),
          ),
          Expanded(
            child: InkWell(
              onTap: onToggle,
              borderRadius: BorderRadius.circular(AppConstants.radiusSm),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: textTheme.titleSmall?.copyWith(
                        decoration: item.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: item.isCompleted
                            ? theme.colorScheme.onSurfaceVariant
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                    if (item.note.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(item.note, style: textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Edit item',
            icon: const Icon(Icons.edit_outlined, size: 18),
            onPressed: onEdit,
          ),
          IconButton(
            tooltip: 'Delete item',
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _ChecklistItemDialog extends StatefulWidget {
  const _ChecklistItemDialog({
    required this.existing,
    required this.onSubmit,
  });

  final ChecklistItem? existing;
  final Future<void> Function(String title, String note) onSubmit;

  @override
  State<_ChecklistItemDialog> createState() => _ChecklistItemDialogState();
}

class _ChecklistItemDialogState extends State<_ChecklistItemDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existing?.title ?? '');
    _noteController = TextEditingController(text: widget.existing?.note ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Document' : 'Add Document'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Document name',
                hintText: 'e.g. Passport, Income Certificate',
              ),
            ),
            if (!isEditing) ...[
              const SizedBox(height: AppConstants.spacingSm),
              Wrap(
                spacing: AppConstants.spacingXs,
                runSpacing: AppConstants.spacingXs,
                children: [
                  for (final service
                      in GovernmentServiceCatalog.services.take(5))
                    ActionChip(
                      label: Text(service.title),
                      onPressed: () {
                        _titleController.text = service.title;
                      },
                    ),
                ],
              ),
            ],
            const SizedBox(height: AppConstants.spacingMd),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'e.g. Digitally signed PDF',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            final title = _titleController.text.trim();
            if (title.isEmpty) return;
            await widget.onSubmit(title, _noteController.text);
            if (context.mounted) {
              Navigator.of(context).pop();
            }
          },
          child: Text(isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}

class _EditChecklistMetadataDialog extends StatefulWidget {
  const _EditChecklistMetadataDialog({
    required this.initialTitle,
    required this.initialPurpose,
    required this.onSubmit,
  });

  final String initialTitle;
  final String initialPurpose;
  final Future<void> Function(String title, String purpose) onSubmit;

  @override
  State<_EditChecklistMetadataDialog> createState() =>
      _EditChecklistMetadataDialogState();
}

class _EditChecklistMetadataDialogState
    extends State<_EditChecklistMetadataDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _purposeController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _purposeController = TextEditingController(text: widget.initialPurpose);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _purposeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Checklist'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Checklist title'),
          ),
          const SizedBox(height: AppConstants.spacingMd),
          TextField(
            controller: _purposeController,
            decoration: const InputDecoration(
              labelText: 'Purpose (optional)',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            final title = _titleController.text.trim();
            if (title.isEmpty) return;
            await widget.onSubmit(title, _purposeController.text);
            if (context.mounted) {
              Navigator.of(context).pop();
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
