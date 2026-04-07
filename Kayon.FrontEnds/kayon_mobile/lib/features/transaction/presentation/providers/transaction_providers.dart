import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../../core/services/dio_service.dart';
import '../../data/datasources/transaction_remote_datasource.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/usecases/transaction_usecases.dart';

final dioProvider = Provider<Dio>((ref) {
  return DioService().client;
});

final transactionRemoteDataSourceProvider =
    Provider<TransactionRemoteDataSource>((ref) {
      final dio = ref.watch(dioProvider);
      return TransactionRemoteDataSource(dio);
    });

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final remoteDataSource = ref.watch(transactionRemoteDataSourceProvider);
  return TransactionRepositoryImpl(remoteDataSource);
});

final getTransactionsUseCaseProvider = Provider<GetTransactionsUseCase>((ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return GetTransactionsUseCase(repository);
});

final getTransactionByIdUseCaseProvider = Provider<GetTransactionByIdUseCase>((
  ref,
) {
  final repository = ref.watch(transactionRepositoryProvider);
  return GetTransactionByIdUseCase(repository);
});

final createTransactionUseCaseProvider = Provider<CreateTransactionUseCase>((
  ref,
) {
  final repository = ref.watch(transactionRepositoryProvider);
  return CreateTransactionUseCase(repository);
});

final createDealFromContactUseCaseProvider =
    Provider<CreateDealFromContactUseCase>((ref) {
      return CreateDealFromContactUseCase();
    });

final updateTransactionUseCaseProvider = Provider<UpdateTransactionUseCase>((
  ref,
) {
  final repository = ref.watch(transactionRepositoryProvider);
  return UpdateTransactionUseCase(repository);
});

final deleteTransactionUseCaseProvider = Provider<DeleteTransactionUseCase>((
  ref,
) {
  final repository = ref.watch(transactionRepositoryProvider);
  return DeleteTransactionUseCase(repository);
});

final transactionsProvider = FutureProvider.autoDispose
    .family<List<Transaction>, String?>((ref, statut) async {
      final useCase = ref.watch(getTransactionsUseCaseProvider);
      return useCase(statut: statut);
    });

final transactionDetailProvider = FutureProvider.autoDispose
    .family<Transaction, String>((ref, id) async {
      final useCase = ref.watch(getTransactionByIdUseCaseProvider);
      return useCase(id);
    });
