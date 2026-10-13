class FixedExpenseModel {
  final String id;
  final String name;
  final double amount;
  final String categoryId;
  final int dueDay;
  final String? note;

  const FixedExpenseModel({
    required this.id,
    required this.name,
    required this.amount,
    required this.categoryId,
    this.dueDay = 1,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'amount': amount,
        'categoryId': categoryId,
        'dueDay': dueDay,
        'note': note,
      };

  factory FixedExpenseModel.fromJson(Map<String, dynamic> json) =>
      FixedExpenseModel(
        id: json['id'] as String,
        name: json['name'] as String,
        amount: (json['amount'] as num).toDouble(),
        categoryId: json['categoryId'] as String? ?? 'cat_bills',
        dueDay: (json['dueDay'] as num?)?.toInt() ?? 1,
        note: json['note'] as String?,
      );

  FixedExpenseModel copyWith({
    String? id,
    String? name,
    double? amount,
    String? categoryId,
    int? dueDay,
    String? note,
  }) {
    return FixedExpenseModel(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      dueDay: dueDay ?? this.dueDay,
      note: note ?? this.note,
    );
  }
}
