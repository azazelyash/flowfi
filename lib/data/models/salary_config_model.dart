class SalaryConfigModel {
  final int salaryDay;
  final double baseSalary;
  final String? freelanceCategoryId;

  const SalaryConfigModel({
    this.salaryDay = 1,
    this.baseSalary = 0.0,
    this.freelanceCategoryId,
  });

  Map<String, dynamic> toJson() => {
        'salaryDay': salaryDay,
        'baseSalary': baseSalary,
        'freelanceCategoryId': freelanceCategoryId,
      };

  factory SalaryConfigModel.fromJson(Map<String, dynamic> json) =>
      SalaryConfigModel(
        salaryDay: (json['salaryDay'] as num?)?.toInt() ?? 1,
        baseSalary: (json['baseSalary'] as num?)?.toDouble() ?? 0.0,
        freelanceCategoryId: json['freelanceCategoryId'] as String?,
      );

  SalaryConfigModel copyWith({
    int? salaryDay,
    double? baseSalary,
    String? freelanceCategoryId,
  }) {
    return SalaryConfigModel(
      salaryDay: salaryDay ?? this.salaryDay,
      baseSalary: baseSalary ?? this.baseSalary,
      freelanceCategoryId: freelanceCategoryId ?? this.freelanceCategoryId,
    );
  }
}
