import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/task_item.dart';
import 'task_reminder_scheduler.dart';

class LocalNotificationTaskScheduler implements TaskReminderScheduler {
  LocalNotificationTaskScheduler({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _appName = 'TodoList';
  static const _appUserModelId = 'TodoList.Desktop.Windows.1';
  static const _guid = '4f0d1cc0-58f2-4206-9f44-2d8fcf95d6a5';

  final FlutterLocalNotificationsPlugin _plugin;

  bool _initialized = false;
  Future<TaskItem?> Function(int taskId)? _taskLookup;
  void Function(int taskId)? _onTaskActivated;

  @override
  Future<int?> initialize({
    required Future<TaskItem?> Function(int taskId) taskLookup,
    required void Function(int taskId) onTaskActivated,
  }) async {
    _taskLookup = taskLookup;
    _onTaskActivated = onTaskActivated;

    if (!_initialized) {
      tz_data.initializeTimeZones();
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));

      await _plugin.initialize(
        settings: const InitializationSettings(
          windows: WindowsInitializationSettings(
            appName: _appName,
            appUserModelId: _appUserModelId,
            guid: _guid,
          ),
        ),
        onDidReceiveNotificationResponse: _handleNotificationResponse,
      );
      _initialized = true;
    }

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    final payload = launchDetails?.notificationResponse?.payload;
    return _taskIdFromPayload(payload);
  }

  @override
  Future<void> scheduleTask(TaskItem task) async {
    if (!_initialized || task.id == null) {
      return;
    }

    await cancelTask(task.id!);
    final dueAt = task.dueAt;
    if (dueAt == null || task.isDone || !dueAt.isAfter(DateTime.now())) {
      return;
    }

    final scheduledDate = tz.TZDateTime.from(dueAt, tz.local);
    await _plugin.zonedSchedule(
      id: task.id!,
      title: task.title,
      body: task.notes.isEmpty ? 'Reminder' : task.notes,
      scheduledDate: scheduledDate,
      notificationDetails: NotificationDetails(
        windows: WindowsNotificationDetails(
          subtitle: 'Due now',
          timestamp: dueAt,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: jsonEncode({'taskId': task.id}),
    );
  }

  @override
  Future<void> showDueTask(TaskItem task) async {
    if (!_initialized || task.id == null) {
      return;
    }

    await _plugin.show(
      id: task.id!,
      title: task.title,
      body: task.notes.isEmpty ? 'Reminder due now' : task.notes,
      notificationDetails: NotificationDetails(
        windows: WindowsNotificationDetails(
          subtitle: 'Due now',
          timestamp: DateTime.now(),
        ),
      ),
      payload: jsonEncode({'taskId': task.id}),
    );
  }

  @override
  Future<void> cancelTask(int taskId) async {
    if (!_initialized) {
      return;
    }
    await _plugin.cancel(id: taskId);
  }

  @override
  Future<void> syncTasks(Iterable<TaskItem> tasks) async {
    for (final task in tasks) {
      if (task.id == null) {
        continue;
      }
      await scheduleTask(task);
    }
  }

  Future<void> _handleNotificationResponse(
      NotificationResponse response) async {
    final taskId = _taskIdFromPayload(response.payload);
    if (taskId != null && await _taskLookup?.call(taskId) != null) {
      _onTaskActivated?.call(taskId);
    }
  }

  int? _taskIdFromPayload(String? payload) {
    if (payload == null || payload.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        final value = decoded['taskId'];
        if (value is int) {
          return value;
        }
        if (value is String) {
          return int.tryParse(value);
        }
      }
    } catch (_) {
      return null;
    }

    return null;
  }
}
