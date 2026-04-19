import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:todo_list/data/app_database.dart';
import 'package:todo_list/data/task_repository.dart';
import 'package:todo_list/models/task_item.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  group('TaskRepository', () {
    late AppDatabase database;
    late TaskRepository repository;

    setUp(() {
      database = AppDatabase(pathProvider: () async => inMemoryDatabasePath);
      repository = TaskRepository(database);
    });

    tearDown(() async {
      await database.close();
    });

    test('creates a default project on first load', () async {
      final projects = await repository.loadProjects();

      expect(projects, hasLength(1));
      expect(projects.first.name, 'Personal');
      expect(projects.first.color, const Color(0xFF007AFF));
    });

    test('persists CRUD operations for tasks', () async {
      final projects = await repository.loadProjects();
      final projectId = projects.first.id;
      final now = DateTime(2026, 4, 19, 10, 0);

      final created = await repository.createTask(
        TaskItem(
          projectId: projectId,
          title: 'Write prototype',
          notes: 'Split view shell',
          dueAt: now,
          isDone: false,
          createdAt: now,
          updatedAt: now,
        ),
      );

      var tasks = await repository.loadTasks(projectId);
      expect(tasks, hasLength(1));
      expect(tasks.first.title, 'Write prototype');

      await repository.updateTask(
        created.copyWith(
          title: 'Write M1 prototype',
          notes: 'Sidebar and details panel',
          isDone: true,
          updatedAt: now.add(const Duration(hours: 1)),
        ),
      );

      tasks = await repository.loadTasks(projectId);
      expect(tasks.single.title, 'Write M1 prototype');
      expect(tasks.single.isDone, isTrue);

      await repository.deleteTask(tasks.single.id!);
      tasks = await repository.loadTasks(projectId);
      expect(tasks, isEmpty);
    });

    test('orders by priority and pushes lower-priority deadlines back',
        () async {
      final projects = await repository.loadProjects();
      final projectId = projects.first.id;
      final now = DateTime(2026, 4, 19, 10, 0);

      final normal = await repository.createTask(
        TaskItem(
          projectId: projectId,
          title: 'Normal task',
          notes: '',
          dueAt: DateTime(2026, 4, 20, 12, 0),
          priority: TaskPriority.normal,
          plannedMinutes: 60,
          isDone: false,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final high = await repository.createTask(
        TaskItem(
          projectId: projectId,
          title: 'High task',
          notes: '',
          dueAt: DateTime(2026, 4, 20, 11, 0),
          priority: TaskPriority.high,
          plannedMinutes: 90,
          isDone: false,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final tasks = await repository.loadTasks(projectId);
      expect(tasks.first.id, high.id);
      expect(tasks[1].id, normal.id);
      expect(tasks[1].dueAt, DateTime(2026, 4, 20, 13, 30));
    });

    test('delaying a higher-priority task can push lower-priority deadlines',
        () async {
      final projects = await repository.loadProjects();
      final projectId = projects.first.id;
      final now = DateTime(2026, 4, 19, 10, 0);

      final normal = await repository.createTask(
        TaskItem(
          projectId: projectId,
          title: 'Normal task',
          notes: '',
          dueAt: DateTime(2026, 4, 20, 12, 0),
          priority: TaskPriority.normal,
          plannedMinutes: 60,
          isDone: false,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final high = await repository.createTask(
        TaskItem(
          projectId: projectId,
          title: 'High task',
          notes: '',
          dueAt: DateTime(2026, 4, 20, 10, 0),
          priority: TaskPriority.high,
          plannedMinutes: 120,
          isDone: false,
          createdAt: now,
          updatedAt: now,
        ),
      );

      await repository.updateTask(
        high.copyWith(dueAt: DateTime(2026, 4, 20, 13, 0)),
        previousTask: high,
      );

      final delayedNormal = await repository.loadTaskById(normal.id!);
      expect(delayedNormal?.dueAt, DateTime(2026, 4, 20, 16, 0));
    });
  });
}
