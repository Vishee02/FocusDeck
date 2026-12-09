import 'package:flutter/foundation.dart';

import '../models/task_model.dart';
import '../services/storage_service.dart';

/// Central state manager for student tasks and productivity metrics.
///
/// Keeps all CRUD business logic, sorting, filtering, and persistence outside
/// UI widgets so screens remain focused purely on presentation.
class TaskProvider extends ChangeNotifier {
  TaskProvider({StorageService? storageService})
    : _storageService = storageService ?? StorageService();

  final StorageService _storageService;

  List<Task> _tasks = [];
  bool _isLoaded = false;
  int _idCounter = 0;

  /// Unmodifiable view of all stored tasks.
  List<Task> get tasks => List.unmodifiable(_tasks);

  /// Whether the initial load from local storage has completed.
  bool get isLoaded => _isLoaded;

  /// Total number of tasks.
  int get totalTasks => _tasks.length;

  /// Number of completed tasks.
  int get completedTasks => _tasks.where((task) => task.isCompleted).length;

  /// Number of pending tasks.
  int get pendingTasks => _tasks.where((task) => !task.isCompleted).length;

  /// Number of pending tasks whose deadline has already passed.
  int get overdueTasks => _tasks.where((task) => task.isOverdue).length;

  /// Completion ratio clamped between 0.0 and 1.0, safe when there are 0 tasks.
  double get completionProgress {
    if (_tasks.isEmpty) {
      return 0.0;
    }
    return (completedTasks / totalTasks).clamp(0.0, 1.0);
  }

  /// Integer completion percentage (0 to 100), safe when there are 0 tasks.
  int get completionPercentage => (completionProgress * 100).round();

  /// Pending tasks sorted by earliest deadline first (overdue tasks appear first).
  List<Task> get upcomingDeadlines {
    final pending = _tasks.where((task) => !task.isCompleted).toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
    return List.unmodifiable(pending);
  }

  /// Returns tasks matching [filter], sorting pending tasks by nearest deadline.
  List<Task> filteredTasks(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.pending:
        return upcomingDeadlines;
      case TaskFilter.completed:
        final completed = _tasks.where((task) => task.isCompleted).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return List.unmodifiable(completed);
      case TaskFilter.all:
        final pending = _tasks.where((task) => !task.isCompleted).toList()
          ..sort((a, b) => a.deadline.compareTo(b.deadline));
        final completed = _tasks.where((task) => task.isCompleted).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return List.unmodifiable([...pending, ...completed]);
    }
  }

  /// Loads persisted tasks from `SharedPreferences` on startup.
  Future<void> loadTasks() async {
    _tasks = await _storageService.loadTasks();
    _isLoaded = true;
    notifyListeners();
  }

  /// Creates a new task, saves the updated list locally, and notifies the UI.
  Future<void> addTask({
    required String title,
    String description = '',
    required String subject,
    required TaskPriority priority,
    required DateTime deadline,
  }) async {
    final now = DateTime.now();
    final newTask = Task(
      id: 'task_${now.microsecondsSinceEpoch}_${_idCounter++}',
      title: title.trim(),
      description: description.trim(),
      subject: subject.trim(),
      priority: priority,
      deadline: deadline,
      createdAt: now,
    );

    _tasks = [..._tasks, newTask];
    notifyListeners();
    await _storageService.saveTasks(_tasks);
  }

  /// Updates an existing task matching [updatedTask.id] and persists changes.
  Future<void> updateTask(Task updatedTask) async {
    final index = _tasks.indexWhere((task) => task.id == updatedTask.id);
    if (index == -1) {
      return;
    }

    final updatedList = [..._tasks];
    updatedList[index] = updatedTask.copyWith(
      title: updatedTask.title.trim(),
      description: updatedTask.description.trim(),
      subject: updatedTask.subject.trim(),
    );
    _tasks = updatedList;
    notifyListeners();
    await _storageService.saveTasks(_tasks);
  }

  /// Removes the task with [id] and persists the updated list locally.
  Future<void> deleteTask(String id) async {
    final originalLength = _tasks.length;
    _tasks = _tasks.where((task) => task.id != id).toList();
    if (_tasks.length == originalLength) {
      return;
    }
    notifyListeners();
    await _storageService.saveTasks(_tasks);
  }

  /// Flips a task's completion status between pending and completed.
  Future<void> toggleTaskStatus(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) {
      return;
    }

    final current = _tasks[index];
    final updatedList = [..._tasks];
    updatedList[index] = current.copyWith(isCompleted: !current.isCompleted);
    _tasks = updatedList;
    notifyListeners();
    await _storageService.saveTasks(_tasks);
  }
}
