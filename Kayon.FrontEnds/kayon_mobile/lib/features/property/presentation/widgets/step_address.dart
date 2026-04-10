import 'package:flutter/material.dart';

class StepAddress extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: streetController,
            decoration: const InputDecoration(
              labelText: 'Rue',
              border: OutlineInputBorder(),
              hintText: '123 Rue de la Paix',
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 1,
                child: TextFormField(
                  controller: postalCodeController,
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
                  controller: cityController,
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
            controller: districtController,
            decoration: const InputDecoration(
              labelText: 'Arrondissement / Quartier',
              border: OutlineInputBorder(),
              hintText: '16ème, Marais, Bastille…',
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: countryController,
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
            controller: sectorController,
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
                  controller: publicTownController,
                  decoration: const InputDecoration(
                    labelText: 'Ville publique',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: publicPostalCodeController,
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
