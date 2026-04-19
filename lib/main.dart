import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'data/app_database.dart';
import 'data/task_repository.dart';
import 'services/local_notification_task_scheduler.dart';
import 'state/todo_app_state.dart';
import 'ui/todo_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  final appState = TodoAppState(
    TaskRepository(AppDatabase()),
    reminderScheduler: LocalNotificationTaskScheduler(),
  );
  await appState.initialize();

  runApp(
    ChangeNotifierProvider<TodoAppState>.value(
      value: appState,
      child: const TodoApp(),
    ),
  );
}
