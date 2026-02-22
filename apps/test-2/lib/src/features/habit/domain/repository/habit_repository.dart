import '../entity/habit_entity.dart';

abstract interface class HabitRepository {
  Future<List<HabitEntity>> getHabits();
  Future<void> addHabit(HabitEntity habit);
  Future<void> deleteHabit(String id);
  Future<void> updateHabit(HabitEntity habit);
}
