import 'package:ralph1/features/tasks/domain/task_item.dart';
import 'package:ralph1/features/tasks/domain/task_repository.dart';

class InMemoryTaskRepository implements TaskRepository {
  InMemoryTaskRepository({
    List<TaskItem>? seedTasks,
    this.failNextFetch = false,
  }) : _tasks = List.of(seedTasks ?? const <TaskItem>[]);

  final List<TaskItem> _tasks;
  bool failNextFetch;
  int _idSequence = 0;

  @override
  Future<List<TaskItem>> fetchTasks() async {
    if (failNextFetch) {
      failNextFetch = false;
      throw Exception('Failed to load tasks');
    }

    return List.unmodifiable(_tasks);
  }

  @override
  Future<TaskItem> addTask(String title) async {
    _idSequence += 1;
    final task = TaskItem(
      id: 'task-$_idSequence',
      title: title,
      isCompleted: false,
      createdAt: DateTime.now(),
    );
    _tasks.insert(0, task);
    return task;
  }

  @override
  Future<void> toggleTask(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) {
      throw Exception('Task not found');
    }

    final current = _tasks[index];
    _tasks[index] = current.copyWith(isCompleted: !current.isCompleted);
  }
}
