import 'package:flutter_test/flutter_test.dart';
import 'package:habit_flow/src/features/habit/data/model/habit_dto.dart';
import 'package:habit_flow/src/features/habit/data/repository/habit_repository_impl.dart';
import 'package:habit_flow/src/features/habit/data/source/habit_local_data_source.dart';
import 'package:habit_flow/src/features/habit/domain/entity/habit_entity.dart';
import 'package:mocktail/mocktail.dart';

class MockHabitLocalDataSource extends Mock implements HabitLocalDataSource {}

void main() {
  late MockHabitLocalDataSource mockDataSource;
  late HabitRepositoryImpl repository;

  setUp(() {
    mockDataSource = MockHabitLocalDataSource();
    repository = HabitRepositoryImpl(mockDataSource);
  });

  final tHabitDto = HabitDto(
    id: '1',
    title: 'Test',
    description: 'Desc',
    createdAt: DateTime(2023, 1, 1),
    isCompleted: false,
  );
  final tHabitEntity = HabitEntity(
    id: '1',
    title: 'Test',
    description: 'Desc',
    createdAt: DateTime(2023, 1, 1),
    isCompleted: false,
  );

  test(
    'should return list of habits from data source mapped to entity',
    () async {
      // Arrange
      when(
        () => mockDataSource.getHabits(),
      ).thenAnswer((_) async => [tHabitDto]);

      // Act
      final result = await repository.getHabits();

      // Assert
      expect(result, [tHabitEntity]);
      verify(() => mockDataSource.getHabits()).called(1);
    },
  );
}
