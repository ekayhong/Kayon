import 'package:flutter/material.dart';

/// Widget d'avertissement affiché lorsqu'aucune agence n'est sélectionnée.
/// Utilisé dans les pages de création de contacts et de propriétés.
class AgencyWarningWidget extends StatelessWidget {
  final String message;

  const AgencyWarningWidget({
    super.key,
    this.message = 'Veuillez sélectionner une agence avant de continuer',
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      color: Colors.orange[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.warning, color: Colors.orange[700]),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: Colors.orange[900]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
