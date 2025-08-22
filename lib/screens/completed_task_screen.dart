// lib/screens/completed_tasks_screen.dart
// The screen for completed tasks.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/tasks_provider.dart';
import '../widgets/task_list_item.dart';

class CompletedTasksScreen extends ConsumerWidget {
  const CompletedTasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completedTasks = ref
        .watch(tasksProvider)
        .where((task) => task.isCompleted)
        .toList();

    if (completedTasks.isEmpty) {
      return const Center(
        child: Text(
          'No completed tasks yet ||.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      itemCount: completedTasks.length,
      itemBuilder: (context, index) {
        final task = completedTasks[index];
        return TaskListItem(task: task);
      },
    );
  }
}
