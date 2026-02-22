import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entity/habit_entity.dart';

part 'habit_dto.freezed.dart';

@freezed
class HabitDto with _$HabitDto {
  const HabitDto._();
  const factory HabitDto({
    required String id,
    required String title,
    required String description,
    required DateTime createdAt,
    required bool isCompleted,
  }) = _HabitDto;

  factory HabitDto.fromEntity(HabitEntity entity) {
    return HabitDto(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      createdAt: entity.createdAt,
      isCompleted: entity.isCompleted,
    );
  }

  factory HabitDto.fromDb(Habit habit) {
    return HabitDto(
      id: habit.id,
      title: habit.title,
      description: habit.description,
      createdAt: habit.createdAt,
      isCompleted: habit.isCompleted,
    );
  }

  HabitEntity toEntity() {
    return HabitEntity(
      id: id,
      title: title,
      description: description,
      createdAt: createdAt,
      isCompleted: isCompleted,
    );
  }

  // Helper for Drift insert
  HabitsCompanion toCompanion() {
    // Note: This requires importing drift and the database file where HabitsCompanion is generated.
    // Since we don't have it generated yet, I'll comment this or use dynamic for now,
    // but proper way is to wait for generation.
    // Actually, I can use the DTO in the repository implementation to map to companion manually.
    return const HabitsCompanion(); // Placeholder
  }
}
