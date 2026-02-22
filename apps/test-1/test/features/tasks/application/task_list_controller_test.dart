import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ralph1/features/tasks/application/task_list_controller.dart';
import 'package:ralph1/features/tasks/data/in_memory_task_repository.dart';
import 'package:ralph1/features/tasks/domain/task_item.dart';

void main() {
  test('loads initial tasks from repository', () async {
    final container = ProviderContainer(
      overrides: <Override>[
        taskRepositoryProvider.overrideWithValue(
          InMemoryTaskRepository(
            seedTasks: <TaskItem>[
              TaskItem(
                id: 'seed-1',
                title: 'Initial',
                isCompleted: false,
                createdAt: DateTime(2026, 1, 1),
              ),
            ],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final tasks = await container.read(taskListControllerProvider.future);
    expect(tasks, hasLength(1));
    expect(tasks.first.title, 'Initial');
  });

  test('adds task via controller', () async {
    final container = ProviderContainer(
      overrides: <Override>[
        taskRepositoryProvider.overrideWithValue(
          InMemoryTaskRepository(seedTasks: <TaskItem>[]),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(taskListControllerProvider.future);
    await container
        .read(taskListControllerProvider.notifier)
        .addTask('Write tests');

    final tasks = container.read(taskListControllerProvider).requireValue;
    expect(tasks, hasLength(1));
    expect(tasks.single.title, 'Write tests');
    expect(tasks.single.isCompleted, isFalse);
  });

  test('toggles task completion via controller', () async {
    final container = ProviderContainer(
      overrides: <Override>[
        taskRepositoryProvider.overrideWithValue(
          InMemoryTaskRepository(
            seedTasks: <TaskItem>[
              TaskItem(
                id: 't1',
                title: 'Toggle me',
                isCompleted: false,
                createdAt: DateTime(2026, 1, 1),
              ),
            ],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(taskListControllerProvider.future);
    await container.read(taskListControllerProvider.notifier).toggleTask('t1');

    final task = container.read(taskListControllerProvider).requireValue.single;
    expect(task.isCompleted, isTrue);
  });
}
