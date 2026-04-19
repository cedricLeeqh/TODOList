import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/task_repository.dart';
import '../models/project.dart';
import '../models/task_item.dart';
import '../services/task_reminder_scheduler.dart';

enum TaskListFilter {
  all('All'),
  open('Open'),
  today('Today'),
  overdue('Overdue');

  const TaskListFilter(this.label);

  final String label;
}

class TodoAppState extends ChangeNotifier {
  TodoAppState(
    this._repository, {
    TaskReminderScheduler? reminderScheduler,
  }) : _reminderScheduler =
            reminderScheduler ?? const NoopTaskReminderScheduler();

  final TaskRepository _repository;
  final TaskReminderScheduler _reminderScheduler;

  List<Project> _projects = const [];
  List<TaskItem> _tasks = const [];
  int? _currentProjectId;
  int? _selectedTaskId;
  bool _isSidebarCollapsed = false;
  bool _isLoading = true;
  String _searchQuery = '';
  TaskListFilter _activeFilter = TaskListFilter.all;
  int? _pendingActivatedTaskId;

  List<Project> get projects => _projects;
  List<TaskItem> get tasks => _tasks;
  List<TaskItem> get visibleTasks => _applyTaskFilters(_tasks);
  int? get currentProjectId => _currentProjectId;
  int? get selectedTaskId => _selectedTaskId;
  bool get isSidebarCollapsed => _isSidebarCollapsed;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  TaskListFilter get activeFilter => _activeFilter;

  Project? get currentProject {
    final projectId = _currentProjectId;
    if (projectId == null) {
      return null;
    }
    return _firstWhereOrNull(_projects, (project) => project.id == projectId);
  }

  TaskItem? get selectedTask {
    final taskId = _selectedTaskId;
    if (taskId == null) {
      return null;
    }
    return _firstWhereOrNull(_tasks, (task) => task.id == taskId);
  }

  int get openTaskCount => _tasks.where((task) => !task.isDone).length;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    _projects = await _repository.loadProjects();
    _currentProjectId = _projects.isNotEmpty ? _projects.first.id : null;
    _pendingActivatedTaskId = await _reminderScheduler.initialize(
      taskLookup: _repository.loadTaskById,
      onTaskActivated: _activateTaskFromReminder,
    );
    await _reloadTasks();
    await _syncReminders();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> selectProject(int projectId) async {
    if (_currentProjectId == projectId) {
      return;
    }
    _currentProjectId = projectId;
    _selectedTaskId = null;
    _isLoading = true;
    notifyListeners();
    await _reloadTasks();
    _isLoading = false;
    notifyListeners();
  }

  void selectTask(int? taskId) {
    _selectedTaskId = taskId;
    notifyListeners();
  }

  Future<void> activateTaskById(int taskId) async {
    final task = await _repository.loadTaskById(taskId);
    if (task == null) {
      return;
    }

    if (_currentProjectId != task.projectId) {
      _currentProjectId = task.projectId;
      _isLoading = true;
      notifyListeners();
      await _reloadTasks(selectedTaskId: task.id);
      _isLoading = false;
    } else {
      _selectedTaskId = task.id;
    }

    notifyListeners();
  }

  void toggleSidebar() {
    _isSidebarCollapsed = !_isSidebarCollapsed;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) {
      return;
    }
    _searchQuery = value;
    _ensureSelectionStillVisible();
    notifyListeners();
  }

  void setFilter(TaskListFilter filter) {
    if (_activeFilter == filter) {
      return;
    }
    _activeFilter = filter;
    _ensureSelectionStillVisible();
    notifyListeners();
  }

  Future<void> createTask({
    String? title,
    DateTime? dueAt,
  }) async {
    final projectId = _currentProjectId;
    if (projectId == null) {
      return;
    }
    final now = DateTime.now();
    final createdTask = await _repository.createTask(
      TaskItem(
        projectId: projectId,
        title: _defaultTaskTitle(title),
        notes: '',
        dueAt: dueAt,
        isDone: false,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await _reminderScheduler.scheduleTask(createdTask);
    await _reloadTasks(selectedTaskId: createdTask.id);
    notifyListeners();
  }

  Future<void> saveTask(TaskItem task) async {
    final updated = task.copyWith(updatedAt: DateTime.now());
    if (updated.id == null) {
      final created = await _repository.createTask(updated);
      await _reminderScheduler.scheduleTask(created);
      await _reloadTasks(selectedTaskId: created.id);
    } else {
      await _repository.updateTask(updated);
      await _reminderScheduler.scheduleTask(updated);
      await _reloadTasks(selectedTaskId: updated.id);
    }
    notifyListeners();
  }

  Future<TaskItem?> deleteTask(TaskItem task) async {
    final taskId = task.id;
    if (taskId == null) {
      return null;
    }

    await _repository.deleteTask(taskId);
    await _reminderScheduler.cancelTask(taskId);
    if (_selectedTaskId == taskId) {
      _selectedTaskId = null;
    }
    await _reloadTasks();
    notifyListeners();
    return task;
  }

  Future<void> deleteSelectedTask() async {
    final task = selectedTask;
    if (task == null) {
      return;
    }
    await deleteTask(task);
  }

  Future<void> restoreDeletedTask(TaskItem task) async {
    final restored = await _repository.createTask(
      task.copyWith(
        clearId: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
    await _reminderScheduler.scheduleTask(restored);
    await _reloadTasks(selectedTaskId: restored.id);
    notifyListeners();
  }

  Future<void> toggleTaskDone(TaskItem task, bool isDone) async {
    await saveTask(task.copyWith(isDone: isDone));
  }

  Future<void> toggleSelectedTaskDone() async {
    final task = selectedTask;
    if (task == null) {
      return;
    }
    await toggleTaskDone(task, !task.isDone);
  }

  Future<void> focusSearchRequested() async {
    notifyListeners();
  }

  Future<void> _reloadTasks({int? selectedTaskId}) async {
    final projectId = _currentProjectId;
    if (projectId == null) {
      _tasks = const [];
      _selectedTaskId = null;
      return;
    }
    _tasks = await _repository.loadTasks(projectId);
    _ensureSelectionStillVisible(selectedTaskId: selectedTaskId);
    _applyPendingActivation();
  }

  Future<void> _syncReminders() async {
    final allTasks = await _repository.loadAllTasks();
    await _reminderScheduler.syncTasks(allTasks);
  }

  void _ensureSelectionStillVisible({int? selectedTaskId}) {
    if (_tasks.isEmpty) {
      _selectedTaskId = null;
      return;
    }

    final availableTasks = visibleTasks;
    if (availableTasks.isEmpty) {
      _selectedTaskId = null;
      return;
    }

    final desiredSelection = selectedTaskId ?? _selectedTaskId;
    final existing = _firstWhereOrNull(
      availableTasks,
      (task) => task.id == desiredSelection,
    );
    _selectedTaskId = existing?.id ?? availableTasks.first.id;
  }

  void _applyPendingActivation() {
    final taskId = _pendingActivatedTaskId;
    if (taskId == null) {
      return;
    }

    final matchingTask = _firstWhereOrNull(_tasks, (task) => task.id == taskId);
    if (matchingTask != null) {
      _selectedTaskId = matchingTask.id;
      _pendingActivatedTaskId = null;
    }
  }

  List<TaskItem> _applyTaskFilters(List<TaskItem> source) {
    final query = _searchQuery.trim().toLowerCase();
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final tomorrowStart = todayStart.add(const Duration(days: 1));

    return source.where((task) {
      if (query.isNotEmpty) {
        final haystack = '${task.title}\n${task.notes}'.toLowerCase();
        if (!haystack.contains(query)) {
          return false;
        }
      }

      switch (_activeFilter) {
        case TaskListFilter.all:
          return true;
        case TaskListFilter.open:
          return !task.isDone;
        case TaskListFilter.today:
          final dueAt = task.dueAt;
          return dueAt != null &&
              !task.isDone &&
              !dueAt.isBefore(todayStart) &&
              dueAt.isBefore(tomorrowStart);
        case TaskListFilter.overdue:
          final dueAt = task.dueAt;
          return dueAt != null && !task.isDone && dueAt.isBefore(now);
      }
    }).toList(growable: false);
  }

  void _activateTaskFromReminder(int taskId) {
    _pendingActivatedTaskId = taskId;
    unawaited(activateTaskById(taskId));
  }

  String _defaultTaskTitle(String? title) {
    final trimmed = title?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return 'New Task';
    }
    return trimmed;
  }

  T? _firstWhereOrNull<T>(Iterable<T> items, bool Function(T item) test) {
    for (final item in items) {
      if (test(item)) {
        return item;
      }
    }
    return null;
  }
}
