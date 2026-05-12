import '../entities/transaction.dart';

abstract class TransactionRepository {
  Future<List<Transaction>> getTransactions({int page = 1, int pageSize = 20, String? statut});
  Future<Transaction> getTransactionById(String id);
  Future<Transaction> createTransaction(Transaction transaction);
  Future<Transaction> updateTransaction(String id, Transaction transaction);
  Future<void> deleteTransaction(String id);
}
