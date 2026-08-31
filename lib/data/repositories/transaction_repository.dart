import '../datasources/local_data_source.dart';
import '../models/transaction_model.dart';
import 'i_transaction_repository.dart';

class TransactionRepository implements ITransactionRepository {
  final LocalDataSource _localDataSource;

  const TransactionRepository(this._localDataSource);

  @override
  Future<List<TransactionModel>> getTransactionsForMonth(DateTime monthDate) async {
    return _localDataSource.getTransactionsForMonth(monthDate);
  }

  @override
  Future<List<TransactionModel>> getAllTransactions() async {
    return _localDataSource.getAllTransactions();
  }

  @override
  Future<void> saveTransaction(TransactionModel transaction) async {
    await _localDataSource.saveTransaction(transaction);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await _localDataSource.deleteTransaction(id);
  }
}
