import 'dart:isolate';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/enums.dart';
import '../data/models/transaction_model.dart';
import 'transaction_controller.dart';

class MonthlySummaryData {
  final double totalIncome;
  final double totalExpenses;
  final double totalSavings;
  final double netSavings;
  final double safeSpendDaily;

  const MonthlySummaryData({
    required this.totalIncome,
    required this.totalExpenses,
    required this.totalSavings,
    required this.netSavings,
    required this.safeSpendDaily,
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

      for (final tx in transactions) {
        if (tx.status != TransactionStatus.confirmed) continue;
        switch (tx.type) {
          case TransactionType.income:
            income += tx.amount;
            break;
          case TransactionType.expense:
            expenses += tx.amount;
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

      return MonthlySummaryData(
        totalIncome: income,
        totalExpenses: expenses,
        totalSavings: savings,
        netSavings: net,
        safeSpendDaily: safeDaily,
      );
    });
  }
}

final monthlySummaryProvider = FutureProvider<MonthlySummaryData>((ref) async {
  final state = ref.watch(transactionControllerProvider);
  return await SummaryController.computeSummaryAsync(
      state.transactions, state.selectedMonth);
});
