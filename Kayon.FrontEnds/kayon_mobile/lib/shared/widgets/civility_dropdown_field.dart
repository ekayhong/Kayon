import 'package:flutter/material.dart';

/// Widget réutilisable pour la sélection de la civilité (M/Mme)
class CivilityDropdownField extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? Function(String?)? validator;
  final String label;
  final bool enabled;

  const CivilityDropdownField({
    super.key,
    required this.value,
    required this.onChanged,
    this.validator,
    this.label = 'Civilité',
    this.enabled = true,
  });

  static const List<DropdownMenuItem<String>> _items = [
    DropdownMenuItem(value: 'M', child: Text('Monsieur')),
    DropdownMenuItem(value: 'Mme', child: Text('Madame')),
  ];

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      onChanged: enabled ? onChanged : null,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.person_outline),
      ),
      items: _items,
    );
  }
}
