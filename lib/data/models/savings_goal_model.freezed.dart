// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'savings_goal_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SavingsGoalModel _$SavingsGoalModelFromJson(Map<String, dynamic> json) {
  return _SavingsGoalModel.fromJson(json);
}

/// @nodoc
mixin _$SavingsGoalModel {
  @HiveField(0)
  String get id => throw _privateConstructorUsedError;
  @HiveField(1)
  String get title => throw _privateConstructorUsedError;
  @HiveField(2)
  double get targetAmount => throw _privateConstructorUsedError;
  @HiveField(3)
  double get currentAmount => throw _privateConstructorUsedError;
  @HiveField(4)
  DateTime? get targetDate => throw _privateConstructorUsedError;
  @HiveField(5)
  int get colorHex => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SavingsGoalModelCopyWith<SavingsGoalModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SavingsGoalModelCopyWith<$Res> {
  factory $SavingsGoalModelCopyWith(
          SavingsGoalModel value, $Res Function(SavingsGoalModel) then) =
      _$SavingsGoalModelCopyWithImpl<$Res, SavingsGoalModel>;
  @useResult
  $Res call(
      {@HiveField(0) String id,
      @HiveField(1) String title,
      @HiveField(2) double targetAmount,
      @HiveField(3) double currentAmount,
      @HiveField(4) DateTime? targetDate,
      @HiveField(5) int colorHex});
}

/// @nodoc
class _$SavingsGoalModelCopyWithImpl<$Res, $Val extends SavingsGoalModel>
    implements $SavingsGoalModelCopyWith<$Res> {
  _$SavingsGoalModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? targetAmount = null,
    Object? currentAmount = null,
    Object? targetDate = freezed,
    Object? colorHex = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      targetAmount: null == targetAmount
          ? _value.targetAmount
          : targetAmount // ignore: cast_nullable_to_non_nullable
              as double,
      currentAmount: null == currentAmount
          ? _value.currentAmount
          : currentAmount // ignore: cast_nullable_to_non_nullable
              as double,
      targetDate: freezed == targetDate
          ? _value.targetDate
          : targetDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      colorHex: null == colorHex
          ? _value.colorHex
          : colorHex // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SavingsGoalModelImplCopyWith<$Res>
    implements $SavingsGoalModelCopyWith<$Res> {
  factory _$$SavingsGoalModelImplCopyWith(_$SavingsGoalModelImpl value,
          $Res Function(_$SavingsGoalModelImpl) then) =
      __$$SavingsGoalModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@HiveField(0) String id,
      @HiveField(1) String title,
      @HiveField(2) double targetAmount,
      @HiveField(3) double currentAmount,
      @HiveField(4) DateTime? targetDate,
      @HiveField(5) int colorHex});
}

/// @nodoc
class __$$SavingsGoalModelImplCopyWithImpl<$Res>
    extends _$SavingsGoalModelCopyWithImpl<$Res, _$SavingsGoalModelImpl>
    implements _$$SavingsGoalModelImplCopyWith<$Res> {
  __$$SavingsGoalModelImplCopyWithImpl(_$SavingsGoalModelImpl _value,
      $Res Function(_$SavingsGoalModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? targetAmount = null,
    Object? currentAmount = null,
    Object? targetDate = freezed,
    Object? colorHex = null,
  }) {
    return _then(_$SavingsGoalModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      targetAmount: null == targetAmount
          ? _value.targetAmount
          : targetAmount // ignore: cast_nullable_to_non_nullable
              as double,
      currentAmount: null == currentAmount
          ? _value.currentAmount
          : currentAmount // ignore: cast_nullable_to_non_nullable
              as double,
      targetDate: freezed == targetDate
          ? _value.targetDate
          : targetDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      colorHex: null == colorHex
          ? _value.colorHex
          : colorHex // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SavingsGoalModelImpl implements _SavingsGoalModel {
  const _$SavingsGoalModelImpl(
      {@HiveField(0) required this.id,
      @HiveField(1) required this.title,
      @HiveField(2) required this.targetAmount,
      @HiveField(3) this.currentAmount = 0.0,
      @HiveField(4) this.targetDate,
      @HiveField(5) this.colorHex = 0xFF6366F1});

  factory _$SavingsGoalModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$SavingsGoalModelImplFromJson(json);

  @override
  @HiveField(0)
  final String id;
  @override
  @HiveField(1)
  final String title;
  @override
  @HiveField(2)
  final double targetAmount;
  @override
  @JsonKey()
  @HiveField(3)
  final double currentAmount;
  @override
  @HiveField(4)
  final DateTime? targetDate;
  @override
  @JsonKey()
  @HiveField(5)
  final int colorHex;

  @override
  String toString() {
    return 'SavingsGoalModel(id: $id, title: $title, targetAmount: $targetAmount, currentAmount: $currentAmount, targetDate: $targetDate, colorHex: $colorHex)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SavingsGoalModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.targetAmount, targetAmount) ||
                other.targetAmount == targetAmount) &&
            (identical(other.currentAmount, currentAmount) ||
                other.currentAmount == currentAmount) &&
            (identical(other.targetDate, targetDate) ||
                other.targetDate == targetDate) &&
            (identical(other.colorHex, colorHex) ||
                other.colorHex == colorHex));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, id, title, targetAmount,
      currentAmount, targetDate, colorHex);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SavingsGoalModelImplCopyWith<_$SavingsGoalModelImpl> get copyWith =>
      __$$SavingsGoalModelImplCopyWithImpl<_$SavingsGoalModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SavingsGoalModelImplToJson(
      this,
    );
  }
}

abstract class _SavingsGoalModel implements SavingsGoalModel {
  const factory _SavingsGoalModel(
      {@HiveField(0) required final String id,
      @HiveField(1) required final String title,
      @HiveField(2) required final double targetAmount,
      @HiveField(3) final double currentAmount,
      @HiveField(4) final DateTime? targetDate,
      @HiveField(5) final int colorHex}) = _$SavingsGoalModelImpl;

  factory _SavingsGoalModel.fromJson(Map<String, dynamic> json) =
      _$SavingsGoalModelImpl.fromJson;

  @override
  @HiveField(0)
  String get id;
  @override
  @HiveField(1)
  String get title;
  @override
  @HiveField(2)
  double get targetAmount;
  @override
  @HiveField(3)
  double get currentAmount;
  @override
  @HiveField(4)
  DateTime? get targetDate;
  @override
  @HiveField(5)
  int get colorHex;
  @override
  @JsonKey(ignore: true)
  _$$SavingsGoalModelImplCopyWith<_$SavingsGoalModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
