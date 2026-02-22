import 'package:equatable/equatable.dart';

enum Priority { low, medium, high }

class Task extends Equatable {
  final String id;
  final String title;
  final String? description;
  final DateTime? dueDate;
  final Priority priority;
  final bool isCompleted;
  final List<Subtask> subtasks;
  final DateTime createdAt;
  final DateTime? completedAt;
  final int? categoryId;

  const Task({
    required this.id,
    required this.title,
    this.description,
    this.dueDate,
    this.priority = Priority.medium,
    this.isCompleted = false,
    this.subtasks = const [],
    required this.createdAt,
    this.completedAt,
    this.categoryId,
  });

  double get progress {
    if (subtasks.isEmpty) return isCompleted ? 1.0 : 0.0;
    final completed = subtasks.where((s) => s.isCompleted).length;
    return completed / subtasks.length;
  }

  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    Priority? priority,
    bool? isCompleted,
    List<Subtask>? subtasks,
    DateTime? createdAt,
    DateTime? completedAt,
    int? categoryId,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      subtasks: subtasks ?? this.subtasks,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      categoryId: categoryId ?? this.categoryId,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    dueDate,
    priority,
    isCompleted,
    subtasks,
    createdAt,
    completedAt,
    categoryId,
  ];
}

class Subtask extends Equatable {
  final String id;
  final String title;
  final bool isCompleted;
  final DateTime? completedAt;

  const Subtask({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.completedAt,
  });

  Subtask copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    DateTime? completedAt,
  }) {
    return Subtask(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  List<Object?> get props => [id, title, isCompleted, completedAt];
}
