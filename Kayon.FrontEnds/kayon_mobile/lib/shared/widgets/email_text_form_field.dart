import 'package:flutter/material.dart';

/// Champ email réutilisable avec aide à la saisie et validation de base
class EmailTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final String? hintText;
  final String? helperText;
  final bool enabled;

  const EmailTextFormField({
    super.key,
    required this.controller,
    this.hintText,
    this.helperText,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      decoration: InputDecoration(
        labelText: 'Email',
        hintText: hintText,
        helperText: helperText,
        prefixIcon: const Icon(Icons.email_outlined),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) {
          return 'Email requis';
        }
        if (!RegExp(r"^[\w-.]+@[\w-]+\.[a-zA-Z]{2,}").hasMatch(v)) {
          return 'Email invalide';
        }
        return null;
      },
    );
  }
}
