import 'dart:convert';

import 'package:dio/dio.dart';
import '../../domain/exceptions/billing_exceptions.dart';
import '../../domain/entities/plan.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/repositories/billing_repository.dart';
import '../models/plan_model.dart';
import '../models/subscription_model.dart';

class BillingRepositoryImpl implements BillingRepository {
  final Dio dio;
  final String baseUrl;

  BillingRepositoryImpl({required this.dio, required this.baseUrl});

  List<String> _candidateBaseUrls() {
    final normalized = baseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
    final hasApiSuffix = normalized.toLowerCase().endsWith('/api');

    final candidates = <String>[normalized];
    if (hasApiSuffix) {
      candidates.add(normalized.substring(0, normalized.length - 4));
    } else {
      candidates.add('$normalized/api');
    }

    return candidates.where((c) => c.isNotEmpty).toSet().toList();
  }

  Future<Response<dynamic>> _getWithFallback(String path) async {
    DioException? last404;
    final candidates = _candidateBaseUrls();

    for (var i = 0; i < candidates.length; i++) {
      final url = '${candidates[i]}$path';
      try {
        return await dio.get(url);
      } on DioException catch (e) {
        final statusCode = e.response?.statusCode;
        final isLast = i == candidates.length - 1;
        if (statusCode == 404 && !isLast) {
          last404 = e;
          continue;
        }
        rethrow;
      }
    }

    if (last404 != null) {
      throw BillingEndpointUnavailableException(
        path: path,
        attemptedUrls: candidates.map((base) => '$base$path').toList(),
      );
    }

    throw DioException(requestOptions: RequestOptions(path: path));
  }

  Future<Response<dynamic>> _postWithFallback(
    String path, {
    Object? data,
  }) async {
    DioException? last404;
    final candidates = _candidateBaseUrls();

    for (var i = 0; i < candidates.length; i++) {
      final url = '${candidates[i]}$path';
      try {
        return await dio.post(url, data: data);
      } on DioException catch (e) {
        final statusCode = e.response?.statusCode;
        final isLast = i == candidates.length - 1;
        if (statusCode == 404 && !isLast) {
          last404 = e;
          continue;
        }
        rethrow;
      }
    }

    if (last404 != null) {
      throw BillingEndpointUnavailableException(
        path: path,
        attemptedUrls: candidates.map((base) => '$base$path').toList(),
      );
    }

    throw DioException(requestOptions: RequestOptions(path: path));
  }

  @override
  Future<List<Plan>> getPlans() async {
    final response = await _getWithFallback('/donation/plans');
    final data = response.data;
    if (data is String && data.trim().isEmpty) {
      return [];
    }

    dynamic decoded;
    try {
      decoded = data is String ? jsonDecode(data) : data;
    } catch (_) {
      return [];
    }
    final List<dynamic> items;

    if (decoded is List) {
      items = decoded;
    } else if (decoded is Map && decoded['items'] is List) {
      items = decoded['items'] as List<dynamic>;
    } else if (decoded is Map && decoded['data'] is List) {
      items = decoded['data'] as List<dynamic>;
    } else {
      return [];
    }

    return items.map((json) => PlanModel.fromJson(json)).toList();
  }

  @override
  Future<Plan> getPlanById(String id) async {
    final response = await _getWithFallback('/donation/plans/$id');
    return PlanModel.fromJson(response.data);
  }

  @override
  Future<Subscription?> getCurrentSubscription(String customerId) async {
    try {
      final response = await _getWithFallback(
        '/donation/subscriptions/by-customer/$customerId',
      );
      final subscriptions = (response.data as List)
          .map((json) => SubscriptionModel.fromJson(json))
          .toList();
      return subscriptions.where((s) => s.isActive).firstOrNull;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Subscription> createSubscription(
    String customerId,
    String planId,
  ) async {
    final response = await _postWithFallback(
      '/donation/subscriptions',
      data: {'customerId': customerId, 'planId': planId},
    );
    return SubscriptionModel.fromJson(response.data);
  }

  @override
  Future<Subscription> cancelSubscription(String subscriptionId) async {
    final response = await _postWithFallback(
      '/donation/subscriptions/$subscriptionId/cancel',
    );
    return SubscriptionModel.fromJson(response.data);
  }

  @override
  Future<Map<String, dynamic>> createPaymentIntent(
    String customerId,
    int amountMinor,
    String currency,
  ) async {
    final response = await _postWithFallback(
      '/donation/payments/intent',
      data: {
        'customerId': customerId,
        'amountMinor': amountMinor,
        'currency': currency,
      },
    );
    return response.data;
  }

  @override
  Future<Map<String, dynamic>> createDonationPaymentIntent({
    required int amountMinor,
    required String currency,
    String? userId,
    String? customerEmail,
  }) async {
    final response = await _postWithFallback(
      '/donation/donations/intent',
      data: {
        'amountMinor': amountMinor,
        'currency': currency,
        'userId': userId,
        'customerEmail': customerEmail,
      },
    );
    return response.data;
  }

  @override
  Future<Map<String, dynamic>> createDonationSubscriptionIntent({
    required int amountMinor,
    required String currency,
    String? userId,
    String? customerEmail,
  }) async {
    final response = await _postWithFallback(
      '/donation/donations/subscription-intent',
      data: {
        'amountMinor': amountMinor,
        'currency': currency,
        'userId': userId,
        'customerEmail': customerEmail,
      },
    );
    return response.data;
  }

  @override
  Future<String?> createDonationCheckout({
    required int amountMinor,
    required String currency,
    required bool recurring,
    String? userId,
    String? customerEmail,
  }) async {
    final response = await _postWithFallback(
      '/donation/donations/checkout',
      data: {
        'amountMinor': amountMinor,
        'currency': currency,
        'interval': recurring ? 'monthly' : 'one_time',
        'userId': userId,
        'customerEmail': customerEmail,
      },
    );

    final data = response.data;
    if (data is Map && data['url'] is String) {
      return data['url'] as String;
    }
    return null;
  }
}
