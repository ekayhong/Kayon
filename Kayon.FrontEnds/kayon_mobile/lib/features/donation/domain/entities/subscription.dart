class Subscription {
  final String id;
  final String customerId;
  final String planId;
  final String status;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime? canceledAt;
  final String? stripeSubscriptionId;

  Subscription({
    required this.id,
    required this.customerId,
    required this.planId,
    required this.status,
    required this.startDate,
    this.endDate,
    this.canceledAt,
    this.stripeSubscriptionId,
  });

  bool get isActive => status == 'Active';
  bool get isCanceled => status == 'Canceled';
}
