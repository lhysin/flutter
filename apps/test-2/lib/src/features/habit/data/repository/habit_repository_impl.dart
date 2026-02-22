import '../../domain/entity/habit_entity.dart';
import '../../domain/repository/habit_repository.dart';
import '../model/habit_dto.dart';
import '../source/habit_local_data_source.dart';

class HabitRepositoryImpl implements HabitRepository {
  HabitRepositoryImpl(this._dataSource);

  final HabitLocalDataSource _dataSource;

  @override
  Future<void> addHabit(HabitEntity habit) {
    return _dataSource.addHabit(HabitDto.fromEntity(habit));
  }

  @override
  Future<void> deleteHabit(String id) {
    return _dataSource.deleteHabit(id);
  }

  @override
  Future<List<HabitEntity>> getHabits() async {
    final dtos = await _dataSource.getHabits();
    return dtos.map((e) => e.toEntity()).toList();
  }

  @override
  Future<void> updateHabit(HabitEntity habit) {
    return _dataSource.updateHabit(HabitDto.fromEntity(habit));
  }
}
