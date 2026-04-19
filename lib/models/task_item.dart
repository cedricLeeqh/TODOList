enum TaskPriority {
  urgent('urgent', '紧急', 3),
  high('high', '高级', 2),
  normal('normal', '普通', 1);

  const TaskPriority(this.storageValue, this.label, this.rank);

  final String storageValue;
  final String label;
  final int rank;

  bool outranks(TaskPriority other) => rank > other.rank;

  static TaskPriority fromStorage(String? value) {
    for (final priority in TaskPriority.values) {
      if (priority.storageValue == value) {
        return priority;
      }
    }
    return TaskPriority.normal;
  }
}

enum TaskDurationUnit {
  hour('小时', 60),
  day('天', 24 * 60),
  week('周', 7 * 24 * 60),
  month('月', 30 * 24 * 60);

  const TaskDurationUnit(this.label, this.minutes);

  final String label;
  final int minutes;

  Duration toDuration(int value) {
    return Duration(minutes: value.clamp(1, 999) * minutes);
  }

  static TaskDurationUnit bestFitForMinutes(int minutes) {
    if (minutes >= TaskDurationUnit.month.minutes &&
        minutes % TaskDurationUnit.month.minutes == 0) {
      return TaskDurationUnit.month;
    }
    if (minutes >= TaskDurationUnit.week.minutes &&
        minutes % TaskDurationUnit.week.minutes == 0) {
      return TaskDurationUnit.week;
    }
    if (minutes >= TaskDurationUnit.day.minutes &&
        minutes % TaskDurationUnit.day.minutes == 0) {
      return TaskDurationUnit.day;
    }
    return TaskDurationUnit.hour;
  }
}

class TaskItem {
  const TaskItem({
    this.id,
    required this.projectId,
    required this.title,
    required this.notes,
    required this.dueAt,
    this.priority = TaskPriority.normal,
    this.plannedMinutes = 60,
    required this.isDone,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final int projectId;
  final String title;
  final String notes;
  final DateTime? dueAt;
  final TaskPriority priority;
  final int plannedMinutes;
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
      priority: TaskPriority.fromStorage(map['priority'] as String?),
      plannedMinutes: map['planned_minutes'] as int? ?? 60,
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
      'priority': priority.storageValue,
      'planned_minutes': plannedMinutes,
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
    TaskPriority? priority,
    int? plannedMinutes,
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
      priority: priority ?? this.priority,
      plannedMinutes: plannedMinutes ?? this.plannedMinutes,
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
