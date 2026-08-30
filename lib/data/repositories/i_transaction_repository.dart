import '../models/transaction_model.dart';

abstract class ITransactionRepository {
  Future<List<TransactionModel>> getTransactionsForMonth(DateTime monthDate);
  Future<void> saveTransaction(TransactionModel transaction);
  Future<void> deleteTransaction(String id);
}
