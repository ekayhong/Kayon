import 'dart:convert';

import 'package:dio/dio.dart';
import '../../domain/entities/plan.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/repositories/billing_repository.dart';
import '../models/plan_model.dart';
import '../models/subscription_model.dart';

class BillingRepositoryImpl implements BillingRepository {
  final Dio dio;
  final String baseUrl;

  BillingRepositoryImpl({required this.dio, required this.baseUrl});

  @override
  Future<List<Plan>> getPlans() async {
    final response = await dio.get('$baseUrl/donation/plans');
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
    final response = await dio.get('$baseUrl/donation/plans/$id');
    return PlanModel.fromJson(response.data);
  }

  @override
  Future<Subscription?> getCurrentSubscription(String customerId) async {
    try {
      final response = await dio.get(
        '$baseUrl/donation/subscriptions/by-customer/$customerId',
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
    final response = await dio.post(
      '$baseUrl/donation/subscriptions',
      data: {'customerId': customerId, 'planId': planId},
    );
    return SubscriptionModel.fromJson(response.data);
  }

  @override
  Future<Subscription> cancelSubscription(String subscriptionId) async {
    final response = await dio.post(
      '$baseUrl/donation/subscriptions/$subscriptionId/cancel',
    );
    return SubscriptionModel.fromJson(response.data);
  }

  @override
  Future<Map<String, dynamic>> createPaymentIntent(
    String customerId,
    int amountMinor,
    String currency,
  ) async {
    final response = await dio.post(
      '$baseUrl/donation/payments/intent',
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
    final response = await dio.post(
      '$baseUrl/donation/donations/intent',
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
    final response = await dio.post(
      '$baseUrl/donation/donations/subscription-intent',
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
    final response = await dio.post(
      '$baseUrl/donation/donations/checkout',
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
