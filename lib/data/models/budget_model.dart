import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';

part 'budget_model.freezed.dart';
part 'budget_model.g.dart';

@freezed
@HiveType(typeId: 4)
class BudgetModel with _$BudgetModel {
  const factory BudgetModel({
    @HiveField(0) required String id,
    @HiveField(1) required String categoryId,
    @HiveField(2) required double limitAmount,
    @HiveField(3) required int month,
    @HiveField(4) required int year,
  }) = _BudgetModel;

  factory BudgetModel.fromJson(Map<String, dynamic> json) =>
      _$BudgetModelFromJson(json);
}

extension BudgetModelX on BudgetModel {
  double get monthlyLimit => limitAmount;
}
