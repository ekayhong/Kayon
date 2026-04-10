import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Formateur de texte pour ajouter des séparateurs de milliers aux nombres.
/// Utilisé dans les champs de prix, budgets, surfaces, etc.
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  final String locale;

  ThousandsSeparatorInputFormatter({this.locale = 'fr_FR'});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    final number = int.tryParse(newValue.text.replaceAll(RegExp(r'[^0-9]'), ''));
    if (number == null) {
      return oldValue;
    }

    final formatter = NumberFormat('#,###', locale);
    final newText = formatter.format(number);

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
