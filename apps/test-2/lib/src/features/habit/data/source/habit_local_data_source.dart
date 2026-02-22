import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';
import '../model/habit_dto.dart';

class HabitLocalDataSource {
  HabitLocalDataSource(this._db);

  final AppDatabase _db;

  Future<List<HabitDto>> getHabits() async {
    final habits = await _db.select(_db.habits).get();
    return habits.map(HabitDto.fromDb).toList();
  }

  Future<void> addHabit(HabitDto habit) async {
    await _db
        .into(_db.habits)
        .insert(
          HabitsCompanion(
            id: Value(habit.id),
            title: Value(habit.title),
            description: Value(habit.description),
            createdAt: Value(habit.createdAt),
            isCompleted: Value(habit.isCompleted),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> updateHabit(HabitDto habit) async {
    await (_db.update(
      _db.habits,
    )..where((tbl) => tbl.id.equals(habit.id))).write(
      HabitsCompanion(
        title: Value(habit.title),
        description: Value(habit.description),
        isCompleted: Value(habit.isCompleted),
      ),
    );
  }

  Future<void> deleteHabit(String id) async {
    await (_db.delete(_db.habits)..where((tbl) => tbl.id.equals(id))).go();
  }
}
