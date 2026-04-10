import '../entities/plan.dart';
import '../entities/subscription.dart';

abstract class BillingRepository {
  Future<List<Plan>> getPlans();
  Future<Plan> getPlanById(String id);
  Future<Subscription?> getCurrentSubscription(String customerId);
  Future<Subscription> createSubscription(String customerId, String planId);
  Future<Subscription> cancelSubscription(String subscriptionId);
  Future<Map<String, dynamic>> createPaymentIntent(
    String customerId,
    int amountMinor,
    String currency,
  );
  Future<Map<String, dynamic>> createDonationPaymentIntent({
    required int amountMinor,
    required String currency,
    String? userId,
    String? customerEmail,
  });
  Future<Map<String, dynamic>> createDonationSubscriptionIntent({
    required int amountMinor,
    required String currency,
    String? userId,
    String? customerEmail,
  });
  Future<String?> createDonationCheckout({
    required int amountMinor,
    required String currency,
    required bool recurring,
    String? userId,
    String? customerEmail,
  });
}
