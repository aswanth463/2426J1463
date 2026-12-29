import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/services.dart';

/// Manages bookmarked documents, categories, and government guidance with
/// folder organization and local `SharedPreferences` persistence.
class SavedDocumentsProvider extends ChangeNotifier {
  SavedDocumentsProvider({
    this._storageService = const SavedDocumentsStorageService(),
  });

  static const List<String> defaultFolders = [
    'General',
    'Identity',
    'Tax',
    'Applications',
    'Education',
  ];

  final SavedDocumentsStorageService _storageService;

  List<SavedEntry> _entries = [];
  bool _isLoaded = false;
  bool _isDisposed = false;
  int _idCounter = 0;

  List<SavedEntry> get entries => List.unmodifiable(_entries);

  bool get isLoaded => _isLoaded;

  List<String> get folders {
    final unique = <String>{...defaultFolders};
    for (final entry in _entries) {
      if (entry.folder.trim().isNotEmpty) {
        unique.add(entry.folder.trim());
      }
    }
    return unique.toList();
  }

  String _nextId() {
    _idCounter++;
    return 'saved-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _safeNotify() {
    if (!_isDisposed) notifyListeners();
  }

  Future<void> load() async {
    try {
      _entries = await _storageService.load();
    } catch (_) {
      _entries = SavedDocumentsStorageService.starterEntries();
    }
    _isLoaded = true;
    _safeNotify();
  }

  Future<void> _persist() async {
    _safeNotify();
    try {
      await _storageService.save(_entries);
    } catch (_) {
      // Keep UI functional even if storage is unavailable.
    }
  }

  bool isSaved(String targetId, SavedEntryType type) {
    return _entries.any((e) => e.targetId == targetId && e.type == type);
  }

  SavedEntry? findByTarget(String targetId, SavedEntryType type) {
    for (final entry in _entries) {
      if (entry.targetId == targetId && entry.type == type) return entry;
    }
    return null;
  }

  /// Toggles bookmark state for a catalog document, guidance page, or category.
  /// Returns `true` if the item is now saved, or `false` if removed.
  Future<bool> toggleSave({
    required String targetId,
    required String title,
    required String subtitle,
    required SavedEntryType type,
    String folder = 'General',
  }) async {
    final existing = findByTarget(targetId, type);
    if (existing != null) {
      _entries = _entries.where((e) => e.id != existing.id).toList();
      await _persist();
      return false;
    }

    final created = SavedEntry(
      id: _nextId(),
      targetId: targetId,
      title: title.trim(),
      subtitle: subtitle.trim(),
      type: type,
      folder: folder.trim().isEmpty ? 'General' : folder.trim(),
      savedAt: DateTime.now(),
    );
    _entries = [created, ..._entries];
    await _persist();
    return true;
  }

  Future<SavedEntry> addCustomDocument({
    required String title,
    String subtitle = '',
    String folder = 'General',
  }) async {
    final id = _nextId();
    final created = SavedEntry(
      id: id,
      targetId: id,
      title: title.trim(),
      subtitle: subtitle.trim().isEmpty
          ? 'Personal saved document reference'
          : subtitle.trim(),
      type: SavedEntryType.document,
      folder: folder.trim().isEmpty ? 'General' : folder.trim(),
      savedAt: DateTime.now(),
    );
    _entries = [created, ..._entries];
    await _persist();
    return created;
  }

  Future<void> restoreEntry(SavedEntry entry) async {
    if (_entries.any((e) => e.id == entry.id)) return;
    _entries = [entry, ..._entries];
    await _persist();
  }

  Future<void> moveToFolder(String id, String folder) async {
    final cleanFolder = folder.trim().isEmpty ? 'General' : folder.trim();
    _entries = [
      for (final entry in _entries)
        if (entry.id == id) entry.copyWith(folder: cleanFolder) else entry,
    ];
    await _persist();
  }

  Future<void> removeById(String id) async {
    _entries = _entries.where((e) => e.id != id).toList();
    await _persist();
  }

  List<SavedEntry> filter({
    SavedEntryType? type,
    String folder = 'All',
  }) {
    return _entries.where((entry) {
      final matchesType = type == null || entry.type == type;
      final matchesFolder = folder == 'All' || entry.folder == folder;
      return matchesType && matchesFolder;
    }).toList();
  }
}
