import 'package:ralph1/features/tasks/domain/task_item.dart';

abstract class TaskRepository {
  Future<List<TaskItem>> fetchTasks();
  Future<TaskItem> addTask(String title);
  Future<void> toggleTask(String id);
}
