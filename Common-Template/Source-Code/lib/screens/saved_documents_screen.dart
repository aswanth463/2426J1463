import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import 'category_document_detail_screen.dart';
import 'document_categories_screen.dart';
import 'government_service_detail_screen.dart';

/// Displays locally persisted bookmarks for documents, government guidance,
/// and categories with save, view, remove, and folder-organization tools.
class SavedDocumentsScreen extends StatefulWidget {
  const SavedDocumentsScreen({
    super.key,
    required this.savedProvider,
  });

  final SavedDocumentsProvider savedProvider;

  @override
  State<SavedDocumentsScreen> createState() => _SavedDocumentsScreenState();
}

class _SavedDocumentsScreenState extends State<SavedDocumentsScreen> {
  SavedEntryType? _selectedType;
  String _selectedFolder = 'All';

  void _openEntry(SavedEntry entry) {
    switch (entry.type) {
      case SavedEntryType.guidance:
        final service = GovernmentServiceCatalog.findById(entry.targetId);
        if (service != null) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => GovernmentServiceDetailScreen(
                service: service,
                savedProvider: widget.savedProvider,
              ),
            ),
          );
          return;
        }
        _showInfo('Opened ${entry.title}');
      case SavedEntryType.category:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => DocumentCategoriesScreen(
              initialCategoryId: entry.targetId,
              savedProvider: widget.savedProvider,
            ),
          ),
        );
      case SavedEntryType.document:
        for (final category in DocumentCategoryCatalog.categories) {
          for (final doc in category.documents) {
            if (doc.id == entry.targetId) {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CategoryDocumentDetailScreen(
                    document: doc,
                    savedProvider: widget.savedProvider,
                  ),
                ),
              );
              return;
            }
          }
        }
        _showInfo('${entry.title} — saved in ${entry.folder}');
    }
  }

  void _showInfo(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _removeEntry(SavedEntry entry) async {
    await widget.savedProvider.removeById(entry.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${entry.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => widget.savedProvider.restoreEntry(entry),
          ),
        ),
      );
  }

  Future<void> _showAddDialog() async {
    await showDialog<void>(
      context: context,
      builder: (_) => _AddBookmarkDialog(
        folders: widget.savedProvider.folders,
        onSave: (title, subtitle, folder) async {
          await widget.savedProvider.addCustomDocument(
            title: title,
            subtitle: subtitle,
            folder: folder,
          );
        },
      ),
    );
  }

  Future<void> _showMoveFolderDialog(SavedEntry entry) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _MoveFolderDialog(
        currentFolder: entry.folder,
        folders: widget.savedProvider.folders,
        entryTitle: entry.title,
        onMove: (folder) async {
          await widget.savedProvider.moveToFolder(entry.id, folder);
        },
      ),
    );
  }

  ({IconData icon, AppTone tone}) _iconForEntry(SavedEntry entry) {
    return switch (entry.type) {
      SavedEntryType.guidance => (
          icon: Icons.account_balance_outlined,
          tone: AppTone.success,
        ),
      SavedEntryType.category => (
          icon: Icons.folder_copy_outlined,
          tone: AppTone.warning,
        ),
      SavedEntryType.document => (
          icon: Icons.description_outlined,
          tone: AppTone.primary,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.savedProvider,
      builder: (context, _) {
        final provider = widget.savedProvider;
        final folders = ['All', ...provider.folders];
        if (!folders.contains(_selectedFolder)) {
          _selectedFolder = 'All';
        }
        final filtered = provider.filter(
          type: _selectedType,
          folder: _selectedFolder,
        );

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
                        'Bookmarked documents, categories, and verified guidance saved locally.',
                    trailing: FilledButton.icon(
                      onPressed: _showAddDialog,
                      icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                      label: const Text('Save'),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingMd),
                  // Type filter row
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
                        for (final type in SavedEntryType.values) ...[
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
                  const SizedBox(height: AppConstants.spacingSm),
                  // Folder filter row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final folder in folders) ...[
                          FilterChip(
                            avatar: Icon(
                              folder == 'All'
                                  ? Icons.layers_outlined
                                  : Icons.folder_outlined,
                              size: 16,
                            ),
                            label: Text(
                              folder == 'All' ? 'All Folders' : folder,
                            ),
                            selected: _selectedFolder == folder,
                            onSelected: (_) =>
                                setState(() => _selectedFolder = folder),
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
                      title: 'No saved items here',
                      message:
                          'Bookmark government guidance or categories, or add a custom document reference.',
                      action: Wrap(
                        spacing: AppConstants.spacingSm,
                        runSpacing: AppConstants.spacingSm,
                        alignment: WrapAlignment.center,
                        children: [
                          if (_selectedType != null || _selectedFolder != 'All')
                            OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  _selectedType = null;
                                  _selectedFolder = 'All';
                                });
                              },
                              child: const Text('Reset Filters'),
                            ),
                          FilledButton.icon(
                            onPressed: _showAddDialog,
                            icon: const Icon(
                              Icons.bookmark_add_outlined,
                              size: 18,
                            ),
                            label: const Text('Save Document'),
                          ),
                        ],
                      ),
                    )
                  else
                    Column(
                      children: [
                        for (var i = 0; i < filtered.length; i++) ...[
                          if (i > 0)
                            const SizedBox(height: AppConstants.spacingSm),
                          _SavedEntryCard(
                            entry: filtered[i],
                            icon: _iconForEntry(filtered[i]).icon,
                            tone: _iconForEntry(filtered[i]).tone,
                            onOpen: () => _openEntry(filtered[i]),
                            onOrganize: () => _showMoveFolderDialog(filtered[i]),
                            onRemove: () => _removeEntry(filtered[i]),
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

class _SavedEntryCard extends StatelessWidget {
  const _SavedEntryCard({
    required this.entry,
    required this.icon,
    required this.tone,
    required this.onOpen,
    required this.onOrganize,
    required this.onRemove,
  });

  final SavedEntry entry;
  final IconData icon;
  final AppTone tone;
  final VoidCallback onOpen;
  final VoidCallback onOrganize;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SurfaceCard(
      onTap: onOpen,
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon: icon, tone: tone),
          const SizedBox(width: AppConstants.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  entry.subtitle,
                  style: textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppConstants.spacingSm),
                Wrap(
                  spacing: AppConstants.spacingSm,
                  runSpacing: AppConstants.spacingXs,
                  children: [
                    StatusBadge(
                      label: entry.type.label,
                      tone: tone,
                    ),
                    StatusBadge(
                      label: entry.folder,
                      tone: AppTone.secondary,
                      icon: Icons.folder_outlined,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Move to folder',
                icon: const Icon(Icons.drive_file_move_outlined, size: 20),
                onPressed: onOrganize,
              ),
              IconButton(
                tooltip: 'Remove bookmark',
                icon: const Icon(Icons.bookmark_remove_outlined, size: 20),
                onPressed: onRemove,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddBookmarkDialog extends StatefulWidget {
  const _AddBookmarkDialog({
    required this.folders,
    required this.onSave,
  });

  final List<String> folders;
  final Future<void> Function(String title, String subtitle, String folder)
      onSave;

  @override
  State<_AddBookmarkDialog> createState() => _AddBookmarkDialogState();
}

class _AddBookmarkDialogState extends State<_AddBookmarkDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _subtitleController = TextEditingController();
  final TextEditingController _folderController = TextEditingController();
  late String _selectedFolder;

  @override
  void initState() {
    super.initState();
    _selectedFolder =
        widget.folders.isNotEmpty ? widget.folders.first : 'General';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _folderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Save Document'),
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
                hintText: 'e.g. Tenancy Agreement 2026',
              ),
            ),
            const SizedBox(height: AppConstants.spacingMd),
            TextField(
              controller: _subtitleController,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'e.g. Signed copy stored in Drive',
              ),
            ),
            const SizedBox(height: AppConstants.spacingMd),
            Text('Folder', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: AppConstants.spacingXs),
            Wrap(
              spacing: AppConstants.spacingXs,
              runSpacing: AppConstants.spacingXs,
              children: [
                for (final folder in widget.folders)
                  ChoiceChip(
                    label: Text(folder),
                    selected: _selectedFolder == folder &&
                        _folderController.text.trim().isEmpty,
                    onSelected: (_) {
                      setState(() {
                        _selectedFolder = folder;
                        _folderController.clear();
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingSm),
            TextField(
              controller: _folderController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Or new folder name',
                hintText: 'e.g. Travel',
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
            final customFolder = _folderController.text.trim();
            final folder =
                customFolder.isNotEmpty ? customFolder : _selectedFolder;
            Navigator.of(context).pop();
            await widget.onSave(title, _subtitleController.text, folder);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _MoveFolderDialog extends StatefulWidget {
  const _MoveFolderDialog({
    required this.currentFolder,
    required this.folders,
    required this.entryTitle,
    required this.onMove,
  });

  final String currentFolder;
  final List<String> folders;
  final String entryTitle;
  final Future<void> Function(String folder) onMove;

  @override
  State<_MoveFolderDialog> createState() => _MoveFolderDialogState();
}

class _MoveFolderDialogState extends State<_MoveFolderDialog> {
  final TextEditingController _customFolderController = TextEditingController();
  late String _selectedFolder;

  @override
  void initState() {
    super.initState();
    _selectedFolder = widget.currentFolder;
  }

  @override
  void dispose() {
    _customFolderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Organize "${widget.entryTitle}"',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppConstants.spacingXs,
              runSpacing: AppConstants.spacingXs,
              children: [
                for (final folder in widget.folders)
                  ChoiceChip(
                    label: Text(folder),
                    selected: _selectedFolder == folder &&
                        _customFolderController.text.trim().isEmpty,
                    onSelected: (_) {
                      setState(() {
                        _selectedFolder = folder;
                        _customFolderController.clear();
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingMd),
            TextField(
              controller: _customFolderController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Or create new folder',
                hintText: 'e.g. Travel, Medical',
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
            final custom = _customFolderController.text.trim();
            final target = custom.isNotEmpty ? custom : _selectedFolder;
            Navigator.of(context).pop();
            await widget.onMove(target);
          },
          child: const Text('Move'),
        ),
      ],
    );
  }
}
