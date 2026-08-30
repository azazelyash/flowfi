import 'package:hive/hive.dart';

part 'enums.g.dart';

@HiveType(typeId: 0)
enum TransactionType {
  @HiveField(0)
  expense,
  @HiveField(1)
  income,
  @HiveField(2)
  savings,
}

@HiveType(typeId: 1)
enum TransactionStatus {
  @HiveField(0)
  draft,
  @HiveField(1)
  confirmed,
}
