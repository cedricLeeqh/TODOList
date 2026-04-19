import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:todo_list/data/app_database.dart';
import 'package:todo_list/data/task_repository.dart';
import 'package:todo_list/models/task_item.dart';
import 'package:todo_list/services/task_reminder_scheduler.dart';
import 'package:todo_list/state/todo_app_state.dart';

class _FakeReminderScheduler implements TaskReminderScheduler {
  final List<int> scheduledTaskIds = <int>[];
  final List<int> cancelledTaskIds = <int>[];
  final List<int> shownTaskIds = <int>[];

  @override
  Future<int?> initialize({
    required Future<TaskItem?> Function(int taskId) taskLookup,
    required void Function(int taskId) onTaskActivated,
  }) async {
    return null;
  }

  @override
  Future<void> scheduleTask(TaskItem task) async {
    final taskId = task.id;
    if (taskId != null) {
      scheduledTaskIds.add(taskId);
    }
  }

  @override
  Future<void> showDueTask(TaskItem task) async {
    final taskId = task.id;
    if (taskId != null) {
      shownTaskIds.add(taskId);
    }
  }

  @override
  Future<void> cancelTask(int taskId) async {
    cancelledTaskIds.add(taskId);
  }

  @override
  Future<void> syncTasks(Iterable<TaskItem> tasks) async {
    for (final task in tasks) {
      await scheduleTask(task);
    }
  }
}

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  group('TodoAppState', () {
    late AppDatabase database;
    late TaskRepository repository;
    late _FakeReminderScheduler reminders;
    late TodoAppState state;

    setUp(() {
      database = AppDatabase(pathProvider: () async => inMemoryDatabasePath);
      repository = TaskRepository(database);
      reminders = _FakeReminderScheduler();
      state = TodoAppState(repository, reminderScheduler: reminders);
    });

    tearDown(() async {
      state.dispose();
      await database.close();
    });

    test('filters visible tasks by search, open, today, and overdue', () async {
      await state.initialize();
      await state.createTask(title: 'Write launch notes');
      await state.createTask(
        title: 'Pay invoice',
        dueAt: DateTime.now().subtract(const Duration(hours: 2)),
      );
      await state.createTask(
        title: 'Review roadmap',
        dueAt: DateTime.now().add(const Duration(hours: 2)),
      );
      final launchNotes = state.tasks.firstWhere(
        (task) => task.title == 'Write launch notes',
      );
      await state.toggleTaskDone(launchNotes, true);

      state.setSearchQuery('invoice');
      expect(state.visibleTasks.single.title, 'Pay invoice');

      state.setSearchQuery('');
      state.setFilter(TaskListFilter.open);
      expect(state.visibleTasks.every((task) => !task.isDone), isTrue);

      state.setFilter(TaskListFilter.today);
      expect(
        state.visibleTasks.map((task) => task.title),
        contains('Review roadmap'),
      );

      state.setFilter(TaskListFilter.overdue);
      expect(state.visibleTasks.single.title, 'Pay invoice');
    });

    test('schedules reminders when tasks are created and saved', () async {
      await state.initialize();

      await state.createTask(
        title: 'Future task',
        dueAt: DateTime.now().add(const Duration(hours: 1)),
      );
      expect(reminders.scheduledTaskIds, isNotEmpty);

      final task = state.selectedTask!;
      await state.saveTask(task.copyWith(title: 'Updated future task'));
      expect(reminders.scheduledTaskIds.last, task.id);

      await state.deleteTask(task);
      expect(reminders.cancelledTaskIds, contains(task.id));
    });

    test('shows due reminders while the app is running', () async {
      await state.initialize();

      await state.createTask(
        title: 'Due fallback task',
        dueAt: DateTime.now().subtract(const Duration(minutes: 1)),
      );

      await state.checkDueRemindersNow();

      expect(reminders.shownTaskIds, contains(state.selectedTaskId));
      expect(state.activeReminder?.title, 'Due fallback task');
    });

    test('delays a task by the selected duration unit', () async {
      await state.initialize();
      final deadline = DateTime(2026, 4, 20, 10, 0);

      await state.createTask(title: 'Delay me', dueAt: deadline);
      final task = state.selectedTask!;

      await state.delayTask(
        task,
        value: 1,
        unit: TaskDurationUnit.week,
      );

      expect(state.selectedTask?.dueAt, DateTime(2026, 4, 27, 10, 0));
    });
  });
}
