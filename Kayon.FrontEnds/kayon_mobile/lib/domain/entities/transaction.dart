class Transaction {
  const Transaction({
    required this.id,
    required this.propertyTitle,
    required this.clientName,
    required this.type,
    required this.stage,
    required this.amount,
    required this.updatedAt,
  });

  final String id;
  final String propertyTitle;
  final String clientName;
  final String type;
  final String stage;
  final String amount;
  final String updatedAt;
}
