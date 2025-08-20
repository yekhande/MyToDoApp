// lib/models/task.dart
// This file contains the data model for a single task.

import 'package:uuid/uuid.dart';

final uuid = Uuid();

/// A data model class representing a single to-do task.
class Task {
  final String id;
  String title;
  bool isCompleted;
  final DateTime createdAt;
  final DateTime? completedAt; // New field for completion timestamp
  final String status; // New field for task status

  Task({
    required this.id,
    required this.title,
    this.isCompleted = false,
    required this.createdAt,
    this.completedAt,
    this.status = 'Pending', // Default status
  });

  /// Factory constructor to create a Task from a JSON map.
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      isCompleted: json['isCompleted'],
      createdAt: DateTime.parse(json['createdAt']),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,
      status: json['status'] ?? 'Pending',
    );
  }

  /// Converts a Task object to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'status': status,
    };
  }
}
