import 'package:flutter/foundation.dart';

import '../data/task_repository.dart';
import '../models/project.dart';
import '../models/task_item.dart';

class TodoAppState extends ChangeNotifier {
  TodoAppState(this._repository);

  final TaskRepository _repository;

  List<Project> _projects = const [];
  List<TaskItem> _tasks = const [];
  int? _currentProjectId;
  int? _selectedTaskId;
  bool _isSidebarCollapsed = false;
  bool _isLoading = true;

  List<Project> get projects => _projects;
  List<TaskItem> get tasks => _tasks;
  int? get currentProjectId => _currentProjectId;
  int? get selectedTaskId => _selectedTaskId;
  bool get isSidebarCollapsed => _isSidebarCollapsed;
  bool get isLoading => _isLoading;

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

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    _projects = await _repository.loadProjects();
    _currentProjectId = _projects.isNotEmpty ? _projects.first.id : null;
    await _reloadTasks();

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

  void toggleSidebar() {
    _isSidebarCollapsed = !_isSidebarCollapsed;
    notifyListeners();
  }

  Future<void> createTask() async {
    final projectId = _currentProjectId;
    if (projectId == null) {
      return;
    }
    final now = DateTime.now();
    final createdTask = await _repository.createTask(
      TaskItem(
        projectId: projectId,
        title: 'New Task',
        notes: '',
        dueAt: null,
        isDone: false,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await _reloadTasks(selectedTaskId: createdTask.id);
    notifyListeners();
  }

  Future<void> saveTask(TaskItem task) async {
    final updated = task.copyWith(updatedAt: DateTime.now());
    if (updated.id == null) {
      final created = await _repository.createTask(updated);
      await _reloadTasks(selectedTaskId: created.id);
    } else {
      await _repository.updateTask(updated);
      await _reloadTasks(selectedTaskId: updated.id);
    }
    notifyListeners();
  }

  Future<void> deleteSelectedTask() async {
    final taskId = _selectedTaskId;
    if (taskId == null) {
      return;
    }
    await _repository.deleteTask(taskId);
    _selectedTaskId = null;
    await _reloadTasks();
    notifyListeners();
  }

  Future<void> toggleTaskDone(TaskItem task, bool isDone) async {
    await saveTask(task.copyWith(isDone: isDone));
  }

  Future<void> _reloadTasks({int? selectedTaskId}) async {
    final projectId = _currentProjectId;
    if (projectId == null) {
      _tasks = const [];
      _selectedTaskId = null;
      return;
    }
    _tasks = await _repository.loadTasks(projectId);
    if (_tasks.isEmpty) {
      _selectedTaskId = null;
      return;
    }

    final desiredSelection = selectedTaskId ?? _selectedTaskId;
    final existing = _firstWhereOrNull(_tasks, (task) => task.id == desiredSelection);
    _selectedTaskId = existing?.id ?? _tasks.first.id;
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
