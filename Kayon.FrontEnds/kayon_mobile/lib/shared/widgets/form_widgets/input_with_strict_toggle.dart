import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Widget pour input text avec toggle strict inline
/// Layout: [Input (flex 3)] [Strict toggle (flex 1)]
class InputWithStrictToggle extends StatelessWidget {
  final String label;
  final String? initialValue;
  final bool isStrict;
  final ValueChanged<String> onChanged;
  final ValueChanged<bool> onStrictChanged;
  final TextInputType keyboardType;
  final String? suffixText;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;

  const InputWithStrictToggle({
    required this.label,
    this.initialValue,
    required this.isStrict,
    required this.onChanged,
    required this.onStrictChanged,
    this.keyboardType = TextInputType.text,
    this.suffixText,
    this.inputFormatters,
    this.validator,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Input field
        Expanded(
          flex: 3,
          child: TextFormField(
            initialValue: initialValue,
            decoration: InputDecoration(
              labelText: label,
              suffixText: suffixText,
              isDense: true,
            ),
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            onChanged: onChanged,
            validator: validator,
          ),
        ),
        const SizedBox(width: 8),
        // Strict toggle
        Expanded(
          flex: 1,
          child: Tooltip(
            message: 'Mode strict',
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Transform.scale(
                scale: 0.85,
                child: Switch.adaptive(
                  value: isStrict,
                  onChanged: onStrictChanged,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Widget pour input text MIN/MAX avec toggles stricts inline
/// Layout: [Min input] [Min toggle] || [Max input] [Max toggle]
class RangeInputWithStrictToggles extends StatelessWidget {
  final String labelMin;
  final String labelMax;
  final String? minValue;
  final String? maxValue;
  final bool isMinStrict;
  final bool isMaxStrict;
  final ValueChanged<String> onMinChanged;
  final ValueChanged<String> onMaxChanged;
  final ValueChanged<bool> onMinStrictChanged;
  final ValueChanged<bool> onMaxStrictChanged;
  final TextInputType keyboardType;
  final String? suffixText;
  final List<TextInputFormatter>? inputFormatters;

  const RangeInputWithStrictToggles({
    required this.labelMin,
    required this.labelMax,
    this.minValue,
    this.maxValue,
    required this.isMinStrict,
    required this.isMaxStrict,
    required this.onMinChanged,
    required this.onMaxChanged,
    required this.onMinStrictChanged,
    required this.onMaxStrictChanged,
    this.keyboardType = TextInputType.number,
    this.suffixText,
    this.inputFormatters,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // MIN side
        Expanded(
          child: InputWithStrictToggle(
            label: labelMin,
            initialValue: minValue,
            isStrict: isMinStrict,
            onChanged: onMinChanged,
            onStrictChanged: onMinStrictChanged,
            keyboardType: keyboardType,
            suffixText: suffixText,
            inputFormatters: inputFormatters,
          ),
        ),
        const SizedBox(width: 12),
        // MAX side
        Expanded(
          child: InputWithStrictToggle(
            label: labelMax,
            initialValue: maxValue,
            isStrict: isMaxStrict,
            onChanged: onMaxChanged,
            onStrictChanged: onMaxStrictChanged,
            keyboardType: keyboardType,
            suffixText: suffixText,
            inputFormatters: inputFormatters,
          ),
        ),
      ],
    );
  }
}
