// This file contains the data model for a single task.

import 'package:uuid/uuid.dart';

final uuid = Uuid();

/// A data model class representing a single to-do task.
class Task {
  final String id;
  String title;
  bool isCompleted;

  Task({required this.id, required this.title, this.isCompleted = false});

  /// Factory constructor to create a Task from a JSON map.
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      isCompleted: json['isCompleted'],
    );
  }

  /// Converts a Task object to a JSON map.
  Map<String, dynamic> toJson() {
    return {'id': id, 'title': title, 'isCompleted': isCompleted};
  }
}
