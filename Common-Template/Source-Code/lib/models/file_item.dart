/// Broad category of a file managed by Filevia.
enum FileItemType {
  document,
  image,
  video,
  audio,
  archive,
  folder,
  other,
}

/// Immutable representation of a file or folder entry in Filevia.
class FileItem {
  const FileItem({
    required this.id,
    required this.name,
    required this.path,
    required this.type,
    required this.sizeBytes,
    required this.modifiedAt,
    this.isStarred = false,
  });

  final String id;
  final String name;
  final String path;
  final FileItemType type;
  final int sizeBytes;
  final DateTime modifiedAt;
  final bool isStarred;

  FileItem copyWith({
    String? id,
    String? name,
    String? path,
    FileItemType? type,
    int? sizeBytes,
    DateTime? modifiedAt,
    bool? isStarred,
  }) {
    return FileItem(
      id: id ?? this.id,
      name: name ?? this.name,
      path: path ?? this.path,
      type: type ?? this.type,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      isStarred: isStarred ?? this.isStarred,
    );
  }
}
