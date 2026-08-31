import 'hive_service.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/budget_model.dart';
import '../models/savings_goal_model.dart';
import '../models/user_profile_model.dart';

class LocalDataSource {
  const LocalDataSource();

  // Transactions
  List<TransactionModel> getTransactionsForMonth(DateTime monthDate) {
    final startOfMonth = DateTime(monthDate.year, monthDate.month, 1);
    final endOfMonth = DateTime(monthDate.year, monthDate.month + 1, 0, 23, 59, 59);

    return HiveService.transactionsBox.values.where((tx) {
      return tx.date.isAfter(startOfMonth.subtract(const Duration(seconds: 1))) &&
          tx.date.isBefore(endOfMonth.add(const Duration(seconds: 1)));
    }).toList();
  }

  List<TransactionModel> getAllTransactions() {
    return HiveService.transactionsBox.values.toList();
  }

  Future<void> saveTransaction(TransactionModel transaction) async {
    await HiveService.transactionsBox.put(transaction.id, transaction);
  }

  Future<void> deleteTransaction(String id) async {
    await HiveService.transactionsBox.delete(id);
  }

  // Categories
  List<CategoryModel> getAllCategories() {
    return HiveService.categoriesBox.values.toList();
  }

  Future<void> saveCategory(CategoryModel category) async {
    await HiveService.categoriesBox.put(category.id, category);
  }

  // Budgets
  List<BudgetModel> getBudgetsForMonth(int month, int year) {
    return HiveService.budgetsBox.values
        .where((b) => b.month == month && b.year == year)
        .toList();
  }

  Future<void> saveBudget(BudgetModel budget) async {
    await HiveService.budgetsBox.put(budget.id, budget);
  }

  // Savings Goals
  List<SavingsGoalModel> getAllSavingsGoals() {
    return HiveService.savingsBox.values.toList();
  }

  Future<void> saveSavingsGoal(SavingsGoalModel goal) async {
    await HiveService.savingsBox.put(goal.id, goal);
  }

  // User Profile
  UserProfileModel? getUserProfile() {
    return HiveService.userProfileBox.get('profile');
  }

  Future<void> saveUserProfile(UserProfileModel profile) async {
    await HiveService.userProfileBox.put('profile', profile);
  }
}
