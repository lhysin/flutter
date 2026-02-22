import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../data/models/task_model.dart';

class HiveDatabase {
  static const String tasksBoxName = 'tasks';

  Box<String>? _tasksBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _tasksBox = await Hive.openBox<String>(tasksBoxName);
  }

  Box<String> get tasksBox {
    if (_tasksBox == null) {
      throw Exception('HiveDatabase not initialized. Call init() first.');
    }
    return _tasksBox!;
  }

  Future<List<TaskModel>> getAllTasks() async {
    final tasks = <TaskModel>[];
    for (final key in tasksBox.keys) {
      final jsonString = tasksBox.get(key);
      if (jsonString != null) {
        tasks.add(TaskModel.fromJson(jsonDecode(jsonString)));
      }
    }
    return tasks;
  }

  Future<TaskModel?> getTaskById(String id) async {
    final jsonString = tasksBox.get(id);
    if (jsonString == null) return null;
    return TaskModel.fromJson(jsonDecode(jsonString));
  }

  Future<void> saveTask(TaskModel task) async {
    await tasksBox.put(task.id, jsonEncode(task.toJson()));
  }

  Future<void> deleteTask(String id) async {
    await tasksBox.delete(id);
  }

  Future<void> clear() async {
    await tasksBox.clear();
  }
}
