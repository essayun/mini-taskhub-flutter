import 'package:flutter/material.dart';
import 'package:mini_taskhub/models/task_model.dart';
import 'package:mini_taskhub/services/task_service.dart';
import 'package:mini_taskhub/services/auth_service.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = AuthService.currentUser;
      if (user != null) {
        _tasks = await TaskService.fetchTasks(user.id);
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTask(String title) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = AuthService.currentUser;
      if (user != null) {
        final newTask = await TaskService.addTask(title, user.id);
        _tasks = [newTask, ..._tasks];
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleTaskCompletion(Task task) async {
    final newCompletionStatus = !task.isCompleted;

    // Optimistic update
    final updatedTask = task.copyWith(isCompleted: newCompletionStatus);
    final taskIndex = _tasks.indexWhere((t) => t.id == task.id);
    if (taskIndex != -1) {
      _tasks[taskIndex] = updatedTask;
      notifyListeners();
    }

    try {
      await TaskService.updateTaskCompletion(task.id, newCompletionStatus);
    } catch (e) {
      // Revert on error
      if (taskIndex != -1) {
        _tasks[taskIndex] = task;
        notifyListeners();
      }
      _errorMessage = 'Failed to update task';
    }
  }

  Future<void> deleteTask(String taskId) async {
    // Store task for potential rollback
    final taskToDelete = _tasks.firstWhere((task) => task.id == taskId);
    _tasks.removeWhere((task) => task.id == taskId);
    notifyListeners();

    try {
      await TaskService.deleteTask(taskId);
    } catch (e) {
      // Revert on error
      _tasks.add(taskToDelete);
      _tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _errorMessage = 'Failed to delete task';
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
