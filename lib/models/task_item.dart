class TaskItem {
  const TaskItem({
    this.id,
    required this.projectId,
    required this.title,
    required this.notes,
    required this.dueAt,
    required this.isDone,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final int projectId;
  final String title;
  final String notes;
  final DateTime? dueAt;
  final bool isDone;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory TaskItem.fromMap(Map<String, Object?> map) {
    return TaskItem(
      id: map['id'] as int,
      projectId: map['project_id'] as int,
      title: map['title'] as String,
      notes: map['notes'] as String? ?? '',
      dueAt: _fromIso(map['due_at'] as String?),
      isDone: (map['is_done'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'project_id': projectId,
      'title': title,
      'notes': notes,
      'due_at': dueAt?.toIso8601String(),
      'is_done': isDone ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  TaskItem copyWith({
    int? id,
    bool? clearId,
    int? projectId,
    String? title,
    String? notes,
    DateTime? dueAt,
    bool? clearDueAt,
    bool? isDone,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskItem(
      id: clearId == true ? null : (id ?? this.id),
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      dueAt: clearDueAt == true ? null : (dueAt ?? this.dueAt),
      isDone: isDone ?? this.isDone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static DateTime? _fromIso(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    return DateTime.parse(value);
  }
}
