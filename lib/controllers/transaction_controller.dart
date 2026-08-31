import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/local_data_source.dart';
import '../data/models/category_model.dart';
import '../data/models/enums.dart';
import '../data/models/transaction_model.dart';
import '../data/repositories/i_transaction_repository.dart';
import '../data/repositories/transaction_repository.dart';
import '../services/notification_service.dart';
import '../services/sms_service.dart';

final transactionRepositoryProvider = Provider<ITransactionRepository>((ref) {
  return TransactionRepository(const LocalDataSource());
});

class TransactionState {
  final DateTime selectedMonth;
  final List<TransactionModel> transactions;
  final List<TransactionModel> allTransactionsList;
  final bool isLoading;

  const TransactionState({
    required this.selectedMonth,
    required this.transactions,
    this.allTransactionsList = const [],
    this.isLoading = false,
  });

  TransactionState copyWith({
    DateTime? selectedMonth,
    List<TransactionModel>? transactions,
    List<TransactionModel>? allTransactionsList,
    bool? isLoading,
  }) {
    return TransactionState(
      selectedMonth: selectedMonth ?? this.selectedMonth,
      transactions: transactions ?? this.transactions,
      allTransactionsList: allTransactionsList ?? this.allTransactionsList,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  List<TransactionModel> get confirmedTransactions =>
      transactions.where((t) => t.status == TransactionStatus.confirmed).toList();

  List<TransactionModel> get draftTransactions =>
      transactions.where((t) => t.status == TransactionStatus.draft).toList();

  List<TransactionModel> get allTransactions =>
      allTransactionsList.where((t) => t.status == TransactionStatus.confirmed).toList();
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
    final all = await _repository.getAllTransactions();
    state = state.copyWith(
      transactions: txs,
      allTransactionsList: all,
      isLoading: false,
    );
  }

  Future<void> refreshTransactions() async {
    await loadMonthTransactions(state.selectedMonth);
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

  Future<int> scanSmsDrafts({
    required List<CategoryModel> categories,
    required String currencySymbol,
  }) async {
    final drafts = await SmsService.scanBankSms(
      availableCategories: categories,
      currencySymbol: currencySymbol,
      existingTransactions: state.allTransactionsList,
    );

    for (final draft in drafts) {
      await _repository.saveTransaction(draft);
      await NotificationService.showDraftNotification(
        merchant: draft.note ?? 'Bank Transaction',
        amount: draft.amount,
        currencySymbol: currencySymbol,
      );
    }

    if (drafts.isNotEmpty) {
      await loadMonthTransactions(state.selectedMonth);
    }

    return drafts.length;
  }
}

final transactionControllerProvider =
    StateNotifierProvider<TransactionController, TransactionState>((ref) {
  final repo = ref.watch(transactionRepositoryProvider);
  return TransactionController(repo);
});
