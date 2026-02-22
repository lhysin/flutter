import '../entities/task.dart';

abstract class ITaskRepository {
  Future<List<Task>> getAllTasks();
  Future<List<Task>> getTasksByDate(DateTime date);
  Future<List<Task>> getTodayTasks();
  Future<Task?> getTaskById(String id);
  Future<Task> createTask(Task task);
  Future<Task> updateTask(Task task);
  Future<void> deleteTask(String id);
  Future<Task> toggleSubtaskCompletion(String taskId, String subtaskId);
}
