import 'package:freezed_annotation/freezed_annotation.dart';

part 'habit_entity.freezed.dart';
part 'habit_entity.g.dart';

@freezed
class HabitEntity with _$HabitEntity {
  const factory HabitEntity({
    required String id,
    required String title,
    required String description,
    required DateTime createdAt,
    @Default(false) bool isCompleted,
  }) = _HabitEntity;

  factory HabitEntity.fromJson(Map<String, dynamic> json) =>
      _$HabitEntityFromJson(json);
}
