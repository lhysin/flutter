import '../entity/habit_entity.dart';
import '../repository/habit_repository.dart';

class GetHabits {
  GetHabits(this._repository);

  final HabitRepository _repository;

  Future<List<HabitEntity>> call() {
    return _repository.getHabits();
  }
}
