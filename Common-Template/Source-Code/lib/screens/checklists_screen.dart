import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';
import 'checklist_detail_screen.dart';

/// Hub screen displaying all saved document checklists, aggregate progress,
/// and creation/editing flows backed by local `SharedPreferences` storage.
class ChecklistsScreen extends StatelessWidget {
  const ChecklistsScreen({
    super.key,
    required this.checklistProvider,
  });

  final ChecklistProvider checklistProvider;

  static const _templates = [
    (
      label: 'Blank',
      purpose: '',
      items: <String>[],
    ),
    (
      label: 'Passport Renewal',
      purpose: 'Appointment checklist for Passport Seva',
      items: ['Passport', 'Aadhaar', 'PAN'],
    ),
    (
      label: 'Driving Licence',
      purpose: 'Learner or permanent DL application docs',
      items: ['Aadhaar', 'Address Proof', 'Medical Form 1A'],
    ),
  ];

  Future<void> _showChecklistDialog(
    BuildContext context, {
    DocumentChecklist? existing,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _ChecklistFormDialog(
        existing: existing,
        templates: _templates,
        onCreate: (title, purpose, items) async {
          final created = await checklistProvider.createChecklist(
            title: title,
            purpose: purpose,
            initialDocumentTitles: items,
          );
          if (context.mounted) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ChecklistDetailScreen(
                  checklistId: created.id,
                  checklistProvider: checklistProvider,
                ),
              ),
            );
          }
        },
        onUpdate: (title, purpose) async {
          await checklistProvider.updateChecklist(
            existing!.id,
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
    final isDark = theme.brightness == Brightness.dark;
    final textTheme = theme.textTheme;

    return ListenableBuilder(
      listenable: checklistProvider,
      builder: (context, _) {
        final checklists = checklistProvider.checklists;
        final overallPercent = (checklistProvider.overallProgress * 100).round();

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Document Checklists',
              overflow: TextOverflow.ellipsis,
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showChecklistDialog(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New Checklist'),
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
                maxWidth: 960,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Overall Progress Hero Card
                    Container(
                      padding: const EdgeInsets.all(AppConstants.spacingLg),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isDark
                              ? const [Color(0xFF152D47), Color(0xFF0E2034)]
                              : const [AppColors.navy, AppColors.navyLight],
                        ),
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusXl,
                        ),
                        border: isDark
                            ? Border.all(color: AppColors.darkBorder)
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppConstants.spacingSm,
                            runSpacing: AppConstants.spacingXs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Overall Progress',
                                style: textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusPill,
                                  ),
                                ),
                                child: Text(
                                  '$overallPercent% ready',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spacingSm),
                          Text(
                            '${checklistProvider.totalCompletedItems} of ${checklistProvider.totalItems} documents completed across ${checklistProvider.totalChecklists} checklists.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                          ),
                          const SizedBox(height: AppConstants.spacingMd),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusPill,
                            ),
                            child: LinearProgressIndicator(
                              value: checklistProvider.overallProgress,
                              minHeight: 8,
                              color: Colors.white,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.24),
                            ),
                          ),
                          const SizedBox(height: AppConstants.spacingSm),
                          Text(
                            'Saved automatically on this device for offline access.',
                            style: textTheme.labelSmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                    const SectionHeader(
                      title: 'Your Checklists',
                      subtitle:
                          'Open any checklist to add documents or update progress.',
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    if (checklists.isEmpty)
                      EmptyStateView(
                        icon: Icons.checklist_rounded,
                        title: 'No checklists yet',
                        message:
                            'Create your first checklist to track required documents for applications.',
                        action: FilledButton.icon(
                          onPressed: () => _showChecklistDialog(context),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Create Checklist'),
                        ),
                      )
                    else
                      Column(
                        children: [
                          for (var i = 0; i < checklists.length; i++) ...[
                            if (i > 0)
                              const SizedBox(height: AppConstants.spacingSm),
                            _ChecklistSummaryCard(
                              checklist: checklists[i],
                              onOpen: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ChecklistDetailScreen(
                                      checklistId: checklists[i].id,
                                      checklistProvider: checklistProvider,
                                    ),
                                  ),
                                );
                              },
                              onEdit: () => _showChecklistDialog(
                                context,
                                existing: checklists[i],
                              ),
                              onDelete: () => checklistProvider
                                  .deleteChecklist(checklists[i].id),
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

class _ChecklistSummaryCard extends StatelessWidget {
  const _ChecklistSummaryCard({
    required this.checklist,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  final DocumentChecklist checklist;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final statusTone = checklist.isComplete ? AppTone.success : AppTone.primary;

    return SurfaceCard(
      onTap: onOpen,
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconTile(
                icon: checklist.isComplete
                    ? Icons.task_alt_rounded
                    : Icons.checklist_rounded,
                tone: statusTone,
                size: 44,
                iconSize: AppConstants.iconMd,
              ),
              const SizedBox(width: AppConstants.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      checklist.title,
                      style: textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (checklist.purpose.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        checklist.purpose,
                        style: textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit checklist',
                icon: const Icon(Icons.edit_outlined, size: 18),
                onPressed: onEdit,
              ),
              IconButton(
                tooltip: 'Delete checklist',
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppConstants.radiusPill),
            child: LinearProgressIndicator(
              value: checklist.progress,
              minHeight: 7,
              backgroundColor: theme.colorScheme.surfaceContainer,
            ),
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Wrap(
            spacing: AppConstants.spacingSm,
            runSpacing: AppConstants.spacingXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusBadge(
                label: checklist.isComplete
                    ? 'Complete'
                    : '${checklist.completedCount}/${checklist.totalCount} done',
                tone: statusTone,
                icon: checklist.isComplete
                    ? Icons.check_circle_outline_rounded
                    : Icons.timelapse_rounded,
              ),
              Text(
                '${(checklist.progress * 100).round()}% completed',
                style: textTheme.labelSmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChecklistFormDialog extends StatefulWidget {
  const _ChecklistFormDialog({
    required this.existing,
    required this.templates,
    required this.onCreate,
    required this.onUpdate,
  });

  final DocumentChecklist? existing;
  final List<({String label, String purpose, List<String> items})> templates;
  final Future<void> Function(String title, String purpose, List<String> items)
      onCreate;
  final Future<void> Function(String title, String purpose) onUpdate;

  @override
  State<_ChecklistFormDialog> createState() => _ChecklistFormDialogState();
}

class _ChecklistFormDialogState extends State<_ChecklistFormDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _purposeController;
  int _selectedTemplate = 0;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.existing?.title ?? '');
    _purposeController =
        TextEditingController(text: widget.existing?.purpose ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _purposeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Checklist' : 'Create Checklist'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Checklist name',
                hintText: 'e.g. Passport Renewal',
              ),
            ),
            const SizedBox(height: AppConstants.spacingMd),
            TextField(
              controller: _purposeController,
              decoration: const InputDecoration(
                labelText: 'Purpose (optional)',
                hintText: 'e.g. Documents for upcoming appointment',
              ),
            ),
            if (!isEditing) ...[
              const SizedBox(height: AppConstants.spacingMd),
              Text(
                'Quick template',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: AppConstants.spacingXs),
              Wrap(
                spacing: AppConstants.spacingXs,
                runSpacing: AppConstants.spacingXs,
                children: [
                  for (var i = 0; i < widget.templates.length; i++)
                    ChoiceChip(
                      label: Text(widget.templates[i].label),
                      selected: _selectedTemplate == i,
                      onSelected: (_) {
                        setState(() {
                          _selectedTemplate = i;
                          if (i > 0 && _titleController.text.trim().isEmpty) {
                            _titleController.text = widget.templates[i].label;
                            _purposeController.text =
                                widget.templates[i].purpose;
                          }
                        });
                      },
                    ),
                ],
              ),
            ],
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
            Navigator.of(context).pop();
            if (isEditing) {
              await widget.onUpdate(title, _purposeController.text);
            } else {
              await widget.onCreate(
                title,
                _purposeController.text,
                widget.templates[_selectedTemplate].items,
              );
            }
          },
          child: Text(isEditing ? 'Save' : 'Create'),
        ),
      ],
    );
  }
}
