// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$HabitEntityImpl _$$HabitEntityImplFromJson(Map<String, dynamic> json) =>
    _$HabitEntityImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isCompleted: json['isCompleted'] as bool? ?? false,
    );

Map<String, dynamic> _$$HabitEntityImplToJson(_$HabitEntityImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'createdAt': instance.createdAt.toIso8601String(),
      'isCompleted': instance.isCompleted,
    };
