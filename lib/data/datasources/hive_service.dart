import 'package:hive_flutter/hive_flutter.dart';
import '../models/enums.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/budget_model.dart';
import '../models/savings_goal_model.dart';
import '../models/user_profile_model.dart';

class HiveService {
  const HiveService._();

  static const String transactionsBoxName = 'transactions';
  static const String categoriesBoxName = 'categories';
  static const String budgetsBoxName = 'budgets';
  static const String savingsBoxName = 'savings_goals';
  static const String userProfileBoxName = 'user_profile';
  static const String settingsBoxName = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(TransactionTypeAdapter());
    Hive.registerAdapter(TransactionStatusAdapter());
    Hive.registerAdapter(TransactionModelAdapter());
    Hive.registerAdapter(CategoryModelAdapter());
    Hive.registerAdapter(BudgetModelAdapter());
    Hive.registerAdapter(SavingsGoalModelAdapter());
    Hive.registerAdapter(UserProfileModelAdapter());

    await Hive.openBox<TransactionModel>(transactionsBoxName);
    await Hive.openBox<CategoryModel>(categoriesBoxName);
    await Hive.openBox<BudgetModel>(budgetsBoxName);
    await Hive.openBox<SavingsGoalModel>(savingsBoxName);
    await Hive.openBox<UserProfileModel>(userProfileBoxName);
    await Hive.openBox(settingsBoxName);
  }

  static Box<TransactionModel> get transactionsBox =>
      Hive.box<TransactionModel>(transactionsBoxName);

  static Box<CategoryModel> get categoriesBox =>
      Hive.box<CategoryModel>(categoriesBoxName);

  static Box<BudgetModel> get budgetsBox =>
      Hive.box<BudgetModel>(budgetsBoxName);

  static Box<SavingsGoalModel> get savingsBox =>
      Hive.box<SavingsGoalModel>(savingsBoxName);

  static Box<UserProfileModel> get userProfileBox =>
      Hive.box<UserProfileModel>(userProfileBoxName);

  static Box get settingsBox => Hive.box(settingsBoxName);

  static List<String> get dismissedDraftSignatures {
    if (!Hive.isBoxOpen(settingsBoxName)) return [];
    final list = settingsBox.get('dismissed_draft_signatures', defaultValue: <String>[]);
    return List<String>.from(list as Iterable);
  }

  static Future<void> addDismissedDraftSignature(String signature) async {
    if (!Hive.isBoxOpen(settingsBoxName)) return;
    final list = dismissedDraftSignatures;
    if (!list.contains(signature)) {
      list.add(signature);
      await settingsBox.put('dismissed_draft_signatures', list);
    }
  }

  static double? get latestBankBalance {
    if (!Hive.isBoxOpen(settingsBoxName)) return null;
    final val = settingsBox.get('latest_bank_balance');
    if (val is num) return val.toDouble();
    return null;
  }

  static DateTime? get latestBankBalanceTime {
    if (!Hive.isBoxOpen(settingsBoxName)) return null;
    final val = settingsBox.get('latest_bank_balance_time');
    if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
    return null;
  }

  static String? get latestBankBalanceSnippet {
    if (!Hive.isBoxOpen(settingsBoxName)) return null;
    return settingsBox.get('latest_bank_balance_snippet') as String?;
  }

  static bool get isBankBalanceSyncEnabled {
    if (!Hive.isBoxOpen(settingsBoxName)) return true;
    return settingsBox.get('sync_bank_balance_enabled', defaultValue: true) as bool;
  }

  static Future<void> setBankBalanceSyncEnabled(bool enabled) async {
    if (!Hive.isBoxOpen(settingsBoxName)) return;
    await settingsBox.put('sync_bank_balance_enabled', enabled);
  }

  static Future<void> saveLatestBankBalance(double balance, DateTime timestamp, [String? snippet]) async {
    if (!Hive.isBoxOpen(settingsBoxName)) return;
    await settingsBox.put('latest_bank_balance', balance);
    await settingsBox.put('latest_bank_balance_time', timestamp.millisecondsSinceEpoch);
    if (snippet != null) {
      await settingsBox.put('latest_bank_balance_snippet', snippet);
    }
  }

  static Future<void> clearBankBalanceDiscrepancy() async {
    if (!Hive.isBoxOpen(settingsBoxName)) return;
    await settingsBox.delete('latest_bank_balance');
    await settingsBox.delete('latest_bank_balance_time');
    await settingsBox.delete('latest_bank_balance_snippet');
  }
}
