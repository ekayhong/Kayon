class Plan {
  final String id;
  final String code;
  final String name;
  final String? description;
  final int priceMinor;
  final String currency;
  final String billingPeriod;
  final bool active;
  final List<String> features;

  Plan({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    required this.priceMinor,
    required this.currency,
    required this.billingPeriod,
    required this.active,
    required this.features,
  });

  double get price => priceMinor / 100.0;
}
