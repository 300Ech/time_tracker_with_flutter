import 'package:flutter/foundation.dart';
import '../models/task_model.dart';
import 'package:localstorage/localstorage.dart';
import 'dart:convert';

class TaskProvider with ChangeNotifier {
  final LocalStorage storage;
  List<Task> _tasks = [];

  List<Task> get tasks => _tasks;

  TaskProvider(this.storage) {
    _loadTasksFromStorage();
  }

  Future<void> _loadTasksFromStorage() async {
    var storedTasks = storage.getItem('tasks');
    if (storedTasks != null) {
      _tasks = List<Task>.from(
        (storedTasks as List).map((item) => Task.fromJson(item)),
      );
      notifyListeners();
    }
  }

  void _saveTasksToStorage() {
    storage.setItem(
      'tasks',
      jsonEncode(_tasks.map((t) => t.toJson()).toList()),
    );
  }

  // Add a task
  void addTask(Task task) {
    _tasks.add(task);
    _saveTasksToStorage();
    notifyListeners();
  }

  // Delete a task by index
  void deleteTask(int index) {
    if (index >= 0 && index < _tasks.length) {
      _tasks.removeAt(index);
      _saveTasksToStorage();
      notifyListeners();
    }
  }

  // Delete a task by id
  void deleteTaskById(String id) {
    _tasks.removeWhere((task) => task.id == id);
    _saveTasksToStorage();
    notifyListeners();
  }

  // Update a task
  void updateTask(String id, Task updatedTask) {
    int index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      _saveTasksToStorage();
      notifyListeners();
    }
  }

  // Get task by id
  Task? getTaskById(String id) {
    try {
      return _tasks.firstWhere((task) => task.id == id);
    } catch (e) {
      return null;
    }
  }
}
