import 'package:flutter/material.dart';

enum Priority { low, medium, high, urgent }

class Category {
  final String id;
  String name;
  String color;

  Category({required this.id, required this.name, this.color = '#2196F3'});

  Color getColor() => Color(int.parse('0xFF${color.replaceFirst('#', '')}'));
}

class Task {
  final String id;
  String title;
  String? description;
  bool completed;
  DateTime? scheduledAt;
  Priority priority;
  String? category;
  List<String> tags;

  Task({
    required this.id,
    required this.title,
    this.description,
    this.completed = false,
    this.scheduledAt,
    this.priority = Priority.medium,
    this.category,
    this.tags = const [],
  });

  Color getPriorityColor() {
    switch (priority) {
      case Priority.low:
        return Colors.blue;
      case Priority.medium:
        return Colors.orange;
      case Priority.high:
        return Colors.red;
      case Priority.urgent:
        return Colors.purple;
    }
  }

  String getPriorityText() {
    switch (priority) {
      case Priority.low:
        return 'Thấp';
      case Priority.medium:
        return 'Bình thường';
      case Priority.high:
        return 'Cao';
      case Priority.urgent:
        return 'Rất cao';
    }
  }

  int getPrioritySortOrder() {
    switch (priority) {
      case Priority.urgent:
        return 0;
      case Priority.high:
        return 1;
      case Priority.medium:
        return 2;
      case Priority.low:
        return 3;
    }
  }
}
