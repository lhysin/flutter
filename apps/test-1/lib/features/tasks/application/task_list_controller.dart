import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ralph1/features/tasks/data/in_memory_task_repository.dart';
import 'package:ralph1/features/tasks/domain/task_filter.dart';
import 'package:ralph1/features/tasks/domain/task_item.dart';
import 'package:ralph1/features/tasks/domain/task_repository.dart';

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => InMemoryTaskRepository(
    seedTasks: <TaskItem>[
      TaskItem(
        id: 'task-1',
        title: 'Plan top 3 priorities',
        isCompleted: false,
        createdAt: DateTime(2026, 1, 1),
      ),
      TaskItem(
        id: 'task-2',
        title: 'Review completed work',
        isCompleted: true,
        createdAt: DateTime(2026, 1, 1),
      ),
    ],
  ),
);

final taskFilterProvider = StateProvider<TaskFilter>((ref) => TaskFilter.all);

final taskListControllerProvider =
    AsyncNotifierProvider<TaskListController, List<TaskItem>>(
      TaskListController.new,
    );

final filteredTasksProvider = Provider<AsyncValue<List<TaskItem>>>((ref) {
  final asyncTasks = ref.watch(taskListControllerProvider);
  final filter = ref.watch(taskFilterProvider);

  return asyncTasks.whenData((tasks) {
    switch (filter) {
      case TaskFilter.all:
        return tasks;
      case TaskFilter.active:
        return tasks.where((task) => !task.isCompleted).toList(growable: false);
      case TaskFilter.done:
        return tasks.where((task) => task.isCompleted).toList(growable: false);
    }
  });
});

final taskSummaryProvider = Provider<AsyncValue<(int completed, int pending)>>((
  ref,
) {
  final asyncTasks = ref.watch(taskListControllerProvider);
  return asyncTasks.whenData((tasks) {
    final completed = tasks.where((task) => task.isCompleted).length;
    final pending = tasks.length - completed;
    return (completed, pending);
  });
});

class TaskListController extends AsyncNotifier<List<TaskItem>> {
  TaskRepository get _repository => ref.read(taskRepositoryProvider);

  @override
  Future<List<TaskItem>> build() {
    return _repository.fetchTasks();
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_repository.fetchTasks);
  }

  Future<void> addTask(String rawTitle) async {
    final title = rawTitle.trim();
    if (title.isEmpty) {
      return;
    }

    state = await AsyncValue.guard(() async {
      await _repository.addTask(title);
      return _repository.fetchTasks();
    });
  }

  Future<void> toggleTask(String id) async {
    state = await AsyncValue.guard(() async {
      await _repository.toggleTask(id);
      return _repository.fetchTasks();
    });
  }
}
