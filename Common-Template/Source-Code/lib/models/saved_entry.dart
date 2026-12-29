/// Kind of item bookmarked in Filevia's Saved Documents feature.
enum SavedEntryType {
  document('Document'),
  guidance('Guidance'),
  category('Category');

  const SavedEntryType(this.label);

  final String label;

  static SavedEntryType fromName(String raw) {
    for (final value in SavedEntryType.values) {
      if (value.name == raw) return value;
    }
    return SavedEntryType.document;
  }
}

/// Locally persisted bookmark for a document, guidance page, or category.
class SavedEntry {
  const SavedEntry({
    required this.id,
    required this.targetId,
    required this.title,
    required this.subtitle,
    required this.type,
    required this.folder,
    required this.savedAt,
  });

  final String id;

  /// Catalog/service/category identifier used to open the linked item directly.
  final String targetId;

  final String title;
  final String subtitle;
  final SavedEntryType type;
  final String folder;
  final DateTime savedAt;

  SavedEntry copyWith({
    String? id,
    String? targetId,
    String? title,
    String? subtitle,
    SavedEntryType? type,
    String? folder,
    DateTime? savedAt,
  }) {
    return SavedEntry(
      id: id ?? this.id,
      targetId: targetId ?? this.targetId,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      type: type ?? this.type,
      folder: folder ?? this.folder,
      savedAt: savedAt ?? this.savedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'targetId': targetId,
        'title': title,
        'subtitle': subtitle,
        'type': type.name,
        'folder': folder,
        'savedAt': savedAt.toIso8601String(),
      };

  factory SavedEntry.fromJson(Map<String, dynamic> json) {
    return SavedEntry(
      id: json['id'] as String? ?? '',
      targetId: json['targetId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      type: SavedEntryType.fromName(json['type'] as String? ?? ''),
      folder: json['folder'] as String? ?? 'General',
      savedAt: DateTime.tryParse(json['savedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
