import '../../domain/entities/plan.dart';

class PlanModel extends Plan {
  PlanModel({
    required super.id,
    required super.code,
    required super.name,
    super.description,
    required super.priceMinor,
    required super.currency,
    required super.billingPeriod,
    required super.active,
    required super.features,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    final rawFeatures = json['features'];
    final metadata = json['metadata'];
    final List<String> features;

    if (rawFeatures is List) {
      features = rawFeatures.map((value) => value.toString()).toList();
    } else if (rawFeatures is String) {
      features = rawFeatures
          .split(',')
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toList();
    } else if (metadata is Map && metadata['features'] is List) {
      features = (metadata['features'] as List)
          .map((value) => value.toString())
          .toList();
    } else {
      features = <String>[];
    }

    return PlanModel(
      id: (json['id'] ?? json['_id'] ?? '') as String,
      code: (json['code'] ?? '') as String,
      name: (json['name'] ?? '') as String,
      description: json['description'] as String?,
      priceMinor: (json['priceMinor'] ?? json['amountMinor'] ?? 0) as int,
      currency: (json['currency'] ?? 'EUR') as String,
      billingPeriod: (json['billingPeriod'] ?? json['interval'] ?? 'Month') as String,
      active: (json['active'] ?? true) as bool,
      features: features,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'description': description,
      'priceMinor': priceMinor,
      'currency': currency,
      'billingPeriod': billingPeriod,
      'active': active,
      'features': features,
    };
  }
}
