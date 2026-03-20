import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

class GetTransactionsUseCase {
  final TransactionRepository repository;

  GetTransactionsUseCase(this.repository);

  Future<List<Transaction>> call({int page = 1, int pageSize = 20, String? statut}) {
    return repository.getTransactions(page: page, pageSize: pageSize, statut: statut);
  }
}

class GetTransactionByIdUseCase {
  final TransactionRepository repository;

  GetTransactionByIdUseCase(this.repository);

  Future<Transaction> call(String id) {
    return repository.getTransactionById(id);
  }
}

class CreateTransactionUseCase {
  final TransactionRepository repository;

  CreateTransactionUseCase(this.repository);

  Future<Transaction> call(Transaction transaction) {
    return repository.createTransaction(transaction);
  }
}

class UpdateTransactionUseCase {
  final TransactionRepository repository;

  UpdateTransactionUseCase(this.repository);

  Future<Transaction> call(String id, Transaction transaction) {
    return repository.updateTransaction(id, transaction);
  }
}

class DeleteTransactionUseCase {
  final TransactionRepository repository;

  DeleteTransactionUseCase(this.repository);

  Future<void> call(String id) {
    return repository.deleteTransaction(id);
  }
}
