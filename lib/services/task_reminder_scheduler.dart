import '../models/task_item.dart';

abstract class TaskReminderScheduler {
  Future<int?> initialize({
    required Future<TaskItem?> Function(int taskId) taskLookup,
    required void Function(int taskId) onTaskActivated,
  });

  Future<void> scheduleTask(TaskItem task);

  Future<void> showDueTask(TaskItem task);

  Future<void> cancelTask(int taskId);

  Future<void> syncTasks(Iterable<TaskItem> tasks);
}

class NoopTaskReminderScheduler implements TaskReminderScheduler {
  const NoopTaskReminderScheduler();

  @override
  Future<int?> initialize({
    required Future<TaskItem?> Function(int taskId) taskLookup,
    required void Function(int taskId) onTaskActivated,
  }) async {
    return null;
  }

  @override
  Future<void> scheduleTask(TaskItem task) async {}

  @override
  Future<void> showDueTask(TaskItem task) async {}

  @override
  Future<void> cancelTask(int taskId) async {}

  @override
  Future<void> syncTasks(Iterable<TaskItem> tasks) async {}
}
