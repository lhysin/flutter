import '../../domain/entities/task.dart';
import '../../domain/repositories/i_task_repository.dart';
import '../datasources/local/task_local_datasource.dart';
import '../models/task_model.dart';

class TaskRepository implements ITaskRepository {
  final TaskLocalDatasource _localDatasource;

  TaskRepository(this._localDatasource);

  @override
  Future<List<Task>> getAllTasks() async {
    final models = await _localDatasource.getAllTasks();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<Task>> getTasksByDate(DateTime date) async {
    final allTasks = await getAllTasks();
    return allTasks.where((task) {
      if (task.dueDate == null) return false;
      return task.dueDate!.year == date.year &&
          task.dueDate!.month == date.month &&
          task.dueDate!.day == date.day;
    }).toList();
  }

  @override
  Future<List<Task>> getTodayTasks() async {
    return getTasksByDate(DateTime.now());
  }

  @override
  Future<Task?> getTaskById(String id) async {
    final model = await _localDatasource.getTaskById(id);
    return model?.toEntity();
  }

  @override
  Future<Task> createTask(Task task) async {
    final model = TaskModel.fromEntity(task);
    await _localDatasource.saveTask(model);
    return task;
  }

  @override
  Future<Task> updateTask(Task task) async {
    final model = TaskModel.fromEntity(task);
    await _localDatasource.saveTask(model);
    return task;
  }

  @override
  Future<void> deleteTask(String id) async {
    await _localDatasource.deleteTask(id);
  }

  @override
  Future<Task> toggleSubtaskCompletion(String taskId, String subtaskId) async {
    final task = await getTaskById(taskId);
    if (task == null) {
      throw Exception('Task not found');
    }

    final subtasks = task.subtasks.map((s) {
      if (s.id == subtaskId) {
        return s.copyWith(
          isCompleted: !s.isCompleted,
          completedAt: !s.isCompleted ? DateTime.now() : null,
        );
      }
      return s;
    }).toList();

    final allCompleted = subtasks.every((s) => s.isCompleted);
    final updatedTask = task.copyWith(
      subtasks: subtasks,
      isCompleted: allCompleted,
      completedAt: allCompleted ? DateTime.now() : null,
    );

    await _localDatasource.saveTask(TaskModel.fromEntity(updatedTask));
    return updatedTask;
  }
}
