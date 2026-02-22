import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ralph1/app/app.dart';
import 'package:ralph1/features/tasks/application/task_list_controller.dart';
import 'package:ralph1/features/tasks/data/in_memory_task_repository.dart';
import 'package:ralph1/features/tasks/domain/task_item.dart';

void main() {
  testWidgets('renders empty state when no tasks exist', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          taskRepositoryProvider.overrideWithValue(
            InMemoryTaskRepository(seedTasks: <TaskItem>[]),
          ),
        ],
        child: const FocusFlowApp(),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byKey(const Key('empty-state')), findsOneWidget);
  });

  testWidgets('adds task from dialog', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          taskRepositoryProvider.overrideWithValue(
            InMemoryTaskRepository(seedTasks: <TaskItem>[]),
          ),
        ],
        child: const FocusFlowApp(),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-task-fab')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('add-task-input')), 'Ship MVP');
    await tester.tap(find.byKey(const Key('add-task-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Ship MVP'), findsOneWidget);
    expect(find.byKey(const Key('pending-count')), findsOneWidget);
  });

  testWidgets('filters done tasks', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          taskRepositoryProvider.overrideWithValue(
            InMemoryTaskRepository(
              seedTasks: <TaskItem>[
                TaskItem(
                  id: 'a',
                  title: 'Active task',
                  isCompleted: false,
                  createdAt: DateTime(2026, 1, 1),
                ),
                TaskItem(
                  id: 'b',
                  title: 'Done task',
                  isCompleted: true,
                  createdAt: DateTime(2026, 1, 1),
                ),
              ],
            ),
          ),
        ],
        child: const FocusFlowApp(),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('filter-done')));
    await tester.pumpAndSettle();

    expect(find.text('Done task'), findsOneWidget);
    expect(find.text('Active task'), findsNothing);
  });
}
