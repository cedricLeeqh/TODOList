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
      orderBy: 'is_done ASC, due_at IS NULL ASC, due_at ASC, updated_at DESC',
    );
    return rows.map(TaskItem.fromMap).toList();
  }

  Future<List<TaskItem>> loadAllTasks() async {
    final db = await _database.open();
    final rows = await db.query(
      'tasks',
      orderBy:
          'project_id ASC, is_done ASC, due_at IS NULL ASC, due_at ASC, updated_at DESC',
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
    return task.copyWith(id: id);
  }

  Future<void> updateTask(TaskItem task) async {
    final db = await _database.open();
    await db.update(
      'tasks',
      task.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [task.id],
    );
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
}
