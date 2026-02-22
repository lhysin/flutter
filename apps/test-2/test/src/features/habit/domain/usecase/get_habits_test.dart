import 'package:flutter_test/flutter_test.dart';
import 'package:habit_flow/src/features/habit/domain/entity/habit_entity.dart';
import 'package:habit_flow/src/features/habit/domain/repository/habit_repository.dart';
import 'package:habit_flow/src/features/habit/domain/usecase/get_habits.dart';
import 'package:mocktail/mocktail.dart';

class MockHabitRepository extends Mock implements HabitRepository {}

void main() {
  late MockHabitRepository mockRepository;
  late GetHabits usecase;

  setUp(() {
    mockRepository = MockHabitRepository();
    usecase = GetHabits(mockRepository);
  });

  final tHabit = HabitEntity(
    id: '1',
    title: 'Test Habit',
    description: 'Description',
    createdAt: DateTime(2023, 1, 1),
  );
  final tHabits = [tHabit];

  test('should return list of habits from repository', () async {
    // Arrange
    when(() => mockRepository.getHabits()).thenAnswer((_) async => tHabits);

    // Act
    final result = await usecase();

    // Assert
    expect(result, tHabits);
    verify(() => mockRepository.getHabits()).called(1);
    verifyNoMoreInteractions(mockRepository);
  });
}
