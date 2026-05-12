import '../../domain/entities/subscription.dart';

class SubscriptionModel extends Subscription {
  SubscriptionModel({
    required super.id,
    required super.customerId,
    required super.planId,
    required super.status,
    required super.startDate,
    super.endDate,
    super.canceledAt,
    super.stripeSubscriptionId,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      planId: json['planId'] as String,
      status: json['status'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate'] as String) : null,
      canceledAt: json['canceledAt'] != null ? DateTime.parse(json['canceledAt'] as String) : null,
      stripeSubscriptionId: json['stripeSubscriptionId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'planId': planId,
      'status': status,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'canceledAt': canceledAt?.toIso8601String(),
      'stripeSubscriptionId': stripeSubscriptionId,
    };
  }
}
