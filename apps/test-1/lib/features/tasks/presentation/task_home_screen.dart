import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ralph1/features/tasks/application/task_list_controller.dart';
import 'package:ralph1/features/tasks/domain/task_filter.dart';

class TaskHomeScreen extends ConsumerWidget {
  const TaskHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredTasks = ref.watch(filteredTasksProvider);
    final summary = ref.watch(taskSummaryProvider);
    final activeFilter = ref.watch(taskFilterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('FocusFlow')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-task-fab'),
        onPressed: () => _showAddTaskDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: <Widget>[
                  _SummaryCard(summary: summary),
                  const SizedBox(height: 12),
                  _FilterChips(
                    activeFilter: activeFilter,
                    onFilterChanged: (filter) =>
                        ref.read(taskFilterProvider.notifier).state = filter,
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: filteredTasks.when(
                      loading: () => const Center(
                        child: CircularProgressIndicator(
                          key: Key('loading-indicator'),
                        ),
                      ),
                      error: (error, _) => _ErrorView(
                        message: 'Could not load tasks. Please try again.',
                        onRetry: () => ref
                            .read(taskListControllerProvider.notifier)
                            .retry(),
                      ),
                      data: (tasks) {
                        if (tasks.isEmpty) {
                          return const _EmptyView();
                        }
                        return ListView.separated(
                          itemCount: tasks.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final task = tasks[index];
                            return Card(
                              child: CheckboxListTile(
                                key: Key('task-tile-${task.id}'),
                                value: task.isCompleted,
                                title: Text(
                                  task.title,
                                  style: task.isCompleted
                                      ? const TextStyle(
                                          decoration:
                                              TextDecoration.lineThrough,
                                        )
                                      : null,
                                ),
                                onChanged: (_) => ref
                                    .read(taskListControllerProvider.notifier)
                                    .toggleTask(task.id),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showAddTaskDialog(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    var hasError = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Add Task'),
              content: TextField(
                key: const Key('add-task-input'),
                controller: controller,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Task title',
                  errorText: hasError ? 'Please enter a task title' : null,
                ),
                onSubmitted: (_) async => _submitTask(
                  dialogContext,
                  ref,
                  controller,
                  onValidationFailed: () => setState(() => hasError = true),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  key: const Key('add-task-submit'),
                  onPressed: () async => _submitTask(
                    dialogContext,
                    ref,
                    controller,
                    onValidationFailed: () => setState(() => hasError = true),
                  ),
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _submitTask(
    BuildContext dialogContext,
    WidgetRef ref,
    TextEditingController controller, {
    required VoidCallback onValidationFailed,
  }) async {
    final title = controller.text.trim();
    if (title.isEmpty) {
      onValidationFailed();
      return;
    }
    await ref.read(taskListControllerProvider.notifier).addTask(title);
    if (dialogContext.mounted) {
      Navigator.of(dialogContext).pop();
    }
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});

  final AsyncValue<(int completed, int pending)> summary;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: summary.when(
          loading: () => const SizedBox(
            height: 20,
            child: LinearProgressIndicator(key: Key('summary-loading')),
          ),
          error: (_, __) => const Text('Summary unavailable'),
          data: (value) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text('Completed: ${value.$1}', key: const Key('completed-count')),
              Text('Pending: ${value.$2}', key: const Key('pending-count')),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.activeFilter,
    required this.onFilterChanged,
  });

  final TaskFilter activeFilter;
  final ValueChanged<TaskFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: <Widget>[
        ChoiceChip(
          key: const Key('filter-all'),
          label: const Text('All'),
          selected: activeFilter == TaskFilter.all,
          onSelected: (_) => onFilterChanged(TaskFilter.all),
        ),
        ChoiceChip(
          key: const Key('filter-active'),
          label: const Text('Active'),
          selected: activeFilter == TaskFilter.active,
          onSelected: (_) => onFilterChanged(TaskFilter.active),
        ),
        ChoiceChip(
          key: const Key('filter-done'),
          label: const Text('Done'),
          selected: activeFilter == TaskFilter.done,
          onSelected: (_) => onFilterChanged(TaskFilter.done),
        ),
      ],
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No tasks yet. Add your first task to start your focus flow.',
        key: Key('empty-state'),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(message, key: const Key('error-state')),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('retry-button'),
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
