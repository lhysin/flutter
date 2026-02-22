// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'habit_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$HabitDto {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  bool get isCompleted => throw _privateConstructorUsedError;

  /// Create a copy of HabitDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $HabitDtoCopyWith<HabitDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HabitDtoCopyWith<$Res> {
  factory $HabitDtoCopyWith(HabitDto value, $Res Function(HabitDto) then) =
      _$HabitDtoCopyWithImpl<$Res, HabitDto>;
  @useResult
  $Res call({
    String id,
    String title,
    String description,
    DateTime createdAt,
    bool isCompleted,
  });
}

/// @nodoc
class _$HabitDtoCopyWithImpl<$Res, $Val extends HabitDto>
    implements $HabitDtoCopyWith<$Res> {
  _$HabitDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of HabitDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? createdAt = null,
    Object? isCompleted = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            description: null == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            isCompleted: null == isCompleted
                ? _value.isCompleted
                : isCompleted // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$HabitDtoImplCopyWith<$Res>
    implements $HabitDtoCopyWith<$Res> {
  factory _$$HabitDtoImplCopyWith(
    _$HabitDtoImpl value,
    $Res Function(_$HabitDtoImpl) then,
  ) = __$$HabitDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String description,
    DateTime createdAt,
    bool isCompleted,
  });
}

/// @nodoc
class __$$HabitDtoImplCopyWithImpl<$Res>
    extends _$HabitDtoCopyWithImpl<$Res, _$HabitDtoImpl>
    implements _$$HabitDtoImplCopyWith<$Res> {
  __$$HabitDtoImplCopyWithImpl(
    _$HabitDtoImpl _value,
    $Res Function(_$HabitDtoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of HabitDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? createdAt = null,
    Object? isCompleted = null,
  }) {
    return _then(
      _$HabitDtoImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        description: null == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        isCompleted: null == isCompleted
            ? _value.isCompleted
            : isCompleted // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$HabitDtoImpl extends _HabitDto {
  const _$HabitDtoImpl({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.isCompleted,
  }) : super._();

  @override
  final String id;
  @override
  final String title;
  @override
  final String description;
  @override
  final DateTime createdAt;
  @override
  final bool isCompleted;

  @override
  String toString() {
    return 'HabitDto(id: $id, title: $title, description: $description, createdAt: $createdAt, isCompleted: $isCompleted)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HabitDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.isCompleted, isCompleted) ||
                other.isCompleted == isCompleted));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, id, title, description, createdAt, isCompleted);

  /// Create a copy of HabitDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HabitDtoImplCopyWith<_$HabitDtoImpl> get copyWith =>
      __$$HabitDtoImplCopyWithImpl<_$HabitDtoImpl>(this, _$identity);
}

abstract class _HabitDto extends HabitDto {
  const factory _HabitDto({
    required final String id,
    required final String title,
    required final String description,
    required final DateTime createdAt,
    required final bool isCompleted,
  }) = _$HabitDtoImpl;
  const _HabitDto._() : super._();

  @override
  String get id;
  @override
  String get title;
  @override
  String get description;
  @override
  DateTime get createdAt;
  @override
  bool get isCompleted;

  /// Create a copy of HabitDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HabitDtoImplCopyWith<_$HabitDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
