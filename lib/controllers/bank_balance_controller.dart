import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/hive_service.dart';
import 'net_balance_controller.dart';

class BankBalanceSyncState {
  final double? bankBalance;
  final DateTime? bankBalanceTime;
  final String? snippet;
  final bool isSyncEnabled;
  final double netBalance;
  final double difference;
  final bool hasDiscrepancy;

  const BankBalanceSyncState({
    this.bankBalance,
    this.bankBalanceTime,
    this.snippet,
    this.isSyncEnabled = true,
    this.netBalance = 0.0,
    this.difference = 0.0,
    this.hasDiscrepancy = false,
  });

  BankBalanceSyncState copyWith({
    double? bankBalance,
    DateTime? bankBalanceTime,
    String? snippet,
    bool? isSyncEnabled,
    double? netBalance,
    double? difference,
    bool? hasDiscrepancy,
  }) {
    return BankBalanceSyncState(
      bankBalance: bankBalance ?? this.bankBalance,
      bankBalanceTime: bankBalanceTime ?? this.bankBalanceTime,
      snippet: snippet ?? this.snippet,
      isSyncEnabled: isSyncEnabled ?? this.isSyncEnabled,
      netBalance: netBalance ?? this.netBalance,
      difference: difference ?? this.difference,
      hasDiscrepancy: hasDiscrepancy ?? this.hasDiscrepancy,
    );
  }
}

class BankBalanceSyncNotifier extends StateNotifier<BankBalanceSyncState> {
  final Ref _ref;

  BankBalanceSyncNotifier(this._ref) : super(const BankBalanceSyncState()) {
    refresh();
  }

  void refresh() {
    final isEnabled = HiveService.isBankBalanceSyncEnabled;
    final bankBal = HiveService.latestBankBalance;
    final balTime = HiveService.latestBankBalanceTime;
    final snippet = HiveService.latestBankBalanceSnippet;

    final netAsync = _ref.read(netBalanceProvider);
    final currentNet = netAsync.value?.netBalance ?? 0.0;

    if (!isEnabled || bankBal == null) {
      state = BankBalanceSyncState(
        bankBalance: bankBal,
        bankBalanceTime: balTime,
        snippet: snippet,
        isSyncEnabled: isEnabled,
        netBalance: currentNet,
        difference: 0.0,
        hasDiscrepancy: false,
      );
      return;
    }

    // Difference between latest SMS bank balance and Flowfi net balance
    final diff = bankBal - currentNet;
    // Discrepancy if difference exceeds 1 rupee (avoid floating-point imprecision)
    final hasMismatch = diff.abs() >= 1.0;

    state = BankBalanceSyncState(
      bankBalance: bankBal,
      bankBalanceTime: balTime,
      snippet: snippet,
      isSyncEnabled: isEnabled,
      netBalance: currentNet,
      difference: diff,
      hasDiscrepancy: hasMismatch,
    );
  }

  Future<void> setSyncEnabled(bool enabled) async {
    await HiveService.setBankBalanceSyncEnabled(enabled);
    refresh();
  }

  Future<void> dismissDiscrepancy() async {
    await HiveService.clearBankBalanceDiscrepancy();
    refresh();
  }
}

final bankBalanceSyncProvider =
    StateNotifierProvider<BankBalanceSyncNotifier, BankBalanceSyncState>((ref) {
  final notifier = BankBalanceSyncNotifier(ref);
  ref.listen(netBalanceProvider, (_, __) {
    notifier.refresh();
  });
  return notifier;
});
