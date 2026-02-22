import '../../models/task_model.dart';
import 'hive_database.dart';

class TaskLocalDatasource {
  final HiveDatabase _hiveDatabase;

  TaskLocalDatasource(this._hiveDatabase);

  Future<List<TaskModel>> getAllTasks() async {
    return _hiveDatabase.getAllTasks();
  }

  Future<TaskModel?> getTaskById(String id) async {
    return _hiveDatabase.getTaskById(id);
  }

  Future<void> saveTask(TaskModel task) async {
    await _hiveDatabase.saveTask(task);
  }

  Future<void> deleteTask(String id) async {
    await _hiveDatabase.deleteTask(id);
  }
}
