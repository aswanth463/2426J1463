/// Single document entry inside a [DocumentChecklist].
class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.title,
    this.note = '',
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String note;
  final bool isCompleted;

  ChecklistItem copyWith({
    String? id,
    String? title,
    String? note,
    bool? isCompleted,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'isCompleted': isCompleted,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      note: json['note'] as String? ?? '',
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}

/// Interactive collection of required documents with completion tracking.
class DocumentChecklist {
  const DocumentChecklist({
    required this.id,
    required this.title,
    required this.purpose,
    required this.updatedAt,
    required this.items,
  });

  final String id;
  final String title;
  final String purpose;
  final DateTime updatedAt;
  final List<ChecklistItem> items;

  int get totalCount => items.length;

  int get completedCount => items.where((item) => item.isCompleted).length;

  double get progress => totalCount == 0 ? 0 : completedCount / totalCount;

  bool get isComplete => totalCount > 0 && completedCount == totalCount;

  DocumentChecklist copyWith({
    String? id,
    String? title,
    String? purpose,
    DateTime? updatedAt,
    List<ChecklistItem>? items,
  }) {
    return DocumentChecklist(
      id: id ?? this.id,
      title: title ?? this.title,
      purpose: purpose ?? this.purpose,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'purpose': purpose,
        'updatedAt': updatedAt.toIso8601String(),
        'items': [for (final item in items) item.toJson()],
      };

  factory DocumentChecklist.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return DocumentChecklist(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      purpose: json['purpose'] as String? ?? '',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      items: [
        for (final entry in rawItems)
          if (entry is Map<String, dynamic>) ChecklistItem.fromJson(entry),
      ],
    );
  }
}
