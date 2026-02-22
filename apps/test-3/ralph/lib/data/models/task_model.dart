import '../../domain/entities/task.dart';

class TaskModel {
  final String id;
  final String title;
  final String? description;
  final DateTime? dueDate;
  final int priority;
  final bool isCompleted;
  final List<SubtaskModel> subtasks;
  final DateTime createdAt;
  final DateTime? completedAt;
  final int? categoryId;

  const TaskModel({
    required this.id,
    required this.title,
    this.description,
    this.dueDate,
    required this.priority,
    required this.isCompleted,
    required this.subtasks,
    required this.createdAt,
    this.completedAt,
    this.categoryId,
  });

  factory TaskModel.fromEntity(Task task) {
    return TaskModel(
      id: task.id,
      title: task.title,
      description: task.description,
      dueDate: task.dueDate,
      priority: task.priority.index,
      isCompleted: task.isCompleted,
      subtasks: task.subtasks.map((s) => SubtaskModel.fromEntity(s)).toList(),
      createdAt: task.createdAt,
      completedAt: task.completedAt,
      categoryId: task.categoryId,
    );
  }

  Task toEntity() {
    return Task(
      id: id,
      title: title,
      description: description,
      dueDate: dueDate,
      priority: Priority.values[priority],
      isCompleted: isCompleted,
      subtasks: subtasks.map((s) => s.toEntity()).toList(),
      createdAt: createdAt,
      completedAt: completedAt,
      categoryId: categoryId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate?.toIso8601String(),
      'priority': priority,
      'isCompleted': isCompleted,
      'subtasks': subtasks.map((s) => s.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'categoryId': categoryId,
    };
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'] as String)
          : null,
      priority: json['priority'] as int,
      isCompleted: json['isCompleted'] as bool,
      subtasks: (json['subtasks'] as List<dynamic>)
          .map((s) => SubtaskModel.fromJson(s as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      categoryId: json['categoryId'] as int?,
    );
  }
}

class SubtaskModel {
  final String id;
  final String title;
  final bool isCompleted;
  final DateTime? completedAt;

  const SubtaskModel({
    required this.id,
    required this.title,
    required this.isCompleted,
    this.completedAt,
  });

  factory SubtaskModel.fromEntity(Subtask subtask) {
    return SubtaskModel(
      id: subtask.id,
      title: subtask.title,
      isCompleted: subtask.isCompleted,
      completedAt: subtask.completedAt,
    );
  }

  Subtask toEntity() {
    return Subtask(
      id: id,
      title: title,
      isCompleted: isCompleted,
      completedAt: completedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory SubtaskModel.fromJson(Map<String, dynamic> json) {
    return SubtaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      isCompleted: json['isCompleted'] as bool,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }
}
