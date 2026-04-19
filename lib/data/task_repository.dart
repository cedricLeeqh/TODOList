import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/project.dart';
import '../models/task_item.dart';
import 'app_database.dart';

class TaskRepository {
  TaskRepository(this._database);

  static const Project defaultProjectSeed = Project(
    id: 1,
    name: 'Personal',
    color: Color(0xFF007AFF),
    sortOrder: 0,
  );

  final AppDatabase _database;

  Future<List<Project>> loadProjects() async {
    final db = await _database.open();
    await _ensureDefaultProject(db);

    final rows = await db.query(
      'projects',
      orderBy: 'sort_order ASC, id ASC',
    );
    return rows.map(Project.fromMap).toList();
  }

  Future<List<TaskItem>> loadTasks(int projectId) async {
    final db = await _database.open();
    final rows = await db.query(
      'tasks',
      where: 'project_id = ?',
      whereArgs: [projectId],
      orderBy:
          "is_done ASC, CASE priority WHEN 'urgent' THEN 0 WHEN 'high' THEN 1 ELSE 2 END ASC, due_at IS NULL ASC, due_at ASC, updated_at DESC",
    );
    return rows.map(TaskItem.fromMap).toList();
  }

  Future<List<TaskItem>> loadAllTasks() async {
    final db = await _database.open();
    final rows = await db.query(
      'tasks',
      orderBy:
          "project_id ASC, is_done ASC, CASE priority WHEN 'urgent' THEN 0 WHEN 'high' THEN 1 ELSE 2 END ASC, due_at IS NULL ASC, due_at ASC, updated_at DESC",
    );
    return rows.map(TaskItem.fromMap).toList();
  }

  Future<TaskItem?> loadTaskById(int taskId) async {
    final db = await _database.open();
    final rows = await db.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [taskId],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return TaskItem.fromMap(rows.first);
  }

  Future<TaskItem> createTask(TaskItem task) async {
    final db = await _database.open();
    final id = await db.insert('tasks', task.toMap()..remove('id'));
    final created = task.copyWith(id: id);
    await _pushBackLowerPriorityDeadlines(db, created);
    return created;
  }

  Future<void> updateTask(TaskItem task, {TaskItem? previousTask}) async {
    final db = await _database.open();
    await db.update(
      'tasks',
      task.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [task.id],
    );
    if (_shouldApplyPriorityInsertion(task, previousTask)) {
      await _pushBackLowerPriorityDeadlines(db, task);
    }
  }

  Future<void> deleteTask(int taskId) async {
    final db = await _database.open();
    await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }

  Future<void> _ensureDefaultProject(Database db) async {
    final countRows =
        await db.rawQuery('SELECT COUNT(*) AS count FROM projects');
    final existing = (countRows.first['count'] as int?) ?? 0;
    if (existing > 0) {
      return;
    }

    await db.insert('projects', defaultProjectSeed.toMap()..remove('id'));
  }

  bool _shouldApplyPriorityInsertion(TaskItem task, TaskItem? previousTask) {
    if (task.dueAt == null || task.isDone) {
      return false;
    }
    if (previousTask == null) {
      return true;
    }
    if (previousTask.dueAt != task.dueAt ||
        previousTask.priority != task.priority ||
        previousTask.plannedMinutes != task.plannedMinutes) {
      return true;
    }
    return false;
  }

  Future<void> _pushBackLowerPriorityDeadlines(
    Database db,
    TaskItem insertedTask,
  ) async {
    final insertedTaskId = insertedTask.id;
    final deadline = insertedTask.dueAt;
    if (insertedTaskId == null ||
        deadline == null ||
        insertedTask.isDone ||
        insertedTask.priority == TaskPriority.normal) {
      return;
    }

    final delay = Duration(
        minutes: insertedTask.plannedMinutes
            .clamp(60, 999 * TaskDurationUnit.month.minutes));
    final rows = await db.query(
      'tasks',
      where:
          'project_id = ? AND id != ? AND is_done = 0 AND due_at IS NOT NULL',
      whereArgs: [insertedTask.projectId, insertedTaskId],
    );
    final lowerPriorityTasks = rows
        .map(TaskItem.fromMap)
        .where(
          (task) =>
              insertedTask.priority.outranks(task.priority) &&
              task.dueAt != null &&
              !task.dueAt!.isBefore(deadline),
        )
        .toList(growable: false);

    for (final task in lowerPriorityTasks) {
      await db.update(
        'tasks',
        task
            .copyWith(
              dueAt: task.dueAt!.add(delay),
              updatedAt: DateTime.now(),
            )
            .toMap()
          ..remove('id'),
        where: 'id = ?',
        whereArgs: [task.id],
      );
    }
  }
}
