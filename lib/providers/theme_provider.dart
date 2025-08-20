// This file contains the StateProvider for the theme mode.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../screens/completed_task_screen.dart';
import '../screens/uncompleted_task_screen.dart';
// lib/providers/theme_provider.dart
// This file contains the StateProvider for the theme mode.

final themeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);

// lib/screens/tasks_screen.dart
// The main screen with tabs for tasks.

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My To-Do List'),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(
                themeMode == ThemeMode.light
                    ? Icons.light_mode
                    : Icons.dark_mode,
              ),
              onPressed: () {
                ref
                    .read(themeProvider.notifier)
                    .state = themeMode == ThemeMode.light
                    ? ThemeMode.dark
                    : ThemeMode.light;
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Uncompleted'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [UncompletedTasksScreen(), CompletedTasksScreen()],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.pushNamed(context, '/addTask');
          },
          tooltip: 'Add Task',
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
