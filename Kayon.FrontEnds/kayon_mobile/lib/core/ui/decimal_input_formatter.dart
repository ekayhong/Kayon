import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class DecimalInputFormatter extends TextInputFormatter {
  final int maxFractionDigits;
  final NumberFormat _intFormatter;

  DecimalInputFormatter({this.maxFractionDigits = 2, String locale = 'fr_FR'})
    : _intFormatter = NumberFormat.decimalPattern(locale);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    if (raw.isEmpty) {
      return const TextEditingValue(text: '');
    }

    final hasSeparator = raw.contains(',') || raw.contains('.');
    final parts = raw.split(RegExp('[,.]'));
    final intPartDigits = parts.first.replaceAll(RegExp('[^0-9]'), '');
    if (intPartDigits.isEmpty) {
      return const TextEditingValue(text: '');
    }

    final intFormatted = _intFormatter.format(int.parse(intPartDigits));

    String result = intFormatted;
    if (hasSeparator) {
      final fractionRaw = parts.length > 1 ? parts.sublist(1).join('') : '';
      final fractionDigits = fractionRaw.replaceAll(RegExp('[^0-9]'), '');
      final trimmedFraction = fractionDigits.length > maxFractionDigits
          ? fractionDigits.substring(0, maxFractionDigits)
          : fractionDigits;
      if (raw.endsWith(',') || raw.endsWith('.')) {
        result = '$intFormatted,';
      } else if (trimmedFraction.isNotEmpty) {
        result = '$intFormatted,$trimmedFraction';
      }
    }

    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(offset: result.length),
    );
  }
}
