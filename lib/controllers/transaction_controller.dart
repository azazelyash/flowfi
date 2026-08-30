import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/local_data_source.dart';
import '../data/models/enums.dart';
import '../data/models/transaction_model.dart';
import '../data/repositories/i_transaction_repository.dart';
import '../data/repositories/transaction_repository.dart';

final transactionRepositoryProvider = Provider<ITransactionRepository>((ref) {
  return TransactionRepository(const LocalDataSource());
});

class TransactionState {
  final DateTime selectedMonth;
  final List<TransactionModel> transactions;
  final bool isLoading;

  const TransactionState({
    required this.selectedMonth,
    required this.transactions,
    this.isLoading = false,
  });

  TransactionState copyWith({
    DateTime? selectedMonth,
    List<TransactionModel>? transactions,
    bool? isLoading,
  }) {
    return TransactionState(
      selectedMonth: selectedMonth ?? this.selectedMonth,
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  List<TransactionModel> get confirmedTransactions =>
      transactions.where((t) => t.status == TransactionStatus.confirmed).toList();

  List<TransactionModel> get draftTransactions =>
      transactions.where((t) => t.status == TransactionStatus.draft).toList();
}

class TransactionController extends StateNotifier<TransactionState> {
  final ITransactionRepository _repository;

  TransactionController(this._repository)
      : super(TransactionState(selectedMonth: DateTime.now(), transactions: [])) {
    loadMonthTransactions(state.selectedMonth);
  }

  Future<void> loadMonthTransactions(DateTime monthDate) async {
    state = state.copyWith(isLoading: true, selectedMonth: monthDate);
    final txs = await _repository.getTransactionsForMonth(monthDate);
    state = state.copyWith(transactions: txs, isLoading: false);
  }

  Future<void> changeMonth(DateTime newMonth) async {
    await loadMonthTransactions(newMonth);
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    await _repository.saveTransaction(transaction);
    await loadMonthTransactions(state.selectedMonth);
  }

  Future<void> approveDraftTransaction(TransactionModel draftTx) async {
    final updated = draftTx.copyWith(status: TransactionStatus.confirmed);
    await _repository.saveTransaction(updated);
    await loadMonthTransactions(state.selectedMonth);
  }

  Future<void> deleteTransaction(String id) async {
    await _repository.deleteTransaction(id);
    await loadMonthTransactions(state.selectedMonth);
  }
}

final transactionControllerProvider =
    StateNotifierProvider<TransactionController, TransactionState>((ref) {
  final repo = ref.watch(transactionRepositoryProvider);
  return TransactionController(repo);
});
