import 'package:flutter/material.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';

class PhoneInputField extends StatefulWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final String labelText;
  final bool isRequired;

  const PhoneInputField({
    super.key,
    required this.controller,
    this.validator,
    this.labelText = 'Téléphone',
    this.isRequired = false,
  });

  @override
  State<PhoneInputField> createState() => _PhoneInputFieldState();
}

class _PhoneInputFieldState extends State<PhoneInputField> {
  PhoneNumber _phoneNumber = PhoneNumber(isoCode: 'FR');

  @override
  void initState() {
    super.initState();
    _initializePhoneNumber();
  }

  Future<void> _initializePhoneNumber() async {
    if (widget.controller.text.isNotEmpty) {
      try {
        final number = await PhoneNumber.getRegionInfoFromPhoneNumber(
          widget.controller.text,
        );
        if (mounted) {
          setState(() {
            _phoneNumber = number;
          });
        }
      } catch (_) {
        // Garder FR par défaut si le parsing échoue
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return InternationalPhoneNumberInput(
      onInputChanged: (PhoneNumber number) {
        widget.controller.text = number.phoneNumber ?? '';
      },
      selectorConfig: const SelectorConfig(
        selectorType: PhoneInputSelectorType.DIALOG,
        setSelectorButtonAsPrefixIcon: true,
        leadingPadding: 16,
        trailingSpace: false,
      ),
      ignoreBlank: false,
      autoValidateMode: AutovalidateMode.disabled,
      selectorTextStyle: const TextStyle(color: Colors.black),
      initialValue: _phoneNumber,
      formatInput: true,
      keyboardType: const TextInputType.numberWithOptions(
        signed: false,
        decimal: false,
      ),
      inputDecoration: InputDecoration(
        labelText: widget.isRequired ? '${widget.labelText} *' : widget.labelText,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      validator: widget.validator,
      searchBoxDecoration: InputDecoration(
        labelText: 'Rechercher un pays',
        hintText: 'Tapez le nom du pays...',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      locale: 'fr',
      autoFocusSearch: true,
    );
  }
}
