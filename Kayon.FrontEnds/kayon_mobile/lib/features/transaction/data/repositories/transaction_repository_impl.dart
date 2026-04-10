import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_remote_datasource.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionRemoteDataSource remoteDataSource;

  TransactionRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Transaction>> getTransactions({int page = 1, int pageSize = 20, String? statut}) async {
    final result = await remoteDataSource.getTransactions(page: page, pageSize: pageSize, statut: statut);
    final items = result['items'] as List? ?? [];
    return items.map((json) => TransactionModel.fromJson(json).toEntity()).toList();
  }

  @override
  Future<Transaction> getTransactionById(String id) async {
    final model = await remoteDataSource.getTransactionById(id);
    return model.toEntity();
  }

  @override
  Future<Transaction> createTransaction(Transaction transaction) async {
    try {
      final data = _transactionToJson(transaction);
      final model = await remoteDataSource.createTransaction(data);
      return model.toEntity();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Transaction> updateTransaction(String id, Transaction transaction) async {
    final data = _transactionToJson(transaction);
    final model = await remoteDataSource.updateTransaction(id, data);
    return model.toEntity();
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await remoteDataSource.deleteTransaction(id);
  }

  Map<String, dynamic> _transactionToJson(Transaction transaction) {
    return {
      'reference': transaction.reference,
      'type': {
        'principal': transaction.type,
        if (transaction.sousType != null) 'sousType': transaction.sousType,
      },
      'statutPipeline': transaction.statutPipeline,
      'agentPrincipalId': transaction.agentPrincipalId,
      'probabiliteSucces': transaction.probabiliteSucces,
      'dateCreation': transaction.dateCreation.toUtc().toIso8601String(),
      if (transaction.dateCloturePrevue != null)
        'dateCloturePrevue': transaction.dateCloturePrevue!.toUtc().toIso8601String(),
      'biensPrincipaux': transaction.biensPrincipaux,
      'contacts': transaction.contacts.map((c) => {
        'contactId': c.contactId,
        'role': c.role,
        'principal': c.principal,
        'partageCoordonnees': c.partageCoordonnees,
      }).toList(),
      'financieres': {
        'prixVenteHT': transaction.financieres.prixVenteHT,
        'prixVenteTTC': transaction.financieres.prixVenteTTC,
        'commissionsAgence': transaction.financieres.commissionsAgence,
      },
      'valeurPipeline': transaction.valeurPipeline,
      'santeDeal': transaction.santeDeal,
      if (transaction.notes != null) 'notes': transaction.notes,
    };
  }
}
