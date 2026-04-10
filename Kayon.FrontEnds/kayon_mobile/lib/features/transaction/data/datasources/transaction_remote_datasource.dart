import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/transaction_model.dart';

class TransactionRemoteDataSource {
  final Dio _dio;

  TransactionRemoteDataSource(this._dio);

  Future<Map<String, dynamic>> getTransactions({
    int page = 1,
    int pageSize = 20,
    String? statut,
  }) async {
    final queryParams = {
      'page': page,
      'pageSize': pageSize,
      if (statut?.isNotEmpty ?? false) 'statut': statut,
    };

    final response = await _dio.get(
      '${ApiConstants.baseUrl}/transactions',
      queryParameters: queryParams,
    );

    return response.data;
  }

  Future<TransactionModel> getTransactionById(String id) async {
    final response = await _dio.get('${ApiConstants.baseUrl}/transactions/$id');
    return TransactionModel.fromJson(response.data);
  }

  Future<TransactionModel> createTransaction(Map<String, dynamic> data) async {
    final response = await _dio.post('${ApiConstants.baseUrl}/transactions', data: data);
    return TransactionModel.fromJson(response.data);
  }

  Future<TransactionModel> updateTransaction(String id, Map<String, dynamic> data) async {
    final response = await _dio.put('${ApiConstants.baseUrl}/transactions/$id', data: data);
    return TransactionModel.fromJson(response.data);
  }

  Future<void> deleteTransaction(String id) async {
    await _dio.delete('${ApiConstants.baseUrl}/transactions/$id');
  }
}
