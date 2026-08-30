import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';
import 'enums.dart';

part 'transaction_model.freezed.dart';
part 'transaction_model.g.dart';

@freezed
@HiveType(typeId: 2)
class TransactionModel with _$TransactionModel {
  const factory TransactionModel({
    @HiveField(0) required String id,
    @HiveField(1) required double amount,
    @HiveField(2) required TransactionType type,
    @HiveField(3) required String categoryId,
    @HiveField(4) required DateTime date,
    @HiveField(5) @Default('') String note,
    @HiveField(6) @Default(TransactionStatus.confirmed) TransactionStatus status,
    @HiveField(7) String? receiptImagePath,
    @HiveField(8) String? smsSender,
  }) = _TransactionModel;

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      _$TransactionModelFromJson(json);
}
