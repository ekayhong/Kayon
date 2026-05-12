import '../../domain/entities/transaction.dart';

class TransactionModel {
  const TransactionModel({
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

  Transaction toEntity() {
    return Transaction(
      id: id,
      propertyTitle: propertyTitle,
      clientName: clientName,
      type: type,
      stage: stage,
      amount: amount,
      updatedAt: updatedAt,
    );
  }
}
