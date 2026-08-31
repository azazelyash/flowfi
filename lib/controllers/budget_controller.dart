import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/datasources/local_data_source.dart';
import '../data/models/budget_model.dart';
import 'transaction_controller.dart';

class CategoryBudgetUsage {
  final String categoryId;
  final double limitAmount;
  final double spentAmount;

  const CategoryBudgetUsage({
    required this.categoryId,
    required this.limitAmount,
    required this.spentAmount,
  });

  double get percentage => limitAmount > 0 ? (spentAmount / limitAmount).clamp(0.0, 2.0) : 0.0;

  bool get isOverBudget => spentAmount > limitAmount && limitAmount > 0;
  bool get isWarning => percentage >= 0.75 && !isOverBudget;
}

class BudgetController extends StateNotifier<List<BudgetModel>> {
  final LocalDataSource _localDataSource;

  BudgetController(this._localDataSource) : super([]) {
    final now = DateTime.now();
    loadMonthBudgets(now.month, now.year);
  }

  void loadMonthBudgets(int month, int year) {
    state = _localDataSource.getBudgetsForMonth(month, year);
  }

  Future<void> setBudget(BudgetModel budget) async {
    await _localDataSource.saveBudget(budget);
    loadMonthBudgets(budget.month, budget.year);
  }

  Future<void> setCategoryBudget(String categoryId, double limitAmount) async {
    final now = DateTime.now();
    final budget = BudgetModel(
      id: '${categoryId}_${now.year}_${now.month}',
      categoryId: categoryId,
      limitAmount: limitAmount,
      month: now.month,
      year: now.year,
    );
    await setBudget(budget);
  }
}

final budgetControllerProvider =
    StateNotifierProvider<BudgetController, List<BudgetModel>>((ref) {
  return BudgetController(const LocalDataSource());
});

final categoryBudgetUsageProvider = Provider<List<CategoryBudgetUsage>>((ref) {
  final budgets = ref.watch(budgetControllerProvider);
  final txState = ref.watch(transactionControllerProvider);

  final categorySpentMap = <String, double>{};
  for (final tx in txState.confirmedTransactions) {
    categorySpentMap[tx.categoryId] = (categorySpentMap[tx.categoryId] ?? 0.0) + tx.amount;
  }

  return budgets.map((b) {
    return CategoryBudgetUsage(
      categoryId: b.categoryId,
      limitAmount: b.monthlyLimit,
      spentAmount: categorySpentMap[b.categoryId] ?? 0.0,
    );
  }).toList();
});
