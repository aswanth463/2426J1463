/// Category of user activity recorded in Filevia's local history ledger.
enum ActivityType {
  viewedDocument('Viewed'),
  search('Searches'),
  generatedFilename('Filenames'),
  completedChecklist('Checklists');

  const ActivityType(this.label);

  final String label;

  static ActivityType fromName(String raw) {
    for (final value in ActivityType.values) {
      if (value.name == raw) return value;
    }
    return ActivityType.viewedDocument;
  }
}

/// Locally persisted user activity event for Filevia's History tab.
class ActivityEntry {
  const ActivityEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.detail,
    required this.timestamp,
    this.targetId,
    this.targetKind,
  });

  final String id;
  final ActivityType type;
  final String title;
  final String detail;
  final DateTime timestamp;

  /// Optional linked identifier (service ID, category doc ID, checklist ID,
  /// search query, or generated filename).
  final String? targetId;

  /// Optional discriminator (`service`, `category_doc`, `checklist`, `query`, `filename`).
  final String? targetKind;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'detail': detail,
        'timestamp': timestamp.toIso8601String(),
        'targetId': targetId,
        'targetKind': targetKind,
      };

  factory ActivityEntry.fromJson(Map<String, dynamic> json) {
    return ActivityEntry(
      id: json['id'] as String? ?? '',
      type: ActivityType.fromName(json['type'] as String? ?? ''),
      title: json['title'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      targetId: json['targetId'] as String?,
      targetKind: json['targetKind'] as String?,
    );
  }
}
