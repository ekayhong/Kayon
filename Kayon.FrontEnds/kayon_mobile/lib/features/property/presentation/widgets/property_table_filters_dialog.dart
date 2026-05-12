import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../providers/property_table_settings_provider.dart';

class PropertyTableFiltersDialog extends StatefulWidget {
  final Function(PropertyTableFilters) onApply;
  final PropertyTableFilters? initialFilters;

  const PropertyTableFiltersDialog({
    super.key,
    required this.onApply,
    this.initialFilters,
  });

  @override
  State<PropertyTableFiltersDialog> createState() => _PropertyTableFiltersDialogState();
}

class _PropertyTableFiltersDialogState extends State<PropertyTableFiltersDialog> {
  final _minPriceController = TextEditingController();
  final _maxPriceController = TextEditingController();
  final _cityController = TextEditingController();
  
  String? _selectedStatus;
  int? _minRooms;
  int? _minBedrooms;
  double? _minArea;

  @override
  void initState() {
    super.initState();
    // Initialiser avec les filtres existants
    if (widget.initialFilters != null) {
      final filters = widget.initialFilters!;
      if (filters.minPrice != null) {
        _minPriceController.text = filters.minPrice!.toInt().toString();
      }
      if (filters.maxPrice != null) {
        _maxPriceController.text = filters.maxPrice!.toInt().toString();
      }
      if (filters.city != null) {
        _cityController.text = filters.city!;
      }
      _selectedStatus = filters.status;
      _minRooms = filters.minRooms;
      _minBedrooms = filters.minBedrooms;
      _minArea = filters.minArea;
    }
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Filtres avancés'),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Prix
              const Text(
                'Prix',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _minPriceController,
                      decoration: const InputDecoration(
                        labelText: 'Min',
                        prefixText: '€ ',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _maxPriceController,
                      decoration: const InputDecoration(
                        labelText: 'Max',
                        prefixText: '€ ',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Statut
              const Text(
                'Statut',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _buildFilterChip('Disponible', 'available', _selectedStatus, (value) {
                    setState(() => _selectedStatus = value);
                  }),
                  _buildFilterChip('Vendu', 'sold', _selectedStatus, (value) {
                    setState(() => _selectedStatus = value);
                  }),
                  _buildFilterChip('Loué', 'rented', _selectedStatus, (value) {
                    setState(() => _selectedStatus = value);
                  }),
                ],
              ),
              const SizedBox(height: 24),

              // Localisation
              const Text(
                'Localisation',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _cityController,
                decoration: const InputDecoration(
                  labelText: 'Ville',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_city),
                ),
              ),
              const SizedBox(height: 24),

              // Caractéristiques
              const Text(
                'Caractéristiques',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: _minRooms,
                      decoration: const InputDecoration(
                        labelText: 'Pièces min',
                        border: OutlineInputBorder(),
                      ),
                      items: List.generate(10, (i) => i + 1)
                          .map((n) => DropdownMenuItem(
                                value: n,
                                child: Text('$n+'),
                              ))
                          .toList(),
                      onChanged: (value) => setState(() => _minRooms = value),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: _minBedrooms,
                      decoration: const InputDecoration(
                        labelText: 'Chambres min',
                        border: OutlineInputBorder(),
                      ),
                      items: List.generate(8, (i) => i + 1)
                          .map((n) => DropdownMenuItem(
                                value: n,
                                child: Text('$n+'),
                              ))
                          .toList(),
                      onChanged: (value) => setState(() => _minBedrooms = value),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<double>(
                initialValue: _minArea,
                decoration: const InputDecoration(
                  labelText: 'Surface min (m²)',
                  border: OutlineInputBorder(),
                ),
                items: [20, 40, 60, 80, 100, 150, 200, 300]
                    .map((n) => DropdownMenuItem(
                          value: n.toDouble(),
                          child: Text('$n m²+'),
                        ))
                    .toList(),
                onChanged: (value) => setState(() => _minArea = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => _resetFilters(),
          child: const Text('Réinitialiser'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: () => _applyFilters(),
          child: const Text('Appliquer'),
        ),
      ],
    );
  }

  Widget _buildFilterChip(
    String label,
    String value,
    String? selectedValue,
    Function(String?) onSelected,
  ) {
    final isSelected = selectedValue == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        onSelected(selected ? value : null);
      },
    );
  }

  void _resetFilters() {
    setState(() {
      _minPriceController.clear();
      _maxPriceController.clear();
      _cityController.clear();
      _selectedStatus = null;
      _minRooms = null;
      _minBedrooms = null;
      _minArea = null;
    });
  }

  void _applyFilters() {
    final filters = PropertyTableFilters(
      minPrice: _minPriceController.text.isNotEmpty
          ? double.tryParse(_minPriceController.text)
          : null,
      maxPrice: _maxPriceController.text.isNotEmpty
          ? double.tryParse(_maxPriceController.text)
          : null,
      propertyType: null,
      transactionType: null,
      status: _selectedStatus,
      city: _cityController.text.isNotEmpty ? _cityController.text : null,
      minRooms: _minRooms,
      minBedrooms: _minBedrooms,
      minArea: _minArea,
    );

    widget.onApply(filters);
  }
}
