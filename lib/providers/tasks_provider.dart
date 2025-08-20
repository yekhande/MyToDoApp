// lib/providers/tasks_provider.dart
// This file contains the StateNotifier for the task list.

import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';

/// A provider for the list of tasks.
final tasksProvider = StateNotifierProvider<TasksNotifier, List<Task>>((ref) {
  return TasksNotifier();
});

/// Manages the state of the task list.
class TasksNotifier extends StateNotifier<List<Task>> {
  TasksNotifier() : super([]) {
    _loadTasks();
  }

  // Persists the task list to SharedPreferences.
  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final taskJsonList = state.map((task) => task.toJson()).toList();
    await prefs.setString('tasks', jsonEncode(taskJsonList));
  }

  // Loads the task list from SharedPreferences.
  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final taskJson = prefs.getString('tasks');
    if (taskJson != null) {
      final List<dynamic> taskList = jsonDecode(taskJson);
      state = taskList.map((json) => Task.fromJson(json)).toList();
    }
  }

  /// Adds a new task to the list.
  void addTask(String title) {
    if (title.trim().isNotEmpty) {
      final newTask = Task(
        id: uuid.v4(),
        title: title,
        createdAt: DateTime.now(),
        status: 'Uncompleted',
      );
      state = [...state, newTask];
      _saveTasks();
    }
  }

  /// Toggles the completion status of a task.
  void toggleTaskCompletion(String id) {
    state = [
      for (final task in state)
        if (task.id == id)
          Task(
            id: task.id,
            title: task.title,
            isCompleted: !task.isCompleted,
            createdAt: task.createdAt,
            completedAt: !task.isCompleted
                ? DateTime.now()
                : null, // Set completedAt timestamp
            status: !task.isCompleted
                ? 'Completed'
                : 'Uncompleted', // Update status
          )
        else
          task,
    ];
    _saveTasks();
  }

  /// Deletes a task from the list.
  void deleteTask(String id) {
    state = state.where((task) => task.id != id).toList();
    _saveTasks();
  }
}
