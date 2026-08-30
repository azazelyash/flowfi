import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';
import 'enums.dart';

part 'category_model.freezed.dart';
part 'category_model.g.dart';

@freezed
@HiveType(typeId: 3)
class CategoryModel with _$CategoryModel {
  const factory CategoryModel({
    @HiveField(0) required String id,
    @HiveField(1) required String name,
    @HiveField(2) required String iconName,
    @HiveField(3) required int colorHex,
    @HiveField(4) required TransactionType type,
    @HiveField(5) @Default(false) bool isCustom,
  }) = _CategoryModel;

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);
}
