import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/task_providers.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/error_view.dart';
import '../../widgets/common/empty_view.dart';
import '../../widgets/task/task_card.dart';
import '../../widgets/task/progress_ring.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(taskListNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ralph')),
      body: tasksAsync.when(
        data: (tasks) {
          if (tasks.isEmpty) {
            return EmptyView(
              message: '오늘 할 일이 없습니다',
              actionLabel: '첫タスク 추가',
              onAction: () {},
            );
          }

          final todayTasks = tasks.where((task) {
            if (task.dueDate == null) return true;
            final now = DateTime.now();
            return task.dueDate!.year == now.year &&
                task.dueDate!.month == now.month &&
                task.dueDate!.day == now.day;
          }).toList();

          final completedCount = todayTasks.where((t) => t.isCompleted).length;
          final totalCount = todayTasks.length;
          final progress = totalCount > 0 ? completedCount / totalCount : 0.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProgressCard(
                  context,
                  completedCount,
                  totalCount,
                  progress,
                ),
                const SizedBox(height: 24),
                Text(
                  '오늘의 할 일',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                if (todayTasks.isEmpty)
                  const EmptyView(message: '오늘的计划이 없습니다')
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: todayTasks.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TaskCard(task: todayTasks[index]),
                      );
                    },
                  ),
              ],
            ),
          );
        },
        loading: () => const LoadingIndicator(),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () =>
              ref.read(taskListNotifierProvider.notifier).loadTasks(),
        ),
      ),
    );
  }

  Widget _buildProgressCard(
    BuildContext context,
    int completed,
    int total,
    double progress,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            ProgressRing(progress: progress, size: 80, strokeWidth: 8),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '오늘의 진행률',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$completed / $total 완료',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
