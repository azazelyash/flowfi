import 'package:intl/intl.dart';
import '../data/models/category_model.dart';
import '../data/models/enums.dart';
import '../data/models/transaction_model.dart';

class MonthlyBalanceSnapshot {
  final String monthKey;
  final String displayMonth;
  final double income;
  final double expense;
  final double netBalance;

  const MonthlyBalanceSnapshot({
    required this.monthKey,
    required this.displayMonth,
    required this.income,
    required this.expense,
    required this.netBalance,
  });
}

class CategoryShare {
  final CategoryModel category;
  final double totalAmount;
  final double percentage;

  const CategoryShare({
    required this.category,
    required this.totalAmount,
    required this.percentage,
  });
}

class NetBalanceResult {
  final double lifetimeIncome;
  final double lifetimeExpense;
  final double netBalance;
  final double savingsRatePercentage;
  final int totalMonthsCount;
  final List<MonthlyBalanceSnapshot> monthlySnapshots;
  final List<CategoryShare> topExpenseCategories;
  final List<CategoryShare> topIncomeCategories;

  const NetBalanceResult({
    required this.lifetimeIncome,
    required this.lifetimeExpense,
    required this.netBalance,
    required this.savingsRatePercentage,
    required this.totalMonthsCount,
    required this.monthlySnapshots,
    required this.topExpenseCategories,
    required this.topIncomeCategories,
  });
}

/// Standalone top-level computation function for Isolate.run()
NetBalanceResult computeNetBalanceStats(
  List<TransactionModel> txs,
  List<CategoryModel> categories,
) {
  double totalIncome = 0;
  double totalExpense = 0;

  final Map<String, _MonthAccumulator> monthMap = {};
  final Map<String, double> catExpenseMap = {};
  final Map<String, double> catIncomeMap = {};

  for (final tx in txs) {
    if (tx.status != TransactionStatus.confirmed) continue;

    final monthKey = '${tx.date.year}-${tx.date.month.toString().padLeft(2, '0')}';
    final monthAcc = monthMap.putIfAbsent(
      monthKey,
      () => _MonthAccumulator(tx.date),
    );

    if (tx.type == TransactionType.income) {
      totalIncome += tx.amount;
      monthAcc.income += tx.amount;
      catIncomeMap[tx.categoryId] = (catIncomeMap[tx.categoryId] ?? 0) + tx.amount;
    } else if (tx.type == TransactionType.expense) {
      totalExpense += tx.amount;
      monthAcc.expense += tx.amount;
      catExpenseMap[tx.categoryId] = (catExpenseMap[tx.categoryId] ?? 0) + tx.amount;
    }
  }

  final netBalance = totalIncome - totalExpense;
  final savingsRate = totalIncome > 0 ? (netBalance / totalIncome) * 100 : 0.0;

  // Build sorted monthly snapshots (latest first)
  final sortedMonthKeys = monthMap.keys.toList()..sort((a, b) => b.compareTo(a));
  final monthlySnapshots = sortedMonthKeys.map((key) {
    final acc = monthMap[key]!;
    return MonthlyBalanceSnapshot(
      monthKey: key,
      displayMonth: DateFormat('MMM yyyy').format(acc.date),
      income: acc.income,
      expense: acc.expense,
      netBalance: acc.income - acc.expense,
    );
  }).toList();

  // Build Category Shares
  final topExpenseCategories = _buildCategoryShares(catExpenseMap, totalExpense, categories);
  final topIncomeCategories = _buildCategoryShares(catIncomeMap, totalIncome, categories);

  return NetBalanceResult(
    lifetimeIncome: totalIncome,
    lifetimeExpense: totalExpense,
    netBalance: netBalance,
    savingsRatePercentage: savingsRate.clamp(0.0, 100.0),
    totalMonthsCount: monthMap.length,
    monthlySnapshots: monthlySnapshots,
    topExpenseCategories: topExpenseCategories,
    topIncomeCategories: topIncomeCategories,
  );
}

List<CategoryShare> _buildCategoryShares(
  Map<String, double> catMap,
  double totalSum,
  List<CategoryModel> categories,
) {
  if (totalSum <= 0) return [];
  final list = <CategoryShare>[];

  catMap.forEach((catId, amount) {
    final cat = categories.firstWhere(
      (c) => c.id == catId,
      orElse: () => CategoryModel(
        id: catId,
        name: 'Other',
        iconName: 'category',
        colorHex: 0xFF94A3B8,
        type: TransactionType.expense,
      ),
    );
    final percentage = (amount / totalSum) * 100;
    list.add(CategoryShare(
      category: cat,
      totalAmount: amount,
      percentage: percentage,
    ));
  });

  list.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
  return list;
}

class _MonthAccumulator {
  final DateTime date;
  double income = 0;
  double expense = 0;
  _MonthAccumulator(this.date);
}
