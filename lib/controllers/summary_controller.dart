import 'dart:isolate';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/enums.dart';
import '../data/models/transaction_model.dart';
import 'transaction_controller.dart';

class CategoryTotalItem {
  final String categoryId;
  final double amount;

  const CategoryTotalItem({required this.categoryId, required this.amount});
}

class MonthlySummaryData {
  final double totalIncome;
  final double totalExpenses;
  final double totalSavings;
  final double netSavings;
  final double safeSpendDaily;
  final List<CategoryTotalItem> categoryTotals;

  const MonthlySummaryData({
    required this.totalIncome,
    required this.totalExpenses,
    required this.totalSavings,
    required this.netSavings,
    required this.safeSpendDaily,
    required this.categoryTotals,
  });
}

class SummaryController {
  const SummaryController._();

  static Future<MonthlySummaryData> computeSummaryAsync(
      List<TransactionModel> transactions, DateTime selectedMonth) async {
    return await Isolate.run(() {
      double income = 0.0;
      double expenses = 0.0;
      double savings = 0.0;
      final Map<String, double> catMap = {};

      for (final tx in transactions) {
        if (tx.status != TransactionStatus.confirmed) continue;
        switch (tx.type) {
          case TransactionType.income:
            income += tx.amount;
            break;
          case TransactionType.expense:
            expenses += tx.amount;
            catMap[tx.categoryId] = (catMap[tx.categoryId] ?? 0) + tx.amount;
            break;
          case TransactionType.savings:
            savings += tx.amount;
            break;
        }
      }

      final net = income - expenses;
      final now = DateTime.now();
      final daysInMonth = DateTime(selectedMonth.year, selectedMonth.month + 1, 0).day;
      final remainingDays = (selectedMonth.month == now.month && selectedMonth.year == now.year)
          ? (daysInMonth - now.day + 1).clamp(1, daysInMonth)
          : daysInMonth;

      final safeDaily = (income - expenses - savings).clamp(0.0, double.infinity) / remainingDays;

      final catTotals = catMap.entries
          .map((e) => CategoryTotalItem(categoryId: e.key, amount: e.value))
          .toList()
        ..sort((a, b) => b.amount.compareTo(a.amount));

      return MonthlySummaryData(
        totalIncome: income,
        totalExpenses: expenses,
        totalSavings: savings,
        netSavings: net,
        safeSpendDaily: safeDaily,
        categoryTotals: catTotals,
      );
    });
  }
}

final monthlySummaryProvider = FutureProvider<MonthlySummaryData>((ref) async {
  final state = ref.watch(transactionControllerProvider);
  return await SummaryController.computeSummaryAsync(
      state.transactions, state.selectedMonth);
});

final summaryControllerProvider = Provider<MonthlySummaryData>((ref) {
  final summaryAsync = ref.watch(monthlySummaryProvider);
  return summaryAsync.valueOrNull ??
      const MonthlySummaryData(
        totalIncome: 0,
        totalExpenses: 0,
        totalSavings: 0,
        netSavings: 0,
        safeSpendDaily: 0,
        categoryTotals: [],
      );
});
