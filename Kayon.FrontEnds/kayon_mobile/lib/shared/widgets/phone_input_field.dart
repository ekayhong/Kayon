import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Lightweight phone input field with country code selector.
/// Replaces intl_phone_number_input to avoid the massive libphonenumber
/// JS bundle that causes ERR_INSUFFICIENT_RESOURCES on Flutter Web debug builds.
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
  // Internal controller for the local number part only
  late final TextEditingController _localController;
  _CountryCode _selected = _countryCodes.firstWhere(
    (c) => c.iso == 'FR',
    orElse: () => _countryCodes.first,
  );

  @override
  void initState() {
    super.initState();
    _localController = TextEditingController();
    _parseInitialValue();
    _localController.addListener(_syncToOuter);
  }

  /// Parse an existing E.164 value like "+33612345678" into dial code + local.
  void _parseInitialValue() {
    final raw = widget.controller.text.trim();
    if (raw.isEmpty) return;

    // Try to match a known dial code prefix
    for (final country in _countryCodes) {
      if (raw.startsWith(country.dialCode)) {
        _selected = country;
        _localController.text = raw.substring(country.dialCode.length);
        return;
      }
    }
    // Fallback: treat the whole value as local number
    _localController.text = raw;
  }

  void _syncToOuter() {
    final local = _localController.text.trim();
    widget.controller.text =
        local.isEmpty ? '' : '${_selected.dialCode}$local';
  }

  Future<void> _openCountryPicker() async {
    final result = await showDialog<_CountryCode>(
      context: context,
      builder: (_) => _CountryPickerDialog(selected: _selected),
    );
    if (result != null && mounted) {
      setState(() => _selected = result);
      _syncToOuter();
    }
  }

  @override
  void dispose() {
    _localController.removeListener(_syncToOuter);
    _localController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _localController,
      keyboardType: TextInputType.phone,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d\s\-()]'))],
      validator: widget.validator != null
          ? (_) => widget.validator!(widget.controller.text)
          : null,
      decoration: InputDecoration(
        labelText:
            widget.isRequired ? '${widget.labelText} *' : widget.labelText,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        prefixIcon: InkWell(
          onTap: _openCountryPicker,
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _selected.flag,
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 4),
                Text(
                  _selected.dialCode,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const Icon(Icons.arrow_drop_down, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Country picker dialog
// ---------------------------------------------------------------------------

class _CountryPickerDialog extends StatefulWidget {
  final _CountryCode selected;
  const _CountryPickerDialog({required this.selected});

  @override
  State<_CountryPickerDialog> createState() => _CountryPickerDialogState();
}

class _CountryPickerDialogState extends State<_CountryPickerDialog> {
  final _searchController = TextEditingController();
  List<_CountryCode> _filtered = _countryCodes;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      final q = _searchController.text.toLowerCase();
      setState(() {
        _filtered = q.isEmpty
            ? _countryCodes
            : _countryCodes
                .where((c) =>
                    c.name.toLowerCase().contains(q) ||
                    c.dialCode.contains(q))
                .toList();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 520),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Rechercher un pays',
                  hintText: 'Tapez le nom du pays…',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _filtered.length,
                itemBuilder: (context, i) {
                  final c = _filtered[i];
                  return ListTile(
                    leading: Text(c.flag, style: const TextStyle(fontSize: 22)),
                    title: Text(c.name),
                    trailing: Text(c.dialCode),
                    selected: c.iso == widget.selected.iso,
                    onTap: () => Navigator.of(context).pop(c),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Country data model
// ---------------------------------------------------------------------------

class _CountryCode {
  final String iso;
  final String dialCode;
  final String name;
  final String flag;

  const _CountryCode({
    required this.iso,
    required this.dialCode,
    required this.name,
    required this.flag,
  });
}

// Common countries — extend as needed
const List<_CountryCode> _countryCodes = [
  _CountryCode(iso: 'FR', dialCode: '+33', name: 'France', flag: '🇫🇷'),
  _CountryCode(iso: 'BE', dialCode: '+32', name: 'Belgique', flag: '🇧🇪'),
  _CountryCode(iso: 'CH', dialCode: '+41', name: 'Suisse', flag: '🇨🇭'),
  _CountryCode(iso: 'LU', dialCode: '+352', name: 'Luxembourg', flag: '🇱🇺'),
  _CountryCode(iso: 'MC', dialCode: '+377', name: 'Monaco', flag: '🇲🇨'),
  _CountryCode(iso: 'MA', dialCode: '+212', name: 'Maroc', flag: '🇲🇦'),
  _CountryCode(iso: 'DZ', dialCode: '+213', name: 'Algérie', flag: '🇩🇿'),
  _CountryCode(iso: 'TN', dialCode: '+216', name: 'Tunisie', flag: '🇹🇳'),
  _CountryCode(iso: 'SN', dialCode: '+221', name: 'Sénégal', flag: '🇸🇳'),
  _CountryCode(iso: 'CI', dialCode: '+225', name: "Côte d'Ivoire", flag: '🇨🇮'),
  _CountryCode(iso: 'CM', dialCode: '+237', name: 'Cameroun', flag: '🇨🇲'),
  _CountryCode(iso: 'KH', dialCode: '+855', name: 'Cambodge', flag: '🇰🇭'),
  _CountryCode(iso: 'VN', dialCode: '+84', name: 'Vietnam', flag: '🇻🇳'),
  _CountryCode(iso: 'TH', dialCode: '+66', name: 'Thaïlande', flag: '🇹🇭'),
  _CountryCode(iso: 'GB', dialCode: '+44', name: 'Royaume-Uni', flag: '🇬🇧'),
  _CountryCode(iso: 'DE', dialCode: '+49', name: 'Allemagne', flag: '🇩🇪'),
  _CountryCode(iso: 'ES', dialCode: '+34', name: 'Espagne', flag: '🇪🇸'),
  _CountryCode(iso: 'IT', dialCode: '+39', name: 'Italie', flag: '🇮🇹'),
  _CountryCode(iso: 'PT', dialCode: '+351', name: 'Portugal', flag: '🇵🇹'),
  _CountryCode(iso: 'NL', dialCode: '+31', name: 'Pays-Bas', flag: '🇳🇱'),
  _CountryCode(iso: 'US', dialCode: '+1', name: 'États-Unis', flag: '🇺🇸'),
  _CountryCode(iso: 'CA', dialCode: '+1', name: 'Canada', flag: '🇨🇦'),
  _CountryCode(iso: 'AU', dialCode: '+61', name: 'Australie', flag: '🇦🇺'),
  _CountryCode(iso: 'JP', dialCode: '+81', name: 'Japon', flag: '🇯🇵'),
  _CountryCode(iso: 'CN', dialCode: '+86', name: 'Chine', flag: '🇨🇳'),
  _CountryCode(iso: 'IN', dialCode: '+91', name: 'Inde', flag: '🇮🇳'),
  _CountryCode(iso: 'BR', dialCode: '+55', name: 'Brésil', flag: '🇧🇷'),
  _CountryCode(iso: 'MX', dialCode: '+52', name: 'Mexique', flag: '🇲🇽'),
  _CountryCode(iso: 'AE', dialCode: '+971', name: 'Émirats arabes unis', flag: '🇦🇪'),
  _CountryCode(iso: 'SA', dialCode: '+966', name: 'Arabie saoudite', flag: '🇸🇦'),
  _CountryCode(iso: 'QA', dialCode: '+974', name: 'Qatar', flag: '🇶🇦'),
];
