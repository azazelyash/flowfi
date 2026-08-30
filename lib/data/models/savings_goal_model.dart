import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';

part 'savings_goal_model.freezed.dart';
part 'savings_goal_model.g.dart';

@freezed
@HiveType(typeId: 5)
class SavingsGoalModel with _$SavingsGoalModel {
  const factory SavingsGoalModel({
    @HiveField(0) required String id,
    @HiveField(1) required String title,
    @HiveField(2) required double targetAmount,
    @HiveField(3) @Default(0.0) double currentAmount,
    @HiveField(4) DateTime? targetDate,
    @HiveField(5) @Default(0xFF6366F1) int colorHex,
  }) = _SavingsGoalModel;

  factory SavingsGoalModel.fromJson(Map<String, dynamic> json) =>
      _$SavingsGoalModelFromJson(json);
}
