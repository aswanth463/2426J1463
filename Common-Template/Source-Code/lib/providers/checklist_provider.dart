import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/services.dart';

/// Manages interactive document checklists with automatic local persistence.
class ChecklistProvider extends ChangeNotifier {
  ChecklistProvider({
    this._storageService = const ChecklistStorageService(),
  });

  final ChecklistStorageService _storageService;
  void Function(DocumentChecklist checklist)? onChecklistCompleted;

  List<DocumentChecklist> _checklists = [];
  bool _isLoaded = false;
  bool _isDisposed = false;
  int _idCounter = 0;

  List<DocumentChecklist> get checklists => List.unmodifiable(_checklists);

  bool get isLoaded => _isLoaded;

  int get totalChecklists => _checklists.length;

  int get completedChecklists =>
      _checklists.where((checklist) => checklist.isComplete).length;

  int get totalItems =>
      _checklists.fold(0, (sum, checklist) => sum + checklist.totalCount);

  int get totalCompletedItems =>
      _checklists.fold(0, (sum, checklist) => sum + checklist.completedCount);

  double get overallProgress =>
      totalItems == 0 ? 0 : totalCompletedItems / totalItems;

  DocumentChecklist? findById(String id) {
    for (final checklist in _checklists) {
      if (checklist.id == id) return checklist;
    }
    return null;
  }

  String _nextId(String prefix) {
    _idCounter++;
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _safeNotify() {
    if (!_isDisposed) notifyListeners();
  }

  Future<void> loadChecklists() async {
    try {
      _checklists = await _storageService.load();
    } catch (_) {
      _checklists = ChecklistStorageService.starterChecklists();
    }
    _isLoaded = true;
    _safeNotify();
  }

  Future<void> _persist() async {
    _safeNotify();
    try {
      await _storageService.save(_checklists);
    } catch (_) {
      // Keep UI responsive even if platform storage is unavailable.
    }
  }

  Future<DocumentChecklist> createChecklist({
    required String title,
    String purpose = '',
    List<String> initialDocumentTitles = const [],
  }) async {
    final checklist = DocumentChecklist(
      id: _nextId('chk'),
      title: title.trim(),
      purpose: purpose.trim(),
      updatedAt: DateTime.now(),
      items: [
        for (final docTitle in initialDocumentTitles)
          if (docTitle.trim().isNotEmpty)
            ChecklistItem(
              id: _nextId('item'),
              title: docTitle.trim(),
            ),
      ],
    );
    _checklists = [checklist, ..._checklists];
    await _persist();
    return checklist;
  }

  Future<void> updateChecklist(
    String id, {
    required String title,
    String purpose = '',
  }) async {
    _checklists = [
      for (final checklist in _checklists)
        if (checklist.id == id)
          checklist.copyWith(
            title: title.trim(),
            purpose: purpose.trim(),
            updatedAt: DateTime.now(),
          )
        else
          checklist,
    ];
    await _persist();
  }

  Future<void> deleteChecklist(String id) async {
    _checklists = _checklists.where((c) => c.id != id).toList();
    await _persist();
  }

  Future<void> addItem(
    String checklistId, {
    required String title,
    String note = '',
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;

    _checklists = [
      for (final checklist in _checklists)
        if (checklist.id == checklistId)
          checklist.copyWith(
            updatedAt: DateTime.now(),
            items: [
              ...checklist.items,
              ChecklistItem(
                id: _nextId('item'),
                title: trimmedTitle,
                note: note.trim(),
              ),
            ],
          )
        else
          checklist,
    ];
    await _persist();
  }

  Future<void> updateItem(
    String checklistId,
    String itemId, {
    required String title,
    String note = '',
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;

    _checklists = [
      for (final checklist in _checklists)
        if (checklist.id == checklistId)
          checklist.copyWith(
            updatedAt: DateTime.now(),
            items: [
              for (final item in checklist.items)
                if (item.id == itemId)
                  item.copyWith(title: trimmedTitle, note: note.trim())
                else
                  item,
            ],
          )
        else
          checklist,
    ];
    await _persist();
  }

  Future<void> toggleItem(String checklistId, String itemId) async {
    DocumentChecklist? completedChecklist;
    _checklists = [
      for (final checklist in _checklists)
        if (checklist.id == checklistId)
          () {
            final wasComplete = checklist.isComplete;
            final updated = checklist.copyWith(
              updatedAt: DateTime.now(),
              items: [
                for (final item in checklist.items)
                  if (item.id == itemId)
                    item.copyWith(isCompleted: !item.isCompleted)
                  else
                    item,
              ],
            );
            if (!wasComplete && updated.isComplete) {
              completedChecklist = updated;
            }
            return updated;
          }()
        else
          checklist,
    ];
    await _persist();
    if (completedChecklist != null) {
      onChecklistCompleted?.call(completedChecklist!);
    }
  }

  Future<void> removeItem(String checklistId, String itemId) async {
    _checklists = [
      for (final checklist in _checklists)
        if (checklist.id == checklistId)
          checklist.copyWith(
            updatedAt: DateTime.now(),
            items: checklist.items.where((i) => i.id != itemId).toList(),
          )
        else
          checklist,
    ];
    await _persist();
  }
}
