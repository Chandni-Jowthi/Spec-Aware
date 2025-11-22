import 'package:flutter/foundation.dart';
import '../models/task_model.dart';
import '../services/firestore_service.dart';

class TaskProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<TaskModel> _tasks = [];
  bool _isLoading = false;
  String? _error;

  List<TaskModel> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Get tasks by time of day
  List<TaskModel> getTasksByTimeOfDay(String timeOfDay) {
    return _tasks.where((task) => task.timeOfDay == timeOfDay).toList();
  }

  // Get completed tasks count
  int get completedTasksCount =>
      _tasks.where((task) => task.isCompleted).length;

  // Get total tasks count
  int get totalTasksCount => _tasks.length;

  // Get completion percentage
  double get completionPercentage =>
      totalTasksCount > 0 ? (completedTasksCount / totalTasksCount) * 100 : 0;

  // Load user tasks
  void loadUserTasks(String userId) {
    _firestoreService
        .getUserTasks(userId)
        .listen(
          (tasks) {
            _tasks = tasks;
            notifyListeners();
          },
          onError: (error) {
            _error = error.toString();
            notifyListeners();
          },
        );
  }

  // Create task
  Future<bool> createTask(TaskModel task) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firestoreService.createTask(task);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Toggle task completion
  Future<bool> toggleTaskCompletion(String taskId, bool isCompleted) async {
    try {
      await _firestoreService.toggleTaskCompletion(taskId, isCompleted);

      // Update local state
      final index = _tasks.indexWhere((task) => task.id == taskId);
      if (index != -1) {
        _tasks[index] = _tasks[index].copyWith(
          isCompleted: isCompleted,
          completedAt: isCompleted ? DateTime.now() : null,
        );
        notifyListeners();
      }

      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Update task
  Future<bool> updateTask(String taskId, Map<String, dynamic> updates) async {
    try {
      await _firestoreService.updateTask(taskId, updates);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Delete task
  Future<bool> deleteTask(String taskId) async {
    try {
      await _firestoreService.deleteTask(taskId);
      _tasks.removeWhere((task) => task.id == taskId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Get today's tasks
  List<TaskModel> get todaysTasks {
    final now = DateTime.now();
    return _tasks.where((task) {
      if (task.completedAt != null) {
        return task.completedAt!.year == now.year &&
            task.completedAt!.month == now.month &&
            task.completedAt!.day == now.day;
      }
      return !task.isCompleted;
    }).toList();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
