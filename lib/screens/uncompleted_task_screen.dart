// lib/screens/uncompleted_tasks_screen.dart
// The screen for uncompleted tasks.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/tasks_provider.dart';
import '../widgets/task_list_item.dart';

class UncompletedTasksScreen extends ConsumerWidget {
  const UncompletedTasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uncompletedTasks = ref
        .watch(tasksProvider)
        .where((task) => !task.isCompleted)
        .toList();

    if (uncompletedTasks.isEmpty) {
      return const Center(
        child: Text(
          'No uncompleted tasks! Great job.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      itemCount: uncompletedTasks.length,
      itemBuilder: (context, index) {
        final task = uncompletedTasks[index];
        return TaskListItem(task: task);
      },
    );
  }
}
