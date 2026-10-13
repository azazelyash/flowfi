import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../data/datasources/salary_local_data_source.dart';
import '../data/models/enums.dart';
import '../data/models/fixed_expense_model.dart';
import '../data/models/salary_config_model.dart';
import '../data/models/transaction_model.dart';
import 'category_controller.dart';
import 'transaction_controller.dart';

class SalaryPlannerState {
  final SalaryConfigModel config;
  final List<FixedExpenseModel> fixedExpenses;
  final DateTime cycleStart;
  final DateTime cycleEnd;
  final int cycleOffset;
  final String cycleKey;
  final Map<String, bool> cycleChecklist;
  final double baseSalary;
  final double freelanceIncome;
  final double totalCycleSalary;
  final double totalPlannedFixedExpenses;
  final double totalPaidFixedExpenses;
  final double leftoverAfterFixed;
  final double variableExpenses;
  final double remainingCycleBalance;
  final bool usedSavings;
  final double savingsDeficit;
  final List<TransactionModel> cycleTransactions;

  const SalaryPlannerState({
    required this.config,
    required this.fixedExpenses,
    required this.cycleStart,
    required this.cycleEnd,
    required this.cycleOffset,
    required this.cycleKey,
    required this.cycleChecklist,
    required this.baseSalary,
    required this.freelanceIncome,
    required this.totalCycleSalary,
    required this.totalPlannedFixedExpenses,
    required this.totalPaidFixedExpenses,
    required this.leftoverAfterFixed,
    required this.variableExpenses,
    required this.remainingCycleBalance,
    required this.usedSavings,
    required this.savingsDeficit,
    required this.cycleTransactions,
  });

  SalaryPlannerState copyWith({
    SalaryConfigModel? config,
    List<FixedExpenseModel>? fixedExpenses,
    DateTime? cycleStart,
    DateTime? cycleEnd,
    int? cycleOffset,
    String? cycleKey,
    Map<String, bool>? cycleChecklist,
    double? baseSalary,
    double? freelanceIncome,
    double? totalCycleSalary,
    double? totalPlannedFixedExpenses,
    double? totalPaidFixedExpenses,
    double? leftoverAfterFixed,
    double? variableExpenses,
    double? remainingCycleBalance,
    bool? usedSavings,
    double? savingsDeficit,
    List<TransactionModel>? cycleTransactions,
  }) {
    return SalaryPlannerState(
      config: config ?? this.config,
      fixedExpenses: fixedExpenses ?? this.fixedExpenses,
      cycleStart: cycleStart ?? this.cycleStart,
      cycleEnd: cycleEnd ?? this.cycleEnd,
      cycleOffset: cycleOffset ?? this.cycleOffset,
      cycleKey: cycleKey ?? this.cycleKey,
      cycleChecklist: cycleChecklist ?? this.cycleChecklist,
      baseSalary: baseSalary ?? this.baseSalary,
      freelanceIncome: freelanceIncome ?? this.freelanceIncome,
      totalCycleSalary: totalCycleSalary ?? this.totalCycleSalary,
      totalPlannedFixedExpenses:
          totalPlannedFixedExpenses ?? this.totalPlannedFixedExpenses,
      totalPaidFixedExpenses:
          totalPaidFixedExpenses ?? this.totalPaidFixedExpenses,
      leftoverAfterFixed: leftoverAfterFixed ?? this.leftoverAfterFixed,
      variableExpenses: variableExpenses ?? this.variableExpenses,
      remainingCycleBalance:
          remainingCycleBalance ?? this.remainingCycleBalance,
      usedSavings: usedSavings ?? this.usedSavings,
      savingsDeficit: savingsDeficit ?? this.savingsDeficit,
      cycleTransactions: cycleTransactions ?? this.cycleTransactions,
    );
  }
}

class SalaryCycleOption {
  final int offset;
  final DateTime start;
  final DateTime end;
  final String cycleKey;
  final bool isCurrent;
  final bool hasData;
  final int transactionCount;

  const SalaryCycleOption({
    required this.offset,
    required this.start,
    required this.end,
    required this.cycleKey,
    required this.isCurrent,
    required this.hasData,
    required this.transactionCount,
  });
}

class SalaryPlannerNotifier extends StateNotifier<SalaryPlannerState> {
  final Ref _ref;
  final SalaryLocalDataSource _dataSource = const SalaryLocalDataSource();
  int _currentOffset = 0;

  SalaryPlannerNotifier(this._ref)
      : super(_initialState(const SalaryLocalDataSource())) {
    _computeState();
  }

  static SalaryPlannerState _initialState(SalaryLocalDataSource ds) {
    final cfg = ds.getSalaryConfig();
    final now = DateTime.now();
    final cycle = _computeCycleDates(cfg.salaryDay, now, 0);
    return SalaryPlannerState(
      config: cfg,
      fixedExpenses: ds.getFixedExpenses(),
      cycleStart: cycle.start,
      cycleEnd: cycle.end,
      cycleOffset: 0,
      cycleKey: cycle.cycleKey,
      cycleChecklist: ds.getCycleChecklist(cycle.cycleKey),
      baseSalary: cfg.baseSalary,
      freelanceIncome: 0.0,
      totalCycleSalary: cfg.baseSalary,
      totalPlannedFixedExpenses: 0.0,
      totalPaidFixedExpenses: 0.0,
      leftoverAfterFixed: cfg.baseSalary,
      variableExpenses: 0.0,
      remainingCycleBalance: cfg.baseSalary,
      usedSavings: false,
      savingsDeficit: 0.0,
      cycleTransactions: const [],
    );
  }

  static ({DateTime start, DateTime end, String cycleKey}) _computeCycleDates(
    int salaryDay,
    DateTime now,
    int offset,
  ) {
    int year = now.year;
    int month = now.month;

    if (now.day < salaryDay) {
      month -= 1;
      if (month < 1) {
        month = 12;
        year -= 1;
      }
    }

    month += offset;
    while (month < 1) {
      month += 12;
      year -= 1;
    }
    while (month > 12) {
      month -= 12;
      year += 1;
    }

    final daysInMonth = DateTime(year, month + 1, 0).day;
    final actualStartDay = salaryDay.clamp(1, daysInMonth);
    final start = DateTime(year, month, actualStartDay, 0, 0, 0);

    int nextMonth = month + 1;
    int nextYear = year;
    if (nextMonth > 12) {
      nextMonth = 1;
      nextYear += 1;
    }
    final daysInNextMonth = DateTime(nextYear, nextMonth + 1, 0).day;
    final actualEndDay = salaryDay.clamp(1, daysInNextMonth);
    final end = DateTime(nextYear, nextMonth, actualEndDay, 23, 59, 59, 999)
        .subtract(const Duration(days: 1));

    final cycleKey =
        '${DateFormat('yyyyMMdd').format(start)}_${DateFormat('yyyyMMdd').format(end)}';
    return (start: start, end: end, cycleKey: cycleKey);
  }

  void _computeState() {
    final cfg = _dataSource.getSalaryConfig();
    final fixedExpenses = _dataSource.getFixedExpenses();
    final now = DateTime.now();
    final cycle = _computeCycleDates(cfg.salaryDay, now, _currentOffset);
    final storedChecklist = _dataSource.getCycleChecklist(cycle.cycleKey);
    final txLinks = _dataSource.getTxFixedLinks();

    final allTxs = _ref.read(transactionControllerProvider).allTransactionsList;
    final categories = _ref.read(categoryControllerProvider);

    // Filter confirmed transactions inside cycle
    final cycleTxs = allTxs.where((tx) {
      if (tx.status != TransactionStatus.confirmed) return false;
      return !tx.date.isBefore(cycle.start) && !tx.date.isAfter(cycle.end);
    }).toList();

    // If changing cycle and there is no data present for that cycle,
    // show 0 and do not leak current cycle data.
    final hasData = cycleTxs.isNotEmpty || storedChecklist.isNotEmpty;
    if (_currentOffset != 0 && !hasData) {
      state = SalaryPlannerState(
        config: cfg,
        fixedExpenses: const [],
        cycleStart: cycle.start,
        cycleEnd: cycle.end,
        cycleOffset: _currentOffset,
        cycleKey: cycle.cycleKey,
        cycleChecklist: const {},
        baseSalary: 0.0,
        freelanceIncome: 0.0,
        totalCycleSalary: 0.0,
        totalPlannedFixedExpenses: 0.0,
        totalPaidFixedExpenses: 0.0,
        leftoverAfterFixed: 0.0,
        variableExpenses: 0.0,
        remainingCycleBalance: 0.0,
        usedSavings: false,
        savingsDeficit: 0.0,
        cycleTransactions: const [],
      );
      return;
    }

    // Auto-detect if an expense in this cycle was linked to fixed expense
    final linkedFixedIdsInCycle = <String>{};
    for (final tx in cycleTxs) {
      if (tx.type == TransactionType.expense) {
        final linkedId = txLinks[tx.id];
        if (linkedId != null) {
          linkedFixedIdsInCycle.add(linkedId);
        } else {
          for (final fe in fixedExpenses) {
            if (tx.note.toLowerCase().contains(fe.name.toLowerCase()) ||
                tx.note.contains('[Fixed: ${fe.id}]')) {
              linkedFixedIdsInCycle.add(fe.id);
            }
          }
        }
      }
    }

    // Identify Freelance & Salary Income
    double freelance = 0.0;
    double cycleSalaryIncome = 0.0;
    for (final tx in cycleTxs) {
      if (tx.type == TransactionType.income) {
        final cat = categories.where((c) => c.id == tx.categoryId).firstOrNull;
        final catName = cat?.name.toLowerCase() ?? '';
        final noteLower = tx.note.toLowerCase();

        final isFreelance = (cfg.freelanceCategoryId != null &&
                tx.categoryId == cfg.freelanceCategoryId) ||
            catName.contains('freelance') ||
            noteLower.contains('freelance');

        if (isFreelance) {
          freelance += tx.amount;
        } else {
          cycleSalaryIncome += tx.amount;
        }
      }
    }

    // For current cycle, use configured baseSalary as baseline.
    // For historical/other cycles, use actual logged salary income.
    final baseSalary = _currentOffset == 0 ? cfg.baseSalary : cycleSalaryIncome;
    final totalSalary = baseSalary + freelance;

    // For historical cycles, only include fixed expenses that were recorded
    // in checklist or linked to transactions in that cycle.
    final cycleFixedExpenses = _currentOffset == 0
        ? fixedExpenses
        : fixedExpenses
            .where((fe) =>
                storedChecklist.containsKey(fe.id) ||
                linkedFixedIdsInCycle.contains(fe.id))
            .toList();

    // Fixed Expenses & Paid State
    double plannedFixed = 0.0;
    double paidFixed = 0.0;
    final effectiveChecklist = Map<String, bool>.from(storedChecklist);

    for (final fe in cycleFixedExpenses) {
      plannedFixed += fe.amount;
      final isPaid =
          effectiveChecklist[fe.id] == true || linkedFixedIdsInCycle.contains(fe.id);
      effectiveChecklist[fe.id] = isPaid;
      if (isPaid) {
        paidFixed += fe.amount;
      }
    }

    final leftoverAfterFixed = totalSalary > 0 ? (totalSalary - plannedFixed) : 0.0;

    // Variable expenses: expenses that are NOT fixed expenses
    double variableExp = 0.0;
    for (final tx in cycleTxs) {
      if (tx.type == TransactionType.expense) {
        final linkedId = txLinks[tx.id];
        final isFixed = (linkedId != null &&
                fixedExpenses.any((fe) => fe.id == linkedId)) ||
            fixedExpenses.any((fe) =>
                tx.note.toLowerCase().contains(fe.name.toLowerCase()) ||
                tx.note.contains('[Fixed: ${fe.id}]'));
        if (!isFixed) {
          variableExp += tx.amount;
        }
      }
    }

    // Remaining money for the cycle
    final remaining = totalSalary - (paidFixed + variableExp);
    final usedSavings = totalSalary > 0
        ? remaining < 0
        : (paidFixed + variableExp > 0);
    final deficit = usedSavings ? remaining.abs() : 0.0;

    state = SalaryPlannerState(
      config: cfg,
      fixedExpenses: cycleFixedExpenses,
      cycleStart: cycle.start,
      cycleEnd: cycle.end,
      cycleOffset: _currentOffset,
      cycleKey: cycle.cycleKey,
      cycleChecklist: effectiveChecklist,
      baseSalary: baseSalary,
      freelanceIncome: freelance,
      totalCycleSalary: totalSalary,
      totalPlannedFixedExpenses: plannedFixed,
      totalPaidFixedExpenses: paidFixed,
      leftoverAfterFixed: leftoverAfterFixed,
      variableExpenses: variableExp,
      remainingCycleBalance: remaining,
      usedSavings: usedSavings,
      savingsDeficit: deficit,
      cycleTransactions: cycleTxs,
    );
  }

  void previousCycle() {
    _currentOffset -= 1;
    _computeState();
  }

  void nextCycle() {
    if (_currentOffset < 0) {
      _currentOffset += 1;
      _computeState();
    }
  }

  void resetToCurrentCycle() {
    _currentOffset = 0;
    _computeState();
  }

  void setCycleOffset(int offset) {
    if (offset <= 0) {
      _currentOffset = offset;
      _computeState();
    }
  }

  List<SalaryCycleOption> getAvailableCycles({int count = 12}) {
    final cfg = _dataSource.getSalaryConfig();
    final now = DateTime.now();
    final allTxs = _ref.read(transactionControllerProvider).allTransactionsList;
    final options = <SalaryCycleOption>[];

    for (int offset = 0; offset >= -count; offset--) {
      final cycle = _computeCycleDates(cfg.salaryDay, now, offset);
      final storedChecklist = _dataSource.getCycleChecklist(cycle.cycleKey);
      final txsInCycle = allTxs.where((tx) =>
          tx.status == TransactionStatus.confirmed &&
          !tx.date.isBefore(cycle.start) &&
          !tx.date.isAfter(cycle.end));
      final hasData = offset == 0 || txsInCycle.isNotEmpty || storedChecklist.isNotEmpty;

      options.add(SalaryCycleOption(
        offset: offset,
        start: cycle.start,
        end: cycle.end,
        cycleKey: cycle.cycleKey,
        isCurrent: offset == 0,
        hasData: hasData,
        transactionCount: txsInCycle.length,
      ));
    }

    return options;
  }

  Future<void> updateConfig({
    required int salaryDay,
    required double baseSalary,
    String? freelanceCategoryId,
  }) async {
    final updated = state.config.copyWith(
      salaryDay: salaryDay,
      baseSalary: baseSalary,
      freelanceCategoryId: freelanceCategoryId,
    );
    await _dataSource.saveSalaryConfig(updated);
    _computeState();
  }

  Future<void> addFixedExpense(FixedExpenseModel expense) async {
    final list = [...state.fixedExpenses, expense];
    await _dataSource.saveFixedExpenses(list);
    _computeState();
  }

  Future<void> updateFixedExpense(FixedExpenseModel expense) async {
    final list =
        state.fixedExpenses.map((e) => e.id == expense.id ? expense : e).toList();
    await _dataSource.saveFixedExpenses(list);
    _computeState();
  }

  Future<void> deleteFixedExpense(String expenseId) async {
    final list = state.fixedExpenses.where((e) => e.id != expenseId).toList();
    await _dataSource.saveFixedExpenses(list);
    _computeState();
  }

  Future<void> toggleFixedExpensePaid(String expenseId) async {
    final currentStatus = state.cycleChecklist[expenseId] ?? false;
    final newStatus = !currentStatus;
    await _dataSource.setExpensePaidStatus(
      cycleKey: state.cycleKey,
      fixedExpenseId: expenseId,
      isPaid: newStatus,
    );
    _computeState();
  }

  Future<void> linkTransactionToFixedExpense(
      String txId, String fixedExpenseId) async {
    await _dataSource.linkTxToFixedExpense(txId, fixedExpenseId);
    await _dataSource.setExpensePaidStatus(
      cycleKey: state.cycleKey,
      fixedExpenseId: fixedExpenseId,
      isPaid: true,
    );
    _computeState();
  }

  void refresh() {
    _computeState();
  }
}

final salaryPlannerProvider =
    StateNotifierProvider<SalaryPlannerNotifier, SalaryPlannerState>((ref) {
  final notifier = SalaryPlannerNotifier(ref);
  ref.listen(transactionControllerProvider, (prev, next) {
    notifier.refresh();
  });
  return notifier;
});
