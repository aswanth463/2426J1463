enum ReminderKind {
  document,
  renewal,
  task;

  static ReminderKind fromName(String? name) {
    for (final kind in ReminderKind.values) {
      if (kind.name == name) return kind;
    }
    return ReminderKind.document;
  }
}

int notificationIdFor(String key) {
  var hash = 0x811C9DC5;
  for (final unit in key.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  final id = hash & 0x7FFFFFFF;
  return id == 0 ? 1 : id;
}

class DocumentReminder {
  const DocumentReminder({
    required this.id,
    required this.title,
    required this.dueAt,
    this.notes = '',
    this.kind = ReminderKind.document,
    this.isEnabled = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String notes;
  final DateTime dueAt;
  final ReminderKind kind;
  final bool isEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;

  int get notificationId => notificationIdFor('reminder:$id');

  bool get isOverdue => dueAt.isBefore(DateTime.now());

  DocumentReminder copyWith({
    String? id,
    String? title,
    String? notes,
    DateTime? dueAt,
    ReminderKind? kind,
    bool? isEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DocumentReminder(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      dueAt: dueAt ?? this.dueAt,
      kind: kind ?? this.kind,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'notes': notes,
        'dueAt': dueAt.toIso8601String(),
        'kind': kind.name,
        'isEnabled': isEnabled,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory DocumentReminder.fromJson(Map<String, dynamic> json) {
    final createdAt =
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now();
    return DocumentReminder(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      dueAt: DateTime.tryParse(json['dueAt'] as String? ?? '') ??
          createdAt.add(const Duration(days: 1)),
      kind: ReminderKind.fromName(json['kind'] as String?),
      isEnabled: json['isEnabled'] as bool? ?? true,
      createdAt: createdAt,
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? createdAt,
    );
  }
}
