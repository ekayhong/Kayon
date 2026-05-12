import 'dart:async';

import 'package:flutter/material.dart';
import '../../../agency/data/address_lookup_remote_datasource.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/services/dio_service.dart';

class StepAddress extends StatefulWidget {
  final TextEditingController streetNumberController;
  final TextEditingController streetController;
  final TextEditingController postalCodeController;
  final TextEditingController cityController;
  final TextEditingController districtController;
  final TextEditingController countryController;
  final TextEditingController sectorController;
  final TextEditingController publicTownController;
  final TextEditingController publicPostalCodeController;

  const StepAddress({
    super.key,
    required this.streetNumberController,
    required this.streetController,
    required this.postalCodeController,
    required this.cityController,
    required this.districtController,
    required this.countryController,
    required this.sectorController,
    required this.publicTownController,
    required this.publicPostalCodeController,
  });

  @override
  State<StepAddress> createState() => _StepAddressState();
}

class _StepAddressState extends State<StepAddress> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  List<AddressSuggestion> _suggestions = const [];
  bool _isLoading = false;
  String? _lookupError;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    if (query.length < 3) {
      setState(() {
        _suggestions = const [];
        _lookupError = null;
        _isLoading = false;
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 350), () async {
      setState(() {
        _isLoading = true;
        _lookupError = null;
      });

      try {
        final datasource = AddressLookupRemoteDatasource(
          getIt<DioService>().client,
        );
        final suggestions = await datasource.autocomplete(query);
        if (!mounted || _searchController.text.trim() != query) return;

        setState(() {
          _suggestions = suggestions;
          _isLoading = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _suggestions = const [];
          _isLoading = false;
          _lookupError = 'Impossible de recuperer les suggestions d\'adresse';
        });
      }
    });
  }

  void _applySuggestion(AddressSuggestion suggestion) {
    _searchController.text = suggestion.label;
    widget.streetNumberController.text = suggestion.streetNumber ?? '';
    widget.streetController.text = suggestion.street ?? '';
    widget.postalCodeController.text = suggestion.postalCode ?? '';
    widget.cityController.text = suggestion.city ?? '';
    widget.countryController.text = suggestion.country.isNotEmpty
        ? suggestion.country
        : 'France';

    if (widget.publicTownController.text.trim().isEmpty) {
      widget.publicTownController.text = suggestion.city ?? '';
    }
    if (widget.publicPostalCodeController.text.trim().isEmpty) {
      widget.publicPostalCodeController.text = suggestion.postalCode ?? '';
    }

    setState(() {
      _suggestions = const [];
      _lookupError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              labelText: 'Recherche adresse (BAN)',
              border: const OutlineInputBorder(),
              hintText: 'Ex: 12 rue de la Paix, Paris',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : null,
            ),
          ),
          if (_lookupError != null) ...[
            const SizedBox(height: 8),
            Text(
              _lookupError!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (_suggestions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              constraints: const BoxConstraints(maxHeight: 220),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _suggestions.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final suggestion = _suggestions[index];
                  return ListTile(
                    dense: true,
                    title: Text(suggestion.label),
                    trailing: const Icon(Icons.north_west, size: 18),
                    onTap: () => _applySuggestion(suggestion),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 16),
          TextFormField(
            controller: widget.streetNumberController,
            decoration: const InputDecoration(
              labelText: 'N°',
              border: OutlineInputBorder(),
              hintText: '12 bis',
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: widget.streetController,
            decoration: const InputDecoration(
              labelText: 'Rue',
              border: OutlineInputBorder(),
              hintText: 'Rue de la Paix',
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 1,
                child: TextFormField(
                  controller: widget.postalCodeController,
                  decoration: const InputDecoration(
                    labelText: 'Code postal *',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Code postal obligatoire'
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: widget.cityController,
                  decoration: const InputDecoration(
                    labelText: 'Ville *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Ville obligatoire'
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: widget.districtController,
            decoration: const InputDecoration(
              labelText: 'Arrondissement / Quartier',
              border: OutlineInputBorder(),
              hintText: '16ème, Marais, Bastille…',
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: widget.countryController,
            decoration: const InputDecoration(
              labelText: 'Pays',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Localisation publique',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: widget.sectorController,
            decoration: const InputDecoration(
              labelText: 'Secteur',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: widget.publicTownController,
                  decoration: const InputDecoration(
                    labelText: 'Ville publique',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: widget.publicPostalCodeController,
                  decoration: const InputDecoration(
                    labelText: 'Code postal public',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
