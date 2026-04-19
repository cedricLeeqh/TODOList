import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

typedef DatabasePathProvider = Future<String> Function();

class AppDatabase {
  AppDatabase({DatabasePathProvider? pathProvider})
      : _pathProvider = pathProvider ?? _defaultPathProvider;

  static const String databaseName = 'todo_list.db';
  final DatabasePathProvider _pathProvider;

  Database? _database;

  Future<Database> open() async {
    if (_database != null) {
      return _database!;
    }

    final path = await _pathProvider();
    _database = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE projects (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              color INTEGER NOT NULL,
              sort_order INTEGER NOT NULL
            )
          ''');

          await db.execute('''
            CREATE TABLE tasks (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              project_id INTEGER NOT NULL,
              title TEXT NOT NULL,
              notes TEXT NOT NULL DEFAULT '',
              due_at TEXT,
              priority TEXT NOT NULL DEFAULT 'normal',
              planned_minutes INTEGER NOT NULL DEFAULT 60,
              is_done INTEGER NOT NULL DEFAULT 0,
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              FOREIGN KEY(project_id) REFERENCES projects(id)
            )
          ''');
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute(
              "ALTER TABLE tasks ADD COLUMN priority TEXT NOT NULL DEFAULT 'normal'",
            );
            await db.execute(
              'ALTER TABLE tasks ADD COLUMN planned_minutes INTEGER NOT NULL DEFAULT 60',
            );
          }
        },
      ),
    );
    return _database!;
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null) {
      await db.close();
    }
  }

  static Future<String> _defaultPathProvider() async {
    final appSupportDirectory = await getApplicationSupportDirectory();
    final dbDirectory = Directory(p.join(appSupportDirectory.path, 'TodoList'));
    if (!await dbDirectory.exists()) {
      await dbDirectory.create(recursive: true);
    }
    return p.join(dbDirectory.path, databaseName);
  }
}
