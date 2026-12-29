import '../models/models.dart';

/// Contract for local / offline-first file storage operations in Filevia.
///
/// Concrete implementations (e.g. device storage, IndexedDB on web, or mock
/// in-memory storage for tests) should implement this interface so screens
/// and providers stay decoupled from platform APIs.
abstract interface class StorageService {
  Future<List<FileItem>> listItems({String? directoryPath});

  Future<FileItem> saveItem(FileItem item);

  Future<void> deleteItem(String id);
}
