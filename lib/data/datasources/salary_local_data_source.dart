import 'dart:convert';
import 'package:hive/hive.dart';
import '../models/fixed_expense_model.dart';
import '../models/salary_config_model.dart';
import 'hive_service.dart';

class SalaryLocalDataSource {
  const SalaryLocalDataSource();

  static const String _salaryConfigKey = 'salary_config';
  static const String _fixedExpensesKey = 'salary_fixed_expenses';
  static const String _cycleChecklistPrefix = 'salary_cycle_checklist_';
  static const String _txFixedLinksKey = 'tx_fixed_expense_links';

  Box get _box => HiveService.settingsBox;

  SalaryConfigModel getSalaryConfig() {
    if (!Hive.isBoxOpen(HiveService.settingsBoxName)) {
      return const SalaryConfigModel();
    }
    final raw = _box.get(_salaryConfigKey);
    if (raw == null) return const SalaryConfigModel();
    try {
      if (raw is Map) {
        return SalaryConfigModel.fromJson(Map<String, dynamic>.from(raw));
      } else if (raw is String) {
        return SalaryConfigModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      }
    } catch (_) {}
    return const SalaryConfigModel();
  }

  Future<void> saveSalaryConfig(SalaryConfigModel config) async {
    if (!Hive.isBoxOpen(HiveService.settingsBoxName)) return;
    await _box.put(_salaryConfigKey, config.toJson());
  }

  List<FixedExpenseModel> getFixedExpenses() {
    if (!Hive.isBoxOpen(HiveService.settingsBoxName)) return [];
    final raw = _box.get(_fixedExpensesKey);
    if (raw == null) return [];
    try {
      final list = raw as List;
      return list.map((item) {
        final map = item is Map ? Map<String, dynamic>.from(item) : jsonDecode(item as String) as Map<String, dynamic>;
        return FixedExpenseModel.fromJson(map);
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveFixedExpenses(List<FixedExpenseModel> expenses) async {
    if (!Hive.isBoxOpen(HiveService.settingsBoxName)) return;
    final jsonList = expenses.map((e) => e.toJson()).toList();
    await _box.put(_fixedExpensesKey, jsonList);
  }

  Map<String, bool> getCycleChecklist(String cycleKey) {
    if (!Hive.isBoxOpen(HiveService.settingsBoxName)) return {};
    final raw = _box.get('$_cycleChecklistPrefix$cycleKey');
    if (raw == null) return {};
    try {
      final map = Map<String, dynamic>.from(raw as Map);
      return map.map((k, v) => MapEntry(k, v == true));
    } catch (_) {
      return {};
    }
  }

  Future<void> setExpensePaidStatus({
    required String cycleKey,
    required String fixedExpenseId,
    required bool isPaid,
  }) async {
    if (!Hive.isBoxOpen(HiveService.settingsBoxName)) return;
    final current = getCycleChecklist(cycleKey);
    final updated = Map<String, bool>.from(current)..[fixedExpenseId] = isPaid;
    await _box.put('$_cycleChecklistPrefix$cycleKey', updated);
  }

  Map<String, String> getTxFixedLinks() {
    if (!Hive.isBoxOpen(HiveService.settingsBoxName)) return {};
    final raw = _box.get(_txFixedLinksKey);
    if (raw == null) return {};
    try {
      final map = Map<String, dynamic>.from(raw as Map);
      return map.map((k, v) => MapEntry(k, v.toString()));
    } catch (_) {
      return {};
    }
  }

  Future<void> linkTxToFixedExpense(String txId, String fixedExpenseId) async {
    if (!Hive.isBoxOpen(HiveService.settingsBoxName)) return;
    final current = getTxFixedLinks();
    final updated = Map<String, String>.from(current)..[txId] = fixedExpenseId;
    await _box.put(_txFixedLinksKey, updated);
  }
}
