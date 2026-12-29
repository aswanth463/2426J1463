import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/services.dart';

/// Manages locally persisted user activity history covering viewed documents,
/// searches, generated filenames, and completed checklists.
class HistoryProvider extends ChangeNotifier {
  HistoryProvider({
    this._storageService = const HistoryStorageService(),
  });

  static const int maxEntries = 100;

  final HistoryStorageService _storageService;

  List<ActivityEntry> _entries = [];
  bool _isLoaded = false;
  bool _isDisposed = false;
  bool trackingEnabled = true;
  int _idCounter = 0;

  List<ActivityEntry> get entries => List.unmodifiable(_entries);

  bool get isLoaded => _isLoaded;

  String _nextId() {
    _idCounter++;
    return 'act-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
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
      _entries = [];
    }
    _isLoaded = true;
    _safeNotify();
  }

  Future<void> _persist() async {
    _safeNotify();
    try {
      await _storageService.save(_entries);
    } catch (_) {
      // Keep UI responsive if platform storage is unavailable.
    }
  }

  Future<void> _addEntry(ActivityEntry entry) async {
    if (!trackingEnabled) return;
    _entries = [entry, ..._entries];
    if (_entries.length > maxEntries) {
      _entries = _entries.sublist(0, maxEntries);
    }
    await _persist();
  }

  Future<void> recordViewedDocument({
    required String title,
    required String detail,
    required String targetId,
    required String targetKind,
  }) async {
    if (!trackingEnabled) return;
    // Move existing identical recent view to top instead of duplicating.
    _entries = _entries
        .where(
          (e) => !(e.type == ActivityType.viewedDocument &&
              e.targetId == targetId &&
              e.targetKind == targetKind),
        )
        .toList();
    await _addEntry(
      ActivityEntry(
        id: _nextId(),
        type: ActivityType.viewedDocument,
        title: title,
        detail: detail,
        timestamp: DateTime.now(),
        targetId: targetId,
        targetKind: targetKind,
      ),
    );
  }

  Future<void> recordSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    _entries = _entries
        .where(
          (e) => !(e.type == ActivityType.search &&
              e.title.toLowerCase() == trimmed.toLowerCase()),
        )
        .toList();
    await _addEntry(
      ActivityEntry(
        id: _nextId(),
        type: ActivityType.search,
        title: trimmed,
        detail: 'Document search query',
        timestamp: DateTime.now(),
        targetId: trimmed,
        targetKind: 'query',
      ),
    );
  }

  Future<void> recordGeneratedFilename({
    required String fileName,
    String styleLabel = '',
  }) async {
    final trimmed = fileName.trim();
    if (trimmed.isEmpty) return;

    _entries = _entries
        .where(
          (e) => !(e.type == ActivityType.generatedFilename &&
              e.title == trimmed),
        )
        .toList();
    await _addEntry(
      ActivityEntry(
        id: _nextId(),
        type: ActivityType.generatedFilename,
        title: trimmed,
        detail: styleLabel.isEmpty
            ? 'Copied from Document Naming Helper'
            : 'Generated ($styleLabel format)',
        timestamp: DateTime.now(),
        targetId: trimmed,
        targetKind: 'filename',
      ),
    );
  }

  Future<void> recordCompletedChecklist({
    required String checklistId,
    required String title,
    required int itemCount,
  }) async {
    _entries = _entries
        .where(
          (e) => !(e.type == ActivityType.completedChecklist &&
              e.targetId == checklistId),
        )
        .toList();
    await _addEntry(
      ActivityEntry(
        id: _nextId(),
        type: ActivityType.completedChecklist,
        title: title,
        detail: 'Completed all $itemCount documents',
        timestamp: DateTime.now(),
        targetId: checklistId,
        targetKind: 'checklist',
      ),
    );
  }

  List<ActivityEntry> filter({ActivityType? type}) {
    if (type == null) return entries;
    return _entries.where((e) => e.type == type).toList();
  }

  Future<void> deleteById(String id) async {
    _entries = _entries.where((e) => e.id != id).toList();
    await _persist();
  }

  Future<void> restoreEntry(ActivityEntry entry) async {
    if (_entries.any((e) => e.id == entry.id)) return;
    _entries = [entry, ..._entries];
    await _persist();
  }

  Future<void> clearAll() async {
    if (_entries.isEmpty) return;
    _entries = [];
    await _persist();
  }
}
