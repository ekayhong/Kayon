import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../demo/demo_data.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  @override
  Future<List<Transaction>> fetchTransactions() async {
    return DemoData.transactions.map((item) => item.toEntity()).toList();
  }
}
