import 'package:flutter/material.dart';
import '../../domain/entities/transaction.dart';
import 'transaction_edit_dialogs.dart';

class TransactionCard extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback onTap;

  const TransactionCard({
    super.key,
    required this.transaction,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: onTap,
        onLongPress: () {
          showDialog(
            context: context,
            builder: (_) => TransactionQuickEditDialog(transaction: transaction),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${transaction.reference} - ${transaction.type}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _buildSanteIndicator(transaction.santeDeal),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${(transaction.financieres.prixVenteTTC / 1000).toStringAsFixed(0)}k€',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue[700]),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (transaction.biensPrincipaux.isNotEmpty)
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(Icons.home, size: 20),
                    ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildContactAvatars(transaction.contacts),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Commission: ${(transaction.financieres.commissionsAgence / 1000).toStringAsFixed(1)}k€',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  if (transaction.dateCloturePrevue != null)
                    Text(
                      _getClosingText(transaction.dateCloturePrevue!),
                      style: TextStyle(
                        fontSize: 12,
                        color: _isUrgent(transaction.dateCloturePrevue!) ? Colors.red : Colors.grey,
                        fontWeight: _isUrgent(transaction.dateCloturePrevue!) ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSanteIndicator(String sante) {
    Color color;
    switch (sante) {
      case 'Verte':
        color = Colors.green;
        break;
      case 'Orange':
        color = Colors.orange;
        break;
      case 'Rouge':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildContactAvatars(List<TransactionContact> contacts) {
    final displayContacts = contacts.take(3).toList();
    return Row(
      children: [
        ...displayContacts.map((c) => Padding(
          padding: const EdgeInsets.only(right: 4),
          child: CircleAvatar(
            radius: 12,
            backgroundColor: _getRoleColor(c.role),
            child: Text(
              c.role[0].toUpperCase(),
              style: const TextStyle(fontSize: 10, color: Colors.white),
            ),
          ),
        )),
        if (contacts.length > 3)
          CircleAvatar(
            radius: 12,
            backgroundColor: Colors.grey[400],
            child: Text(
              '+${contacts.length - 3}',
              style: const TextStyle(fontSize: 8, color: Colors.white),
            ),
          ),
      ],
    );
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'vendeur':
        return Colors.blue;
      case 'acheteur':
        return Colors.green;
      case 'notaire':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _getClosingText(DateTime date) {
    final diff = date.difference(DateTime.now()).inDays;
    if (diff < 0) return 'Retard ${-diff}j';
    if (diff == 0) return 'Aujourd\'hui';
    return 'J-$diff';
  }

  bool _isUrgent(DateTime date) {
    return date.difference(DateTime.now()).inDays <= 14;
  }
}
