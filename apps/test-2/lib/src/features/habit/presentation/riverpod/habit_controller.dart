import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/repository/habit_repository_provider.dart';
import '../../domain/entity/habit_entity.dart';
import '../../domain/usecase/get_habits.dart';

part 'habit_controller.g.dart';

@riverpod
class HabitController extends _$HabitController {
  @override
  Future<List<HabitEntity>> build() async {
    final repository = ref.watch(habitRepositoryProvider);
    final getHabits = GetHabits(repository);
    return getHabits();
  }

  Future<void> addHabit({
    required String title,
    required String description,
  }) async {
    final repository = ref.read(habitRepositoryProvider);
    final newHabit = HabitEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      createdAt: DateTime.now(),
    );

    // Optimistic update or reload? Reload is safer for MVP.
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await repository.addHabit(newHabit);
      final getHabits = GetHabits(repository);
      return getHabits();
    });
  }

  Future<void> toggleHabit(HabitEntity habit) async {
    final repository = ref.read(habitRepositoryProvider);
    final updatedHabit = habit.copyWith(isCompleted: !habit.isCompleted);

    // Optimistic update
    final previousState = state.value;
    if (previousState != null) {
      state = AsyncData(
        previousState.map((h) => h.id == habit.id ? updatedHabit : h).toList(),
      );
    }

    try {
      await repository.updateHabit(updatedHabit);
    } catch (e) {
      // Revert on failure
      if (previousState != null) {
        state = AsyncData(previousState);
      }
      rethrow;
    }
  }
}
